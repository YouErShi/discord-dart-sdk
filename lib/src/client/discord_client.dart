import 'dart:async';

import '../events/event_dispatcher.dart';
import '../events/event_streams.dart';
import '../events/discord_event.dart';
import '../events/unknown_gateway_event.dart';
import '../exceptions/client_exceptions.dart';
import '../gateway/gateway_client.dart';
import '../gateway/gateway_discovery.dart';
import '../gateway/gateway_intents.dart';
import '../models/interaction.dart';
import '../models/message.dart';
import '../models/snowflake.dart';
import '../models/user.dart';
import '../rest/rest_client.dart';
import '../rest/rest_endpoints/message_endpoints.dart';
import '../models/gateway_payload.dart';
import '../models/embed.dart';
import '../internal/clock.dart';
import '../internal/timer_factory.dart';
import '../logging/discord_logger.dart';
import 'client_options.dart';
import 'client_state.dart';

class RestGatewayDiscovery implements GatewayDiscovery {
  RestGatewayDiscovery(this.rest);
  final DiscordRestClient rest;

  @override
  Future<GatewayDiscoveryInfo> discover() async {
    final info = await rest.getGatewayBot();
    return GatewayDiscoveryInfo(
      url: info.url,
      total: info.sessionStartLimit.total,
      remaining: info.sessionStartLimit.remaining,
      resetAfter: info.sessionStartLimit.resetAfter,
      maxConcurrency: info.sessionStartLimit.maxConcurrency,
    );
  }
}

class DiscordClient {
  DiscordClient({
    required this.token,
    GatewayIntents? intents,
    DiscordClientOptions options = const DiscordClientOptions(),
  })  : options = options,
        intents = intents ?? GatewayIntents(<GatewayIntent>{}) {
    rest = DiscordRestClient(
      token: token,
      baseUri: options.restBaseUri,
      transport: options.httpTransport,
      clock: options.clock ?? const SystemClock(),
      timers: options.timers ?? const SystemTimerFactory(),
      logger: options.logger ?? const NoopDiscordLogger(),
    );
    gateway = GatewayClient(
      token: token,
      intents: this.intents,
      discovery: RestGatewayDiscovery(rest),
      socketFactory: options.gatewaySocketFactory,
      sessionStore: options.sessionStore,
      clock: options.clock ?? const SystemClock(),
      timers: options.timers ?? const SystemTimerFactory(),
      random: options.random,
    );
    _subscription = gateway.payloads.listen(_handlePayload);
  }

  final String token;
  final GatewayIntents intents;
  final DiscordClientOptions options;
  late final DiscordRestClient rest;
  late final GatewayClient gateway;
  final EventStreams events = EventStreams();
  late final EventDispatcher dispatcher = EventDispatcher(events);
  StreamSubscription<GatewayPayload>? _subscription;
  DiscordConnectionState connectionState = DiscordConnectionState.idle;
  bool _closed = false;

  Stream<User> get onReady => events.ready.stream;
  Stream<ResumedEvent> get onResumed => events.resumed.stream;
  Stream<Message> get onMessageCreate => events.messageCreate.stream;
  Stream<Message> get onMessageUpdate => events.messageUpdate.stream;
  Stream<MessageDeleteEvent> get onMessageDelete => events.messageDelete.stream;
  Stream<Interaction> get onInteractionCreate =>
      events.interactionCreate.stream;
  Stream<UnknownGatewayEvent> get onUnknownEvent => events.unknownEvent.stream;
  Stream<Object> get onError => events.error.stream;
  Future<User> get ready => gateway.ready;
  bool get isConnected => gateway.isConnected;

  Future<void> connect() async {
    if (_closed) throw const ClientClosedException();
    connectionState = DiscordConnectionState.connecting;
    await gateway.connect();
    connectionState = gateway.isConnected
        ? DiscordConnectionState.connected
        : DiscordConnectionState.identifying;
  }

  Future<void> disconnect() async {
    if (_closed) return;
    connectionState = DiscordConnectionState.closing;
    await gateway.disconnect();
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    connectionState = DiscordConnectionState.closing;
    await _subscription?.cancel();
    await gateway.close();
    await rest.close();
    await dispatcher.streams.close();
    connectionState = DiscordConnectionState.closed;
  }

  Future<Message> sendMessage(
    SnowflakeId channelId,
    MessageCreatePayload payload,
  ) =>
      rest.sendMessage(channelId, payload);

  Future<Message> sendEmbed(
    SnowflakeId channelId,
    Embed embed,
  ) =>
      rest.sendMessage(
        channelId,
        MessageCreatePayload(embeds: [embed]),
      );

  Future<Message> editMessage(
    SnowflakeId channelId,
    SnowflakeId messageId,
    MessageEditPayload payload,
  ) =>
      rest.editMessage(channelId, messageId, payload);

  Future<void> deleteMessage(
    SnowflakeId channelId,
    SnowflakeId messageId,
  ) =>
      rest.deleteMessage(channelId, messageId);

  void _handlePayload(Object? payload) {
    if (payload is! GatewayPayload) return;
    dispatcher.dispatch(payload);
  }
}
