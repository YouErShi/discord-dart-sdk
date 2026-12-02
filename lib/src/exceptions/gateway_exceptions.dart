import 'discord_exception.dart';

class GatewayConnectionException extends DiscordException {
  const GatewayConnectionException(super.message);
}

class GatewayProtocolException extends DiscordException {
  const GatewayProtocolException(super.message);
}

class GatewayAuthenticationException extends DiscordException {
  const GatewayAuthenticationException(super.message);
}

class GatewayIntentException extends DiscordException {
  const GatewayIntentException(super.message);
}

class GatewayShardingRequiredException extends DiscordException {
  const GatewayShardingRequiredException(super.message);
}
