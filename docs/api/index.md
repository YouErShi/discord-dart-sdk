# Public API overview

The supported package import is:

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';
```

This reference inventories every export in `lib/discord_bot_sdk.dart`.
Signatures below reflect current code, including fields that expose types which
are not themselves exported. Those gaps are called out rather than treated as
supported extension points.

## Export map

| Reference | Export groups |
| --- | --- |
| [Client and REST](./client) | `DiscordClient`, options/state, REST facade, transport/request/response, Gateway discovery result models |
| [Gateway](./gateway) | Intents, state, session-related exports and current export limitations |
| [Events](./events) | Ready/resumed/delete/unknown event value types and client streams |
| [Models](./models) | Snowflakes, core models, embeds, commands, Gateway payload, message payloads |
| [Interactions and commands](./interactions) | Responses, token state, command builders/options/registry |
| [Exceptions and logging](./exceptions-and-logging) | Exception classes, logger and redactor |

## Not exported

Although referenced in public option or getter signatures, these types are not
exported through the facade: `GatewaySocketFactory`, `GatewaySocket`,
`GatewaySessionStore`, `GatewaySessionSnapshot`, `InMemoryGatewaySessionStore`,
`GatewayDiscoveryInfo`, `GatewayDiscovery`, `TimerFactory`, `RandomSource`,
`RequestPipeline`, and `RateLimitManager`. They are not stable consumer APIs.
