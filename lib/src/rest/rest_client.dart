import 'dart:async';

import '../exceptions/client_exceptions.dart';
import '../exceptions/serialization_exception.dart';
import '../internal/clock.dart';
import '../internal/timer_factory.dart';
import '../logging/discord_logger.dart';
import 'http_transport.dart';
import 'request_pipeline.dart';
import 'rate_limit_manager.dart';
import 'route_key.dart';
import 'rest_endpoints/gateway_endpoints.dart';
import '../models/message.dart';
import '../models/snowflake.dart';
import 'rest_endpoints/message_endpoints.dart';
import '../models/application_command.dart';
import '../interactions/interaction_response.dart';

class DiscordRestClient {
  DiscordRestClient({
    required String token,
    Uri? baseUri,
    HttpTransport? transport,
    Clock clock = const SystemClock(),
    TimerFactory timers = const SystemTimerFactory(),
    DiscordLogger logger = const NoopDiscordLogger(),
  })  : _ownsTransport = transport == null,
        _transport = transport ?? PackageHttpTransport(),
        _closed = false {
    final resolvedBase = baseUri ?? Uri.parse('https://discord.com/api/v10');
    if (token.isEmpty) {
      throw const DiscordConfigurationException('Bot token is required');
    }
    _pipeline = RequestPipeline(
      transport: _transport,
      token: token,
      baseUri: resolvedBase,
      clock: clock,
      timers: timers,
      logger: logger,
    );
    _manager = RateLimitManager(
      pipeline: _pipeline,
      clock: clock,
      timers: timers,
      logger: logger,
    );
  }

  final HttpTransport _transport;
  final bool _ownsTransport;
  late final RequestPipeline _pipeline;
  late final RateLimitManager _manager;
  bool _closed;

  RequestPipeline get pipeline => _pipeline;
  RateLimitManager get rateLimitManager => _manager;

