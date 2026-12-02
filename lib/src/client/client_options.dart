import '../internal/clock.dart';
import '../internal/random_source.dart';
import '../internal/timer_factory.dart';
import '../logging/discord_logger.dart';
import '../rest/http_transport.dart';
import '../gateway/gateway_connection.dart';
import '../gateway/gateway_session.dart';

class DiscordClientOptions {
  const DiscordClientOptions({
    this.restBaseUri,
    this.gatewayUrlOverride,
    this.httpTransport,
    this.gatewaySocketFactory,
    this.sessionStore,
    this.clock,
    this.timers,
    this.random,
    this.logger,
  });

  final Uri? restBaseUri;
  final Uri? gatewayUrlOverride;
  final HttpTransport? httpTransport;
  final GatewaySocketFactory? gatewaySocketFactory;
  final GatewaySessionStore? sessionStore;
  final Clock? clock;
  final TimerFactory? timers;
  final RandomSource? random;
  final DiscordLogger? logger;
}
