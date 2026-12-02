import 'discord_exception.dart';

class DiscordSerializationException extends DiscordException {
  const DiscordSerializationException(super.message,
      {super.code, super.status});

  @override
  String toString() => 'DiscordSerializationException: $message';
}
