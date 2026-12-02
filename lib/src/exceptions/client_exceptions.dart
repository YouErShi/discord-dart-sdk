import 'discord_exception.dart';

class DiscordConfigurationException extends DiscordException {
  const DiscordConfigurationException(super.message);
  @override
  String toString() => 'DiscordConfigurationException: $message';
}

class ClientClosedException extends DiscordException {
  const ClientClosedException([super.message = 'The Discord client is closed']);
  @override
  String toString() => 'ClientClosedException: $message';
}
