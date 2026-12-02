# discord_bot_sdk

A pure-Dart SDK for Discord REST API v10 and Gateway v10, designed around a
curated public API, deterministic tests, and explicit resource lifecycles.

## Features

- Immutable core models, forward-compatible JSON handling, and decimal-string
  `SnowflakeId` values.
- Bot-authenticated REST requests, `/gateway/bot` discovery, and a
  server-learned rate-limit engine with major-resource isolation and FIFO
  requeueing after HTTP 429 responses.
- Message create, edit (including tri-state patches), delete, and embed helpers.
- Channel typing indicators with `triggerTyping()` and `typingReply()`.
- Gateway v10 Identify, Ready, heartbeat/ACK monitoring, and session
  snapshot/resume support.
- Typed hot broadcast event streams with no replay for late subscribers.
- Global and guild application-command registration.
- Gateway Interaction response lifecycle: `reply()`, `deferReply()`,
  `editReply()`, and `followUp()`, with local acknowledgement and token-expiry
  guards.
- Injectable transports and clock/timer/randomness/session seams for
  deterministic tests without live Discord credentials.

## Requirements and installation

- Dart SDK `>=3.5.0 <4.0.0`.
- A Discord bot token and only the Gateway intents your application needs.

Add the package to `pubspec.yaml`:

```yaml
dependencies:
  discord_bot_sdk: ^0.1.0
```

## Run a bot

See the runnable [basic bot example](example/basic_bot.dart) and
[slash-command example](example/slash_command_bot.dart). Pass the bot token
through Dart's `DISCORD_BOT_TOKEN` compile-time define as described in the
[Getting Started guide](docs/guide/getting-started.md); never commit or print
the token.

`connect()` completes after the Gateway handshake, not when the bot should
exit. Keep the application alive to receive events and call `close()` during
shutdown. The examples demonstrate a `Ctrl+C` lifecycle with `ProcessSignal.sigint`.

## Lifecycle and intents

`connect()` performs Gateway discovery and starts the handshake; it does not
represent the lifetime of the running bot. `ready` completes after the first
successful Ready/Resumed handshake. Use `disconnect()` to deliberately stop
the Gateway session, and `close()` for final cleanup. The SDK closes resources
it owns while leaving injected transports caller-owned.

Event streams are hot broadcasts and do not replay events to late subscribers.
Subscribe before `connect()` when early events matter. Use only required
intents. `GUILD_MEMBERS`, `GUILD_PRESENCES`, and `MESSAGE_CONTENT` are
privileged and require the appropriate Developer Portal configuration or
approval.

## REST, rate limits, and Interactions

REST requests target `https://discord.com/api/v10` by default and authenticate
with `Authorization: Bot <token>`. Rate-limit buckets are learned from Discord
response headers; channel and other major resources remain isolated. HTTP 429
responses are requeued in FIFO order according to their scope. The SDK does not
automatically retry ambiguous non-idempotent writes.

Interaction initial acknowledgement has a local three-second guard and only
one initial `reply()` or `deferReply()` can win. The token has a local
fifteen-minute expiry guard for original-response edits and follow-ups.
Discord remains authoritative for request acceptance.

## Documentation

The [VitePress documentation site](docs/) includes a
[Getting Started guide](docs/guide/getting-started.md), focused guides for
Gateway/intents, events, messages/embeds, slash commands, Interactions,
rate limits/errors, and testing/limitations, plus a complete
[API Reference](docs/api/index.md).

From the repository root, install the docs dependencies and preview locally:

```sh
pnpm install --frozen-lockfile
pnpm run docs:dev
```

The site is served at `http://localhost:5173`. Build the production site with
`pnpm run docs:build`, or start the development server directly with
`pnpm exec vitepress dev docs`.

## Scope and limitations

This release focuses on core REST and Gateway bot workflows. It does not
include voice/audio, sharding orchestration, HTTP Interaction servers or
webhook signature verification, broad entity/permission caching, uploads,
stickers, polls, message components, modals, autocomplete execution, database
storage, or Flutter-specific dependencies.

## Contributing and license

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before making changes.
`discord_bot_sdk` is distributed under the [MIT License](LICENSE).

---

Codename: **Palmy-Dart** (pronounced **"ปาร์มมี่"** in Thai)
