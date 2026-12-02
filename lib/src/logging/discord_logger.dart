import 'log_redactor.dart';

abstract interface class DiscordLogger {
  void debug(String message, [Map<String, Object?> metadata = const {}]);
  void error(String message, [Map<String, Object?> metadata = const {}]);
}

class NoopDiscordLogger implements DiscordLogger {
  const NoopDiscordLogger();
  @override
  void debug(String message, [Map<String, Object?> metadata = const {}]) {}
  @override
  void error(String message, [Map<String, Object?> metadata = const {}]) {}
}

class RedactingDiscordLogger implements DiscordLogger {
  RedactingDiscordLogger(this.delegate);

  final DiscordLogger delegate;
  final LogRedactor redactor = const LogRedactor();

  @override
  void debug(String message, [Map<String, Object?> metadata = const {}]) =>
      delegate.debug(redactor.redactText(message),
          redactor.redact(metadata) as Map<String, Object?>);

  @override
  void error(String message, [Map<String, Object?> metadata = const {}]) =>
      delegate.error(redactor.redactText(message),
          redactor.redact(metadata) as Map<String, Object?>);
}
