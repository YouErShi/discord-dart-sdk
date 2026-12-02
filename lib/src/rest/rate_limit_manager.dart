import 'dart:async';
import 'dart:convert';

import '../exceptions/client_exceptions.dart';
import '../internal/clock.dart';
import '../internal/timer_factory.dart';
import '../logging/discord_logger.dart';
import 'http_response.dart';
import 'rate_limit_bucket.dart';
import 'rate_limit_headers.dart';
import 'request_pipeline.dart';

class _QueuedRequest {
  _QueuedRequest({
    required this.request,
    required this.completer,
  });
  final RestRequest request;
  final Completer<HttpResponse> completer;
}

class RateLimitManager {
  RateLimitManager({
    required this.pipeline,
    required Clock clock,
    required TimerFactory timers,
    DiscordLogger logger = const NoopDiscordLogger(),
  })  : _clock = clock,
        _timers = timers;

  final RequestPipeline pipeline;
  final Clock _clock;
  final TimerFactory _timers;

  final Map<String, RateLimitBucket> _buckets = {};
  final Map<String, List<_QueuedRequest>> _queues = {};
  Duration? _globalPauseUntil;
  bool _closed = false;
  final Set<Completer<HttpResponse>> _active = {};

  bool get isClosed => _closed;

  Future<HttpResponse> execute(RestRequest request) {
    if (_closed) {
      return Future<HttpResponse>.error(const ClientClosedException());
    }
    final completer = Completer<HttpResponse>();
    final queued = _QueuedRequest(request: request, completer: completer);
    _active.add(completer);
    final key = request.route.majorResourceKey.isEmpty
        ? request.route.provisionalId
        : '${request.route.method} ${request.route.routeTemplate}@'
            '${request.route.majorResourceKey}';
    _queues.putIfAbsent(key, () => <_QueuedRequest>[]).add(queued);
    _pump();
    return completer.future;
  }

  void _pump() {
    if (_closed) return;
    if (_globalPauseUntil != null && _clock.monotonicNow < _globalPauseUntil!) {
      return;
    }
    _globalPauseUntil = null;
    for (final entry
        in List<MapEntry<String, List<_QueuedRequest>>>.of(_queues.entries)) {
      final queue = entry.value;
      if (queue.isEmpty) {
        _queues.remove(entry.key);
        continue;
      }
      final queued = queue.first;
      final bucket = _buckets.putIfAbsent(
        entry.key,
        () => RateLimitBucket(
          identity: entry.key,
          clock: _clock,
          timers: _timers,
        ),
      );
      if (bucket.inFlight || bucket.isPaused) continue;
      queue.removeAt(0);
      bucket.inFlight = true;
      _dispatch(entry.key, bucket, queued);
    }
  }

  Future<void> _dispatch(
    String key,
    RateLimitBucket bucket,
    _QueuedRequest queued,
  ) async {
    try {
      final response = await pipeline.send(queued.request);
      final headers = RateLimitHeaders.parse(response.headers);
      if (headers.bucket != null) {
        final learned =
            '${headers.bucket}@${queued.request.route.majorResourceKey}';
        if (learned != key) {
          bucket.identity = learned;
          _mergeQueue(key, learned);
        }
      }
      if (headers.remaining != null) {
        bucket.update(
          limit: headers.limit,
          remaining: headers.remaining,
          resetAfter: headers.resetAfter,
        );
      }

      if (response.statusCode == 429) {
        bucket.inFlight = false;
        _handle429(response, key, queued);
        return;
      }
      if (response.statusCode >= 500 && queued.request.idempotent) {
        final attempt = queued.request.attempt ?? 0;
        if (attempt < queued.request.maxRetries) {
          final retry = RestRequest(
            route: queued.request.route,
            uri: queued.request.uri,
            body: queued.request.body,
            headers: queued.request.headers,
            idempotent: true,
            attempt: attempt + 1,
            maxRetries: queued.request.maxRetries,
          );
          bucket.inFlight = false;
          bucket.pause(const Duration(seconds: 1));
          _requeue(
              key,
              _QueuedRequest(
                request: retry,
                completer: queued.completer,
              ));
          return;
        }
        bucket.inFlight = false;
      }
      if (response.statusCode >= 400) {
        if (!queued.completer.isCompleted) {
          queued.completer.completeError(pipeline.mapError(response));
        }
      } else if (!queued.completer.isCompleted) {
        queued.completer.complete(response);
      }
    } catch (error, stackTrace) {
      bucket.inFlight = false;
      if (queued.request.idempotent) {
        bucket.pause(const Duration(seconds: 1));
        _requeue(key, queued);
        return;
      }
      if (!queued.completer.isCompleted) {
        queued.completer.completeError(error, stackTrace);
      }
    } finally {
      bucket.inFlight = false;
      _schedulePump(bucket.resetAt == null ? const Duration() : Duration.zero);
      _pump();
    }
  }

