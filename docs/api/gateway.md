# Gateway

## Intent types

`GatewayIntent` variants and bit values:

| Value | Bit |
| --- | ---: |
| `guilds` | `1 << 0` |
| `guildMembers` | `1 << 1` |
| `guildModeration` | `1 << 2` |
| `guildExpressions` | `1 << 3` |
| `guildIntegrations` | `1 << 4` |
| `guildWebhooks` | `1 << 5` |
| `guildInvites` | `1 << 6` |
| `guildVoiceStates` | `1 << 7` |
| `guildPresences` | `1 << 8` |
| `guildMessages` | `1 << 9` |
| `guildMessageReactions` | `1 << 10` |
| `guildMessageTyping` | `1 << 11` |
| `directMessages` | `1 << 12` |
| `directMessageReactions` | `1 << 13` |
| `directMessageTyping` | `1 << 14` |
| `messageContent` | `1 << 15` |
| `guildScheduledEvents` | `1 << 16` |
| `autoModerationConfiguration` | `1 << 20` |
| `autoModerationExecution` | `1 << 21` |
| `guildMessagePolls` | `1 << 24` |
| `directMessagePolls` | `1 << 25` |

`GatewayIntents(Iterable<GatewayIntent> intents)` ORs the intent bits.
`GatewayIntents.raw(int value)` accepts any non-negative integer and rejects
negative values. Members: `int value`, `int identifyValue`,
`bool contains(GatewayIntent intent)`, and `GatewayIntents union(GatewayIntents other)`.

## State and discovery

`GatewayState` values are `idle`, `discovering`, `connecting`, `awaitingHello`,
`identifying`, `resuming`, `connected`, `reconnecting`, `backoff`, `closing`,
`closed`, and `failed`.

`GatewayBotInfo` and `GatewaySessionStartLimit` are exported from the REST
discovery model. `RestGatewayDiscovery(DiscordRestClient rest)` is also an
exported class with `Future<GatewayDiscoveryInfo> discover()`, but
`GatewayDiscoveryInfo` is not exported; external callers should normally use
`DiscordClient.connect()`.

## Session seam limitation

`GatewaySessionSnapshot`, `GatewaySessionStore`, and
`InMemoryGatewaySessionStore` are implemented internally but are not exported.
Consequently, a custom durable session store cannot be implemented through the
supported facade today. The `DiscordClientOptions.sessionStore` parameter
references the unexported interface.

Similarly, `GatewaySocket`, `GatewaySocketFactory`, `TimerFactory`,
`RandomSource`, and `GatewayReconnectPolicy` are not facade exports. No public
consumer signatures for those internal protocol mechanisms are promised here.
