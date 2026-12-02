# Client and REST

## `DiscordClient`

Constructor:

`DiscordClient({required String token, GatewayIntents? intents, DiscordClientOptions options = const DiscordClientOptions()})`

Public properties:

| Member | Type |
| --- | --- |
| `token` | `String` |
| `intents` | `GatewayIntents` |
| `options` | `DiscordClientOptions` |
| `rest` | `DiscordRestClient` |
| `gateway` | `GatewayClient` |
| `connectionState` | `DiscordConnectionState` |
| `isConnected` | `bool` |
| `ready` | `Future<User>` |

The `gateway` property exposes a class that is not exported from the facade;
prefer the client-level operations and streams.

Methods:

- `Future<void> connect()`
- `Future<void> disconnect()`
- `Future<void> close()`
- `Future<Message> sendMessage(SnowflakeId channelId, MessageCreatePayload payload)`
- `Future<Message> sendEmbed(SnowflakeId channelId, Embed embed)`
- `Future<Message> editMessage(SnowflakeId channelId, SnowflakeId messageId, MessageEditPayload payload)`
- `Future<void> deleteMessage(SnowflakeId channelId, SnowflakeId messageId)`

`connect()` throws `ClientClosedException` if called after close. Network and
Gateway errors may surface during connection or through `onError`.

## `DiscordClientOptions`

Const constructor fields:

| Parameter/property | Type |
| --- | --- |
| `restBaseUri` | `Uri?` |
| `gatewayUrlOverride` | `Uri?` |
| `httpTransport` | `HttpTransport?` |
| `gatewaySocketFactory` | `GatewaySocketFactory?` (not exported) |
| `sessionStore` | `GatewaySessionStore?` (not exported) |
| `clock` | `Clock?` |
| `timers` | `TimerFactory?` (not exported) |
| `random` | `RandomSource?` (not exported) |
| `logger` | `DiscordLogger?` |

The options object is const but the current implementation does not defensively
wrap or validate these values. `gatewayUrlOverride` is currently unused.

## `DiscordConnectionState`

Enum values: `idle`, `connecting`, `identifying`, `resuming`, `connected`,
`reconnecting`, `closing`, `closed`, `failed`.

## Clock

`Clock` is an `abstract interface class` with read-only
`Duration get monotonicNow` and `DateTime get wallNow`.
`SystemClock()` is the exported system implementation. A custom clock can be
implemented in consumer code and passed through `DiscordClientOptions.clock`
or directly to `DiscordRestClient` / `InteractionClient`.

## `DiscordRestClient`

Constructor:

`DiscordRestClient({required String token, Uri? baseUri, HttpTransport? transport, Clock clock = const SystemClock(), TimerFactory timers = const SystemTimerFactory(), DiscordLogger logger = const NoopDiscordLogger()})`

Public methods:

- `Future<GatewayBotInfo> getGatewayBot()`
- `Future<Message> sendMessage(SnowflakeId channelId, MessageCreatePayload payload)`
- `Future<void> triggerTyping(SnowflakeId channelId)`
- `Future<Message> typingReply(SnowflakeId channelId, FutureOr<MessageCreatePayload> Function() action)`
- `Future<Message> editMessage(SnowflakeId channelId, SnowflakeId messageId, MessageEditPayload payload)`
- `Future<void> deleteMessage(SnowflakeId channelId, SnowflakeId messageId)`
- `Future<ApplicationCommand> registerGlobalCommand(SnowflakeId applicationId, Map<String, Object?> payload)`
- `Future<ApplicationCommand> registerGuildCommand(SnowflakeId applicationId, SnowflakeId guildId, Map<String, Object?> payload)`
- `Future<void> sendInteractionCallback(SnowflakeId interactionId, String interactionToken, InteractionResponse payload)`
- `Future<Message> editInteractionOriginal(SnowflakeId applicationId, String interactionToken, InteractionResponse payload)`
- `Future<Message> sendInteractionFollowUp(SnowflakeId applicationId, String interactionToken, InteractionResponse payload)`
- `Future<void> close()`

The getters `pipeline` and `rateLimitManager` return unexported implementation
types. Avoid using them as extension points. An internally-created HTTP
transport is closed by `close()`; an injected transport remains caller-owned.
`FutureOr` in the `typingReply` callback signature is from `dart:async`.

## HTTP surface

- `HttpTransport` is an `abstract interface class` with
  `Future<HttpResponse> send(HttpRequest request)` and `void close()`.
- `PackageHttpTransport([http.Client? client])` adapts `package:http`; `close()`
  closes only an internally-created `http.Client`.
- `HttpRequest({required String method, required Uri uri, Map<String,String> headers = const {}, Object? body})`.
- `HttpResponse({required int statusCode, Map<String,String> headers = const {}, String body = ''})`; `String? header(String name)` performs case-insensitive lookup.

`http.Client` is a type from the direct `http` dependency and is not re-exported
by this package.

## Gateway discovery models

- `GatewayBotInfo({required Uri url, required int shards, required GatewaySessionStartLimit sessionStartLimit})`; `factory GatewayBotInfo.fromJson(Object? value)`.
- `GatewaySessionStartLimit({required int total, required int remaining, required Duration resetAfter, required int maxConcurrency})`; `factory GatewaySessionStartLimit.fromJson(Map<String,Object?> json)`.

`DiscordRestClient.getGatewayBot()` returns the Gateway URL and session-start
metadata from `/gateway/bot`.
