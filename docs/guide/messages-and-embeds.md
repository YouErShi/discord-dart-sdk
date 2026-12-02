# Messages and embeds

`DiscordClient.rest` is a `DiscordRestClient`. `sendMessage` accepts a
`SnowflakeId` channel and `MessageCreatePayload`. A payload must contain
non-empty content or at least one embed.

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

Future<void> send(DiscordRestClient rest, SnowflakeId channelId) async {
  await rest.sendMessage(
    channelId,
    const MessageCreatePayload(
      content: 'Hello',
      allowedMentions: AllowedMentions(parse: []),
    ),
  );

  await rest.sendMessage(
    channelId,
    MessageCreatePayload(embeds: [Embed(title: 'Update')]),
  );
}
```

`AllowedMentions` can specify `parse`, role/user Snowflakes, and
`repliedUser`. If your application must suppress notifications, provide an
explicit allowlist policy rather than relying on message text assumptions.

Use `client.sendEmbed(channelId, embed)` as a convenience for one embed.
`client.deleteMessage(channelId, messageId)` returns `Future<void>`.

## Typing indicators

`DiscordRestClient.triggerTyping(channelId)` sends one typing indicator using
`POST /channels/{channel_id}/typing` and completes on the empty `204` response.
To show typing before preparing and sending a message, use `typingReply`:

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

Future<void> showTyping(DiscordRestClient rest, SnowflakeId channelId) async {
  await rest.triggerTyping(channelId);
}

Future<Message> typingResponse(
  DiscordRestClient rest,
  SnowflakeId channelId,
) {
  return rest.typingReply(
    channelId,
    () async => const MessageCreatePayload(content: 'Here is the result'),
  );
}
```

`typingReply` waits for the indicator request before invoking the callback.
If the callback throws, the error is propagated and no message is sent. The
indicator is a single request; applications that need it refreshed while doing
long-running work should trigger it again explicitly.

## Editing

`MessageEditPayload.content` distinguishes:

- `MessageEditUnset()` — omit `content`.
- `MessageEditSet<String>('...')` — send a string.
- `MessageEditSetNull()` — send JSON null.

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

final patch = MessageEditPayload(
  content: MessageEditSet<String>('Updated'),
);
```

`editMessage(channelId, messageId, payload)` returns `Future<Message>`. The
current payload exposes a tri-state field for `content`; other patchable fields
are not yet modeled by this class.
