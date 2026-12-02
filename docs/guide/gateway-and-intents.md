# Gateway and intents

## Intents

`GatewayIntent` enumerates supported intent bits. Pass an iterable to
`GatewayIntents`; the current `DiscordClient` default is an empty bitfield, so
choose the intents your bot requires:

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

final intents = GatewayIntents({
  GatewayIntent.guilds,
  GatewayIntent.guildMessages,
});
```

The privileged intent values are `guildMembers`, `guildPresences`, and
`messageContent`. Enable/obtain approval for privileged intents in the
Developer Portal. The SDK cannot determine whether Discord has approved them.

## Client lifecycle

- `connect()` starts discovery and opens the Gateway connection; it does not
  wait for Ready.
- `ready` is a `Future<User>` completed by the first valid READY dispatch.
- `isConnected` becomes true when the Gateway client handles READY or RESUMED.
- `disconnect()` clears the saved session and closes the socket.
- `close()` is idempotent and disposes the Gateway, REST client, and event
  controllers.

`DiscordConnectionState` has `idle`, `connecting`, `identifying`, `resuming`,
`connected`, `reconnecting`, `closing`, `closed`, and `failed`.

## Sessions and Resume

The implementation has `GatewaySessionSnapshot`,
`GatewaySessionStore`, and `InMemoryGatewaySessionStore`, but these declarations
are not currently exported from the package facade. Therefore a consumer using
only the supported import cannot implement or inject a custom session store.
The client uses in-memory session state by default.

The Gateway implementation can send Resume using a stored session after it
opens a connection. Automatic reconnect/backoff after socket teardown is not
currently exposed as a complete supported lifecycle; do not rely on reconnect
as a production guarantee.

## Gateway state details

`GatewayState` lists internal protocol states and is exported. Gateway socket
factories, reconnect policy configuration, and the `gatewayUrlOverride` option
are not fully exposed as documented customization APIs. See
[testing and limitations](/guide/testing-and-limitations).
