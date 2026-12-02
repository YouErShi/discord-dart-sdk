# Interactions

Subscribe to `onInteractionCreate` before connecting. For slash command data,
parse `interaction.data` with `CommandInteractionData.fromJson`.

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

void handle(DiscordClient client, Interaction interaction) {
  final rawData = interaction.data;
  if (rawData == null) return;
  final command = CommandInteractionData.fromJson(rawData);
  if (command.name != 'ping') return;

  final responder = InteractionClient(
    rest: client.rest,
    interaction: interaction,
    clock: const SystemClock(),
  );
  responder.reply(
    const InteractionResponse(type: 4, content: 'Pong'),
  );
}
```

`InteractionClient` supports `reply`, `deferReply({bool ephemeral = false})`,
`editReply`, and `followUp`. `deferReply` sends callback type 5
(`DEFERRED_CHANNEL_MESSAGE_WITH_SOURCE`); when `ephemeral` is true, the callback
data includes flag 64.

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

Future<void> respondLater(InteractionClient responder) async {
  await responder.deferReply(ephemeral: true);
  await responder.editReply(
    const InteractionResponse(type: 4, content: 'Work complete'),
  );
  await responder.followUp(
    const InteractionResponse(type: 4, content: 'A separate update'),
  );
}
```

`InteractionResponse` takes required `type`, optional `content`, `embeds`, and
`ephemeral`. `type` selects the initial callback response; edits and follow-ups
send message fields (`content`, `embeds`, and optional ephemeral flag) rather
than the callback envelope.

Initial acknowledgment is locally limited to one attempt and three seconds
from `InteractionClient` construction. The clock starts when the helper is
created, not when the Gateway originally received the Interaction. Follow-up
and edit operations are rejected locally after fifteen minutes. Discord remains
authoritative for acceptance.

Interaction tokens are credentials. Do not log them, print complete
`Interaction` JSON, or include them in application diagnostics. The model's
`toString()` omits the token.
