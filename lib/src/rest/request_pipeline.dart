import 'dart:async';
import 'dart:convert';

import '../exceptions/discord_exception.dart';
import '../exceptions/serialization_exception.dart';
import '../exceptions/rest_exceptions.dart';
import '../logging/discord_logger.dart';
import '../internal/clock.dart';
import '../internal/timer_factory.dart';
import 'http_request.dart';
import 'http_response.dart';
import 'http_transport.dart';
import 'route_key.dart';

class RestRequest {
  RestRequest({
    required this.route,
    required this.uri,
    this.body,
    Map<String, String> headers = const {},
    this.idempotent = false,
    this.attempt,
    this.maxRetries = 3,
  }) : headers = Map<String, String>.unmodifiable(Map.of(headers));

  final RouteKey route;
  final Uri uri;
  final Object? body;
  final Map<String, String> headers;
  final bool idempotent;
  final int? attempt;
  final int maxRetries;
}

class RequestPipeline {
  RequestPipeline({
    required this.transport,
    required this.token,
    required this.baseUri,
    required Clock clock,
    required TimerFactory timers,
    DiscordLogger logger = const NoopDiscordLogger(),
  });

  final HttpTransport transport;
  final String token;
  final Uri baseUri;

  HttpRequest prepare(RestRequest request) {
    final headers = <String, String>{
      'Authorization': 'Bot $token',
      'User-Agent': 'DiscordBot (discord_bot_sdk/0.1.0; dart)',
      'Accept': 'application/json',
      ...request.headers,
    };
    String? body;
    if (request.body != null) {
      headers['Content-Type'] = 'application/json';
      body = jsonEncode(request.body);
    }
    return HttpRequest(
      method: request.route.method,
      uri: request.uri,
      headers: headers,
      body: body,
    );
  }

  Future<HttpResponse> send(RestRequest request) async {
    try {
      return await transport.send(prepare(request));
    } on TimeoutException {
      throw const DiscordTimeoutException('REST request timed out');
    } catch (error) {
      if (error is DiscordException) rethrow;
      throw DiscordNetworkException(
        'REST transport failure',
        metadata: {'transport': error.runtimeType.toString()},
      );
    }
  }

  DiscordException mapError(HttpResponse response) {
    int? code;
    String message = 'Discord REST request failed';
    Object? errors;
    if (response.body.isNotEmpty) {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map) {
          code = decoded['code'] is int ? decoded['code'] as int : null;
          message = decoded['message'] is String
              ? decoded['message'] as String
              : message;
          errors = decoded['errors'];
        }
      } catch (_) {}
    }
    final metadata = <String, Object?>{
      if (code != null) 'discordCode': code,
      if (errors != null) 'errors': errors,
    };
    switch (response.statusCode) {
      case 400:
        return DiscordBadRequestException(message,
            status: response.statusCode, code: code, metadata: metadata);
      case 401:
        return DiscordAuthenticationException(message,
            status: response.statusCode, code: code, metadata: metadata);
      case 403:
        return DiscordPermissionException(message,
            status: response.statusCode, code: code, metadata: metadata);
      case 404:
        return DiscordNotFoundException(message,
            status: response.statusCode, code: code, metadata: metadata);
      case 429:
        return DiscordRateLimitException(message,
            status: response.statusCode, code: code, metadata: metadata);
      default:
        if (response.statusCode >= 500) {
          return DiscordServerException(message,
              status: response.statusCode, code: code, metadata: metadata);
        }
        return DiscordException(message,
            status: response.statusCode, code: code, metadata: metadata);
    }
  }

  Object? decodeJson(HttpResponse response, {String path = 'response'}) {
    if (response.statusCode == 204 || response.body.isEmpty) return null;
    try {
      return jsonDecode(response.body);
    } catch (_) {
      throw DiscordSerializationException(
        '$path returned invalid JSON',
        status: response.statusCode,
      );
    }
  }
}
