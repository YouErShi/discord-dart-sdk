# Events

## Client event streams

See [events and streams](/guide/events-and-streams) for delivery semantics.
The exact `DiscordClient` getters are:

- `Stream<User> onReady`
- `Stream<ResumedEvent> onResumed`
- `Stream<Message> onMessageCreate`
- `Stream<Message> onMessageUpdate`
- `Stream<MessageDeleteEvent> onMessageDelete`
- `Stream<Interaction> onInteractionCreate`
- `Stream<UnknownGatewayEvent> onUnknownEvent`
- `Stream<Object> onError`

## Exported event value types

- `ReadyEvent(User user)` with `final User user`. Note: `DiscordClient.onReady`
  emits `User`, not `ReadyEvent`.
- `ResumedEvent()` has no fields.
- `MessageDeleteEvent({required SnowflakeId messageId, required SnowflakeId channelId, SnowflakeId? guildId})`.
- `UnknownGatewayEvent({required String eventName, required int? sequence, required Object? rawData})`. `rawData` is defensively copied for maps/lists.

`UnknownGatewayEvent.clone(Object? value)` is also public static.
