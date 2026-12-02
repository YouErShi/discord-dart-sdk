# Getting started

## Requirements

- Dart SDK `>=3.5.0 <4.0.0`.
- A Discord application and bot configured in the Discord Developer Portal.
- A bot token supplied at runtime as a compile-time define.

## Install

Add the package dependency to `pubspec.yaml`:

```yaml
dependencies:
  discord_bot_sdk: ^0.1.0
```

Then run `dart pub get`.

## Configure Discord

Create an application and bot in the Developer Portal, invite the bot to a
test guild, and enable only the Gateway intents the bot needs. Privileged
intents such as Message Content need Developer Portal configuration and may
require approval.

## Supply the token safely

The examples read `DISCORD_BOT_TOKEN` using `String.fromEnvironment`. Do not
commit credentials or paste them into documentation. In PowerShell, set the
environment variable for the current shell, then pass it to the Dart define:

```powershell
$env:DISCORD_BOT_TOKEN = 'replace-with-your-bot-token'
dart run --define=DISCORD_BOT_TOKEN=$env:DISCORD_BOT_TOKEN .\example\basic_bot.dart
```

The slash-command example also requires application and test guild IDs:

```powershell
dart run --define=DISCORD_BOT_TOKEN=$env:DISCORD_BOT_TOKEN --define=DISCORD_APPLICATION_ID=YOUR_APPLICATION_ID --define=DISCORD_TEST_GUILD_ID=YOUR_TEST_GUILD_ID .\example\slash_command_bot.dart
```

Avoid putting a real token directly in a command that may be saved to shell
history or process listings.

## Minimal bot

```dart
import 'dart:io';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';

Future<void> main() async {
  const token = String.fromEnvironment('DISCORD_BOT_TOKEN');
  if (token.isEmpty) throw StateError('DISCORD_BOT_TOKEN is required');

  final client = DiscordClient(
    token: token,
    intents: GatewayIntents({
      GatewayIntent.guilds,
      GatewayIntent.guildMessages,
      GatewayIntent.messageContent,
    }),
  );
  client.onReady.listen((user) {
    stdout.writeln('Ready as ${user.username ?? user.id.value}');
  });
  client.onError.listen((error) {
    stderr.writeln('Discord error (${error.runtimeType})');
  });
  client.onMessageCreate.listen((message) async {
    if (message.author?.bot == true || message.content != '!ping') return;
    await client.rest.sendMessage(
      message.channelId,
      const MessageCreatePayload(content: 'pong'),
    );
  });

  try {
    await client.connect();
    await ProcessSignal.sigint.watch().first;
  } finally {
    await client.close();
  }
}
```

`connect()` starts the Gateway connection; it is not a process-lifetime wait.
Keep the process alive explicitly (here until Ctrl+C / `sigint`) and close the
client in `finally`.
