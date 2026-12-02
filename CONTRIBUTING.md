# Contributing to discord_bot_sdk

Thank you for helping improve `discord_bot_sdk`. The project aims to provide a
small, reliable, pure-Dart Discord REST v10 and Gateway v10 SDK. Contributions
should preserve its strict module boundaries, forward-compatible models, safe
handling of credentials, and deterministic testability.

Please review the supported scope below before proposing a feature. A feature
being available in Discord's API does not automatically make it part of this
SDK's first-release scope.

## Project scope

Currently in scope:

- Bot-token authentication, Gateway discovery, Identify, heartbeat/ACK
  monitoring, session state, and Resume.
- Configurable Gateway intents and typed broadcast events.
- Core Discord models, Snowflake IDs, and forward-compatible JSON handling.
- REST message create/edit/delete, embeds, channel typing indicators, and
  global/guild application-command registration.
- Gateway-delivered slash-command Interactions with initial reply/defer,
  original-response edit, and follow-up helpers.
- Injectable transports and time/randomness seams for deterministic tests.

Out of scope unless the project specification is explicitly revised:

- Voice connections, encryption, DAVE, and audio streaming.
- Shard orchestration, a broad guild/member/channel cache, or permission
  resolution engine.
- HTTP Interaction servers, webhook signature verification, and inbound
  webhooks.
- File uploads, stickers, polls, message components, modals, and autocomplete
  execution.
- A built-in database or persistence adapter.
- Flutter-specific dependencies or UI integrations.

Preserve unknown Discord fields and event/opcode values where the models or
protocol require forward compatibility; do not turn that requirement into
speculative feature APIs.

## Development environment

Required:

- Dart SDK `>=3.5.0 <4.0.0`; CI tests against Dart `3.5.0` and `stable`.
- Node.js and pnpm for the VitePress documentation site.
- Git.

Clone the repository and install dependencies:

```sh
git clone https://github.com/YouErShi/discord-dart-sdk
cd discord-dart-sdk
dart pub get
pnpm install --frozen-lockfile
```

Use `pubspec.yaml` and the root `pnpm-lock.yaml` for the selected dependency
versions. Do not add a dependency just to replace functionality available in
the Dart SDK or an existing project dependency.

## Architecture and dependency rules

### Public facade

`lib/discord_bot_sdk.dart` is the curated, supported package entry point.
Consumer code, examples, and documentation must import SDK APIs through:

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';
```

Everything under `lib/src/` is implementation detail. Do not document
`package:discord_bot_sdk/src/...` imports or add facade exports for internal
queues, transports, timers, route keys, sockets, or protocol machinery merely
to make a test or example easier.

### Acyclic module boundaries

- `models/` imports Dart SDK libraries only. Models must not depend on REST,
  Gateway, clients, events, Interactions, logging, exceptions, or external
  packages.
- `exceptions/` remains transport-independent.
- `rest/` may use models and transport-neutral errors, but must not depend on
  `events/` or event controllers.
- `gateway/` uses the narrow Gateway discovery contract; it must not call REST
  endpoint implementations directly.
- `events/` describes/delivers events and must not perform network operations.
- `client/` composes the modules and owns lifecycle coordination; protocol
  behavior belongs in the responsible module, not in a monolithic client.

Keep dependencies locked and intentional. When an approved dependency change
is needed, update the relevant manifest and lockfile, explain why the existing
SDK or packages are insufficient, and verify the resulting dependency graph.
Keep the HTTP and WebSocket stacks already selected by the project; do not add
a second transport stack without an explicit architectural need.

## Coding standards and domain invariants

- Use Dart 3 language features with sound null safety. Match surrounding style,
  and keep the analyzer clean. The canonical format follows the stable Dart
  formatter; CI runs the format check on stable only.
- Models are immutable: use final fields and defensive, unmodifiable copies
  for collection inputs.
- `SnowflakeId` is backed by a decimal `String`. Never convert IDs through
  Dart `int` or floating-point values; this can lose precision.
- Keep manual `fromJson`/`toJson` adapters consistent with existing models.
  Validate required fields and types, preserve unknown fields in `extraFields`
  where supported, and retain future-compatible wire values.
- Normalize timestamps to UTC. Preserve absent, explicit-null, and present
  values when the model contract distinguishes them.
- Message edit patches are tri-state: unset omits a field, set sends its value,
  and set-null emits JSON `null`. Do not collapse these states.
- Gateway outbound frame limits are measured in UTF-8 bytes, not character
  count.
- Treat bot and Interaction tokens as secrets. Redact them from `toString()`,
  logs, exception messages/metadata, diagnostics, fixtures, and test snapshots.
  Use synthetic values in tests and never paste real credentials into source
  or documentation.
- Respect explicit async lifecycle and resource ownership. Close SDK-owned
  resources, do not close caller-owned injected transports, and avoid retrying
  ambiguous non-idempotent operations.

## Deterministic testing

Tests must not require a live Discord account, real token, or network access.
Use fake HTTP transports and scripted WebSocket doubles to assert request
routes, headers, payloads, ordering, and protocol transitions.

Prefer the existing seams for `Clock`, `TimerFactory`, `RandomSource`, and
injected transports. Use `fake_async` for deterministic timer-driven behavior
and `mocktail` where interaction-based mocks improve clarity; simple fakes are
often easier to inspect for protocol and transport tests. Do not introduce
wall-clock sleeps where fake time or a completer can express the intended
ordering.

Tests should cover observable contracts and important edge cases, including
error propagation, major-resource rate-limit isolation, concurrent
acknowledgement behavior, cleanup, and secret redaction. Package-internal
tests may exercise internal seams, but do not expose private implementation
types as public API solely to make them testable.

## Documentation and VitePress

When adding or changing a public API, update both the relevant guide under
`docs/guide/` and its API reference under `docs/api/`. Document only actual
facade exports and signatures. Dart snippets must import the SDK only through
`package:discord_bot_sdk/discord_bot_sdk.dart`; never use `lib/src/` imports.
Use no real tokens or credentials, and keep examples consistent with the
implemented behavior.

Build the site from the repository root:

```sh
pnpm run docs:build
```

Check internal links and rendered output when changing navigation or page
structure. For local preview, run `pnpm run docs:dev`.

## Pull requests and verification

1. Create a focused branch from the current base, for example
   `feature/channel-typing` or `fix/interaction-ack`.
2. Keep changes scoped to one behavior or documentation concern and update
   directly related tests and docs.
3. Use Conventional Commits, such as `feat(rest): add channel typing helper`
   or `docs: explain interaction deferrals`.
4. Before opening a pull request, run this checklist from the repository root.
   Canonical formatting follows the stable Dart formatter. The analyzer must
   report zero errors, warnings, and lint infos; infos are treated as failures,
   including `prefer_initializing_formals`:

   ```sh
   dart format --output=none --set-exit-if-changed .
   dart analyze --fatal-infos
   dart test
   pnpm run docs:build
   ```

5. Perform a secret-redaction audit: review logs, exception output, fixtures,
   and snapshots; verify that tests cover token redaction and that no real
   credentials appear in the diff.
6. Review the diff for accidental files, unsupported scope, and generated
   output.
7. Summarize the behavior changed, tests run, documentation updates, and any
   remaining limitations in the pull request description.

Do not claim live Discord validation unless it was explicitly authorized and
performed with environment-provided credentials that were never logged or
persisted.
