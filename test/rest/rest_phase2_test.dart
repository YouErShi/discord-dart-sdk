import 'dart:async';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:discord_bot_sdk/src/internal/timer_factory.dart';
import 'package:discord_bot_sdk/src/rest/request_pipeline.dart';
import 'package:discord_bot_sdk/src/rest/route_key.dart';
import 'package:test/test.dart';

class FakeClock implements Clock {
  Duration elapsed = Duration.zero;

  @override
  Duration get monotonicNow => elapsed;

  @override
  DateTime get wallNow => DateTime.utc(2024);
}

class FakeTimer implements Timer {
  FakeTimer(this.duration, this.callback);
  final Duration duration;
  final void Function()? callback;
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 1;

  void fire() {
    if (!cancelled) callback?.call();
  }
}

class FakeTimerFactory implements TimerFactory {
  final timers = <FakeTimer>[];

  @override
  Timer periodic(Duration interval, void Function(Timer timer) callback) {
    final timer =
        FakeTimer(interval, () => callback(FakeTimer(interval, null)));
    timers.add(timer);
    return timer;
  }

  @override
  Timer schedule(Duration delay, void Function() callback) {
    final timer = FakeTimer(delay, callback);
    timers.add(timer);
    return timer;
  }

  @override
  void cancel(Timer timer) => timer.cancel();
}

class FakeHttpTransport implements HttpTransport {
  final List<HttpResponse> responses = [];
  final List<HttpRequest> requests = [];
  bool closed = false;

  @override
  Future<HttpResponse> send(HttpRequest request) async {
    requests.add(request);
    if (responses.isEmpty) {
      throw StateError('No fake response configured');
    }
    return responses.removeAt(0);
  }

  @override
  void close() => closed = true;
}

void main() {
  test('gateway discovery uses exact auth, base URL, and headers', () async {
    final transport = FakeHttpTransport()
      ..responses.add(HttpResponse(
        statusCode: 200,
        body:
            '{"url":"wss://gateway.example","shards":1,"session_start_limit":{"total":100,"remaining":99,"reset_after":86400,"max_concurrency":1}}',
        headers: const {},
      ));
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
    );

    final info = await rest.getGatewayBot();

    expect(info.url.toString(), 'wss://gateway.example');
    expect(info.shards, 1);
    expect(info.sessionStartLimit.remaining, 99);
    expect(transport.requests.single.uri,
        Uri.parse('https://discord.com/api/v10/gateway/bot'));
    expect(transport.requests.single.headers['Authorization'],
        'Bot SYNTHETIC_TOKEN');
    expect(transport.requests.single.headers['Accept'], 'application/json');
    expect(transport.requests.single.headers['User-Agent'],
        contains('discord_bot_sdk'));
    await rest.close();
  });

  test('204 and error mapping stay separate', () async {
    final transport = FakeHttpTransport()
      ..responses.add(HttpResponse(statusCode: 204))
      ..responses.add(HttpResponse(
        statusCode: 404,
        body: '{"code":10008,"message":"Unknown message"}',
      ));
    final clock = FakeClock();
    final timers = FakeTimerFactory();
    final pipeline = RequestPipeline(
      transport: transport,
      token: 'SYNTHETIC_TOKEN',
      baseUri: Uri.parse('https://discord.com/api/v10'),
      clock: clock,
      timers: timers,
    );

    final noContent = await pipeline.send(RestRequest(
      route: const RouteKey(method: 'DELETE', routeTemplate: '/channels/{id}'),
      uri: Uri.parse('https://discord.com/api/v10/channels/1'),
    ));
    expect(noContent.statusCode, 204);
    expect(pipeline.decodeJson(noContent), isNull);

    expect(
      pipeline.mapError(HttpResponse(
        statusCode: 404,
        body: '{"code":10008,"message":"Unknown message"}',
      )),
      isA<DiscordNotFoundException>(),
    );
  });

  test('429 requeues the same future and applies fractional retry', () async {
    final transport = FakeHttpTransport()
      ..responses.add(HttpResponse(
        statusCode: 429,
        headers: const {
          'Retry-After': '0.125',
          'X-RateLimit-Scope': 'user',
          'X-RateLimit-Bucket': 'bucket-a',
        },
        body: '{"retry_after":0.125,"message":"slow down"}',
      ))
      ..responses.add(HttpResponse(statusCode: 204));
    final clock = FakeClock();
    final timers = FakeTimerFactory();
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: clock,
      timers: timers,
    );

    final future = rest.rateLimitManager.execute(RestRequest(
      route: const RouteKey(
        method: 'GET',
        routeTemplate: '/channels/{channel_id}/messages',
        majorResourceKey: 'channel:1',
      ),
      uri: Uri.parse('https://discord.com/api/v10/channels/1/messages'),
    ));
    expect(future, isA<Future<HttpResponse>>());

    await Future<void>.delayed(const Duration(milliseconds: 5));
    expect(transport.requests, hasLength(1));
    expect(timers.timers, isNotEmpty);

    clock.elapsed += const Duration(milliseconds: 125);
    for (final timer in timers.timers) {
      timer.fire();
    }
    final response = await future;
    expect(response.statusCode, 204);
    await rest.close();
  });

  test('secret redaction covers headers and nested token fields', () {
    const redactor = LogRedactor();
    expect(
      redactor.redactText('Authorization: Bot SYNTHETIC_TOKEN'),
      isNot(contains('SYNTHETIC_TOKEN')),
    );
    final redacted = redactor.redact(<String, Object?>{
      'authorization': 'Bot SYNTHETIC_TOKEN',
      'nested': <String, Object?>{'interaction_token': 'secret'},
    }) as Map<String, Object?>;
    expect(redacted['authorization'], '[REDACTED]');
    expect(
      (redacted['nested'] as Map<String, Object?>)['interaction_token'],
      '[REDACTED]',
    );
  });
}
