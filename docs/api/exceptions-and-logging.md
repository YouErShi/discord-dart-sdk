# Exceptions and logging

## Exception classes

`DiscordException(String message, {int? code, int? status, Map<String,Object?> metadata = const {}})` exposes `message`, `code`, `status`, and `metadata`.

Exported subclasses:

- `DiscordSerializationException(String message, {int? code, int? status})`
- `DiscordNetworkException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordTimeoutException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordBadRequestException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordAuthenticationException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordPermissionException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordNotFoundException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordRateLimitException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordServerException(String message, {int? status, int? code, Map<String,Object?> metadata = const {}})`
- `DiscordConfigurationException(String message)`
- `ClientClosedException([String message = 'The Discord client is closed'])`
- `GatewayConnectionException(String message)`
- `GatewayProtocolException(String message)`
- `GatewayAuthenticationException(String message)`
- `GatewayIntentException(String message)`
- `GatewayShardingRequiredException(String message)`
- `InteractionExpiredException(String message)`
- `InteractionAlreadyAcknowledgedException(String message)`

Each inherits the base safe `toString()` contract, with REST subtypes
overriding the displayed class name.

## Logging

- `DiscordLogger` is an `abstract interface class`:
  `void debug(String message, [Map<String,Object?> metadata = const {}])` and
  `void error(String message, [Map<String,Object?> metadata = const {}])`.
- `NoopDiscordLogger()` implements both methods without output.
- `RedactingDiscordLogger(DiscordLogger delegate)` wraps a logger and exposes
  `delegate` and `redactor`.
- `LogRedactor()` exposes `String redactText(String text)`,
  `Object? redact(Object? value)`, and `String redactJson(String json)`.

The redactor replaces Bot authorization text and sensitive token-key values in
nested maps/lists. Avoid logging credentials even when using the redactor.
