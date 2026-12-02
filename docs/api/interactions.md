# Interactions and commands

## Interaction response

`InteractionResponse({required int type, String? content, List<Embed> embeds = const [], bool ephemeral = false})`; fields match the constructor.
`JsonMap toJson()` serializes the callback envelope and writes `flags: 64`
inside `data` for ephemeral responses. `JsonMap toMessageJson()` serializes
the message body used by original-response edits and follow-ups, without the
callback `type` wrapper.

## Interaction client and state

- `InteractionClient({required DiscordRestClient rest, required Interaction interaction, required Clock clock})`.
- `Future<void> reply(InteractionResponse response)`.
- `Future<void> deferReply({bool ephemeral = false})`.
- `Future<Message> editReply(InteractionResponse response)`.
- `Future<Message> followUp(InteractionResponse response)`.
- `InteractionTokenState({required String interactionId, required Duration receivedAt, required Clock clock})`.

`InteractionTokenState` properties: `interactionId`, `receivedAt`,
`InteractionResponseState state`, `bool isExpired`, `bool initialDeadlineExpired`.
Methods: `claimInitial()`, `markReplied()`, `markDeferred()`, `markFailed()`.
`InteractionResponseState` values: `unacknowledged`, `replied`, `deferred`,
`expired`, `failed`.

`claimInitial()` can throw `InteractionExpiredException` or
`InteractionAlreadyAcknowledgedException`. Reply/defer marks the state before
the REST request and marks it `failed` if the callback request fails. The
deadline is measured from helper construction.

`deferReply(ephemeral: true)` sends callback type 5 with ephemeral flag 64.
After a defer, `editReply` edits the original response and `followUp` creates a
separate webhook message. Their JSON bodies contain message fields, not the
initial callback envelope.

```dart
await responder.deferReply(ephemeral: true);
await responder.editReply(
  const InteractionResponse(type: 4, content: 'Finished'),
);
await responder.followUp(
  const InteractionResponse(type: 4, content: 'Additional details'),
);
```

## Commands

- `CommandChoice({required String name, required Object value})`; `toJson()`.
- `CommandOption({required int type, required String name, String? description, bool? required, List<CommandChoice> choices = const []})`; `toJson()`.
- `CommandBuilder(String name, {String? description, int type = 1})`; `CommandBuilder addOption(CommandOption option)`; `Map<String,Object?> build()`.
- `CommandRegistry(DiscordRestClient rest)`; `Future<ApplicationCommand> registerGlobal(SnowflakeId applicationId, CommandBuilder command)`; `Future<ApplicationCommand> registerGuild(SnowflakeId applicationId, SnowflakeId guildId, CommandBuilder command)`.
- `CommandOptionValue({required String name, required Object value, int? type})`.
- `CommandInteractionData({required String name, List<CommandOptionValue> options = const []})`; `factory CommandInteractionData.fromJson(Object? value)`.

`CommandBuilder.build()` can throw `ArgumentError` for the validations described
in the [slash-command guide](/guide/slash-commands). Unknown option integer
types are retained.
