import 'dart:io';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';

Future<void> main() async {
  final token = const String.fromEnvironment('DISCORD_BOT_TOKEN');
  if (token.isEmpty) {
    throw StateError('DISCORD_BOT_TOKEN is required');
  }

  final client = DiscordClient(
    token: token,
    intents: GatewayIntents(<GatewayIntent>{
      GatewayIntent.guilds,
      GatewayIntent.guildMessages,
      GatewayIntent.messageContent,
    }),
  );

  client.onReady.listen((user) {
    stdout.writeln('Connected and ready as ${user.username ?? user.id.value}.');
  });
  client.onError.listen((error) {
    stderr.writeln('Discord client error (${error.runtimeType}).');
  });
  client.onMessageCreate.listen((message) async {
    if (message.author?.bot == true || message.content != '!ping') return;
    try {
      await client.rest.sendMessage(
        message.channelId,
        const MessageCreatePayload(content: 'pong'),
      );
    } catch (error) {
      stderr.writeln('Could not reply to !ping (${error.runtimeType}).');
    }
  });

  try {
    await client.connect();
    stdout.writeln('Bot is running. Press Ctrl+C to stop.');
    await ProcessSignal.sigint.watch().first;
  } finally {
    await client.close();
  }
}