  Map<String, Object?> _jsonMap(Map<Object?, Object?> value) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is String) {
        result[entry.key as String] = entry.value;
      }
    }
    return result;
  }

  Future<GatewayBotInfo> getGatewayBot() async {
    _ensureOpen();
    final base = _pipeline.baseUri;
    final baseText = base.toString().replaceFirst(RegExp(r'/+$'), '');
    final gatewayUri = Uri.parse('$baseText/gateway/bot');
    final request = RestRequest(
      route: const RouteKey(method: 'GET', routeTemplate: '/gateway/bot'),
      uri: gatewayUri,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) {
      throw _pipeline.mapError(response);
    }
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) {
      final json = <String, Object?>{};
      for (final entry in decoded.entries) {
        if (entry.key is String) {
          json[entry.key as String] = entry.value;
        }
      }
      try {
        return GatewayBotInfo.fromJson(json);
      } on FormatException catch (error) {
        throw DiscordSerializationException(error.message);
      }
    }
    throw const DiscordSerializationException(
      'Gateway bot response must be a JSON object',
    );
  }

  Future<Message> sendMessage(
    SnowflakeId channelId,
    MessageCreatePayload payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: RouteKey(
        method: 'POST',
        routeTemplate: '/channels/{channel_id}/messages',
        majorResourceKey: 'channel:${channelId.value}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/channels/${channelId.value}/messages',
      ),
      body: payload.toJson(),
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) {
      final json = <String, Object?>{};
      for (final entry in decoded.entries) {
        if (entry.key is String) json[entry.key as String] = entry.value;
      }
      return Message.fromJson(json);
    }
    throw const DiscordSerializationException(
      'Send message response must be a JSON object',
    );
  }

  Future<void> triggerTyping(SnowflakeId channelId) async {
    _ensureOpen();
    final request = RestRequest(
      route: RouteKey(
        method: 'POST',
        routeTemplate: '/channels/{channel_id}/typing',
        majorResourceKey: 'channel:${channelId.value}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/channels/${channelId.value}/typing',
      ),
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
  }

  Future<Message> typingReply(
    SnowflakeId channelId,
    FutureOr<MessageCreatePayload> Function() action,
  ) async {
    await triggerTyping(channelId);
    final payload = await action();
    return sendMessage(channelId, payload);
  }

  Future<Message> editMessage(
    SnowflakeId channelId,
    SnowflakeId messageId,
    MessageEditPayload payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: RouteKey(
        method: 'PATCH',
        routeTemplate: '/channels/{channel_id}/messages/{message_id}',
        majorResourceKey: 'channel:${channelId.value}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/channels/${channelId.value}/messages/${messageId.value}',
      ),
      body: payload.toJson(),
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) {
      final json = <String, Object?>{};
      for (final entry in decoded.entries) {
        if (entry.key is String) json[entry.key as String] = entry.value;
      }
      return Message.fromJson(json);
    }
    throw const DiscordSerializationException(
      'Edit message response must be a JSON object',
    );
  }

  Future<void> deleteMessage(
    SnowflakeId channelId,
    SnowflakeId messageId,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: RouteKey(
        method: 'DELETE',
        routeTemplate: '/channels/{channel_id}/messages/{message_id}',
        majorResourceKey: 'channel:${channelId.value}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/channels/${channelId.value}/messages/${messageId.value}',
      ),
      idempotent: true,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
  }

  Future<ApplicationCommand> registerGlobalCommand(
    SnowflakeId applicationId,
    Map<String, Object?> payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: RouteKey(
        method: 'POST',
        routeTemplate: '/applications/{application_id}/commands',
        majorResourceKey: 'application:${applicationId.value}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/applications/${applicationId.value}/commands',
      ),
      body: payload,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) {
      return ApplicationCommand.fromJson(_jsonMap(decoded));
    }
    throw const DiscordSerializationException(
      'Application command response must be a JSON object',
    );
  }

  Future<ApplicationCommand> registerGuildCommand(
    SnowflakeId applicationId,
    SnowflakeId guildId,
    Map<String, Object?> payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: RouteKey(
        method: 'POST',
        routeTemplate:
            '/applications/{application_id}/guilds/{guild_id}/commands',
        majorResourceKey:
            'application:${applicationId.value}:guild:${guildId.value}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/applications/${applicationId.value}/guilds/${guildId.value}/commands',
      ),
      body: payload,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) {
      return ApplicationCommand.fromJson(_jsonMap(decoded));
    }
    throw const DiscordSerializationException(
      'Guild application command response must be a JSON object',
    );
  }

  Future<void> sendInteractionCallback(
    SnowflakeId interactionId,
    String interactionToken,
    InteractionResponse payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: const RouteKey(
        method: 'POST',
        routeTemplate: '/interactions/{id}/{token}/callback',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/interactions/${interactionId.value}/$interactionToken/callback',
      ),
      body: payload.toJson(),
      idempotent: false,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
  }

  Future<Message> editInteractionOriginal(
    SnowflakeId applicationId,
    String interactionToken,
    InteractionResponse payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: const RouteKey(
        method: 'PATCH',
        routeTemplate: '/webhooks/{application_id}/{token}/messages/@original',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/webhooks/${applicationId.value}/$interactionToken/messages/@original',
      ),
      body: payload.toMessageJson(),
      idempotent: true,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) return Message.fromJson(_jsonMap(decoded));
    throw const DiscordSerializationException(
      'Interaction original-response edit must return a JSON object',
    );
  }

  Future<Message> sendInteractionFollowUp(
    SnowflakeId applicationId,
    String interactionToken,
    InteractionResponse payload,
  ) async {
    _ensureOpen();
    final request = RestRequest(
      route: const RouteKey(
        method: 'POST',
        routeTemplate: '/webhooks/{application_id}/{token}',
      ),
      uri: Uri.parse(
        '${_pipeline.baseUri}/webhooks/${applicationId.value}/$interactionToken',
      ),
      body: payload.toMessageJson(),
      idempotent: false,
    );
    final response = await _manager.execute(request);
    if (response.statusCode >= 400) throw _pipeline.mapError(response);
    final decoded = _pipeline.decodeJson(response);
    if (decoded is Map) return Message.fromJson(_jsonMap(decoded));
    throw const DiscordSerializationException(
      'Interaction follow-up must return a JSON object',
    );
  }

  void _ensureOpen() {
    if (_closed || _manager.isClosed) {
      throw const ClientClosedException();
    }
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await _manager.close();
    if (_ownsTransport) _transport.close();
  }
}
