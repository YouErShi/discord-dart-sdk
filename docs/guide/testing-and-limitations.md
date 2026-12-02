# Testing and limitations

The public `DiscordClientOptions` constructor accepts:

- `restBaseUri`
- `gatewayUrlOverride`
- `httpTransport` (`HttpTransport?`)
- `gatewaySocketFactory`
- `sessionStore`
- `clock` (`Clock?`)
- `timers`
- `random`
- `logger`

`HttpTransport` is exported and can be implemented with a fake. `Clock` is
exported (`monotonicNow` and `wallNow`), so a custom clock can be supplied.
However, `GatewaySocketFactory`, `GatewaySocket`, `GatewaySessionStore`,
`TimerFactory`, and `RandomSource` are not currently exported. Their names
appear in option field types, but consumers cannot implement those abstractions
through the supported facade. `gatewayUrlOverride` is present in options but is
not currently consumed by `DiscordClient`.

The SDK's shipped tests use deterministic fakes. A consumer fake should avoid
network access and must not contain real bot or Interaction credentials.

## Scope and known limitations

- One Gateway connection; no sharding orchestration.
- No voice, DAVE, uploads, stickers, polls, message components, modals,
  autocomplete execution, webhook signature server, HTTP Interaction server,
  database persistence, or full Discord cache.
- Session storage defaults to in-memory state. A custom store is not currently
  available through the public facade.
- Automatic Gateway reconnect/backoff is not a complete supported runtime
  guarantee.
- Some low-level REST, Gateway, and timer/random testing seams are not exported.
- `DiscordConnectionState` exists, but not every state transition is surfaced
  consistently by the current client implementation.

Consult the API reference for exact public constructors and methods.