  void _mergeQueue(String oldKey, String learnedKey) {
    final oldQueue = _queues.remove(oldKey);
    if (oldQueue == null) return;
    _queues.putIfAbsent(learnedKey, () => <_QueuedRequest>[]).insertAll(
          0,
          oldQueue,
        );
  }

  void _handle429(
    HttpResponse response,
    String key,
    _QueuedRequest queued,
  ) {
    final headers = response.headers;
    final scope = _header(headers, 'X-RateLimit-Scope');
    final globalHeader = _header(headers, 'X-RateLimit-Global');
    final duration = _retryDuration(response);
    if (scope == 'global' || globalHeader?.toLowerCase() == 'true') {
      _globalPauseUntil = _clock.monotonicNow + duration;
      _timers.schedule(duration, _pump);
    } else {
      final bucket = _buckets.putIfAbsent(
        key,
        () => RateLimitBucket(
          identity: key,
          clock: _clock,
          timers: _timers,
        ),
      );
      bucket.pause(duration);
      _timers.schedule(duration, _pump);
    }
    _requeue(key, queued);
  }

  Duration _retryDuration(HttpResponse response) {
    final retryAfter = _header(response.headers, 'Retry-After');
    var seconds = double.tryParse(retryAfter ?? '');
    if (seconds == null && response.body.isNotEmpty) {
      try {
        final parsed = _parseRetryJson(response.body);
        seconds = parsed;
      } catch (_) {}
    }
    seconds ??= double.tryParse(
          _header(response.headers, 'X-RateLimit-Reset-After') ?? '',
        ) ??
        1.0;
    final micros = (seconds * 1000000).round();
    if (micros <= 0) return const Duration(milliseconds: 100);
    return Duration(microseconds: micros.clamp(0, 600000000));
  }

  double? _parseRetryJson(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is! Map) return null;
      final value = decoded['retry_after'];
      return value is num ? value.toDouble() : null;
    } catch (_) {
      return null;
    }
  }

  String? _header(Map<String, String> headers, String name) =>
      _headerValue(headers, name);

  void _requeue(String key, _QueuedRequest queued) {
    _queues.putIfAbsent(key, () => <_QueuedRequest>[]).insert(
          0,
          queued,
        );
  }

  void _schedulePump(Duration delay) {
    _timers.schedule(delay, _pump);
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    for (final completer in _active) {
      if (!completer.isCompleted) {
        completer.completeError(const ClientClosedException());
      }
    }
    _active.clear();
    for (final queue in _queues.values) {
      for (final queued in queue) {
        if (!queued.completer.isCompleted) {
          queued.completer.completeError(const ClientClosedException());
        }
      }
    }
    _queues.clear();
  }
}

String? _headerValue(Map<String, String> headers, String name) {
  final lower = name.toLowerCase();
  for (final entry in headers.entries) {
    if (entry.key.toLowerCase() == lower) return entry.value;
  }
  return null;
}
