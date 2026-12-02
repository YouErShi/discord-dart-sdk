import 'discord_exception.dart';

class DiscordNetworkException extends DiscordException {
  const DiscordNetworkException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordNetworkException: $message';
}

class DiscordTimeoutException extends DiscordException {
  const DiscordTimeoutException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordTimeoutException: $message';
}

class DiscordBadRequestException extends DiscordException {
  const DiscordBadRequestException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordBadRequestException: $message';
}

class DiscordAuthenticationException extends DiscordException {
  const DiscordAuthenticationException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordAuthenticationException: $message';
}

class DiscordPermissionException extends DiscordException {
  const DiscordPermissionException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordPermissionException: $message';
}

class DiscordNotFoundException extends DiscordException {
  const DiscordNotFoundException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordNotFoundException: $message';
}

class DiscordRateLimitException extends DiscordException {
  const DiscordRateLimitException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordRateLimitException: $message';
}

class DiscordServerException extends DiscordException {
  const DiscordServerException(super.message,
      {super.status, super.code, super.metadata});
  @override
  String toString() => 'DiscordServerException: $message';
}
