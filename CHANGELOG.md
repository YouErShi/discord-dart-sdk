# Changelog

## [0.1.0] - 2026-12-03

Initial release of `discord_bot_sdk` (Codename: Palmy-Dart).

- Add a pure-Dart Discord REST API v10 and Gateway v10 SDK for Dart `>=3.5.0`.
- Add immutable Discord domain models and decimal-string `SnowflakeId` values.
- Implement Gateway discovery, Identify/Ready, jittered heartbeat monitoring,
  Dispatch sequence tracking, session Resume, Opcode 7 and both Opcode 9
  branches, and typed `GatewayIntents`.
- Add server-learned REST rate limits with bucket-hash and major-resource
  isolation, scoped FIFO 429 requeueing, and idempotency-aware retries.
- Add typed hot broadcast event streams, message create/edit/delete and Embed
  helpers, tri-state edit patches, and channel typing helpers
  (`triggerTyping`, `typingReply`).
- Add global and guild application-command registration and Interaction
  responses (`reply`, `deferReply`, `editReply`, `followUp`) with local
  acknowledgement/expiry guards and secret redaction.
- Publish VitePress guides and API reference, runnable bot examples,
  contributor guidance, and the MIT license.
