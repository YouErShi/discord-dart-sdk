# Rate limits and errors

The REST scheduler learns bucket hashes and pairs them with major-resource
identifiers. It parses relative reset/retry durations and retains a queued
request's completion future when handling a confirmed 429. Scope determines
whether a pause applies globally or to the affected route/bucket. Non-idempotent
operations are not retried after ambiguous transport failures.

`DiscordException` is the exported base exception, with optional `code`,
`status`, and `metadata`. REST subclasses include:

- `DiscordBadRequestException`
- `DiscordAuthenticationException`
- `DiscordPermissionException`
- `DiscordNotFoundException`
- `DiscordRateLimitException`
- `DiscordServerException`
- `DiscordNetworkException`
- `DiscordTimeoutException`
- `DiscordSerializationException`

Other exported exceptions cover closed clients/configuration and Gateway or
Interaction errors; see [Exceptions and logging](/api/exceptions-and-logging).

`DiscordLogger` has `debug` and `error` methods with optional metadata.
`NoopDiscordLogger` discards messages; `RedactingDiscordLogger` wraps another
logger and applies `LogRedactor` to text and nested data. Redaction is a
safeguard, not permission to log credentials or full request/response bodies.

The REST client's currently public `pipeline` and `rateLimitManager` getters
return types not exported by the package facade; they are not recommended
consumer extension points.
