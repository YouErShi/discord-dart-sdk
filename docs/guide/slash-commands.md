# Slash commands

Build a command with `CommandBuilder`, then register it with
`CommandRegistry.registerGlobal` or `registerGuild`.

```dart
import 'package:discord_bot_sdk/discord_bot_sdk.dart';

final ping = CommandBuilder('ping', description: 'Reply with pong');
final choice = CommandChoice(name: 'blue', value: 'blue');
final color = CommandOption(
  type: 3,
  name: 'color',
  description: 'Choose a color',
  choices: [choice],
);
ping.addOption(color);
```

`CommandBuilder.build()` currently validates name length/characters, chat-input
description length, and at most 25 top-level options. It does not implement all
Discord command validation rules.

Global registration posts to
`/applications/{application_id}/commands`; guild registration posts to
`/applications/{application_id}/guilds/{guild_id}/commands`. Guild commands
are useful for development. The current public API does not expose a bulk
overwrite operation, so no destructive synchronization method is documented.

The model-level `ApplicationCommand`, `ApplicationCommandOption`, and
`ApplicationCommandChoice` include localization fields for JSON models. The
current `CommandBuilder`/`CommandOption` helper does not expose localization
configuration.
