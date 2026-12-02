import 'discord_exception.dart';

class InteractionExpiredException extends DiscordException {
  const InteractionExpiredException(super.message);
}

class InteractionAlreadyAcknowledgedException extends DiscordException {
  const InteractionAlreadyAcknowledgedException(super.message);
}
