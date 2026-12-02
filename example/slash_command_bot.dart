import 'dart:io';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';

Future<void> main() async {
  final token = const String.fromEnvironment('DISCORD_BOT_TOKEN');
  final applicationId = const String.fromEnvironment('DISCORD_APPLICATION_ID');
  final guildId = const String.fromEnvironment('DISCORD_TEST_GUILD_ID');
  if (token.isEmpty || applicationId.isEmpty || guildId.isEmpty) {
    throw StateError(
      'DISCORD_BOT_TOKEN, DISCORD_APPLICATION_ID, and '
      'DISCORD_TEST_GUILD_ID are required',
    );
  }

  final client = DiscordClient(
    token: token,
    intents: GatewayIntents(<GatewayIntent>{GatewayIntent.guilds}),
  );
  final registry = CommandRegistry(client.rest);
  final command = CommandBuilder('ping', description: 'Reply with pong');

  client.onReady.listen((user) {
    stdout.writeln('Connected and ready as ${user.username ?? user.id.value}.');
  });
  client.onError.listen((error) {
    stderr.writeln('Discord client error (${error.runtimeType}).');
  });
  client.onInteractionCreate.listen((interaction) async {
    final interactionClient = InteractionClient(
      rest: client.rest,
      interaction: interaction,
      clock: const SystemClock(),
    );
    try {
      await interactionClient.reply(
        const InteractionResponse(type: 4, content: 'Pong'),
      );
    } catch (error) {
      stderr
          .writeln('Could not respond to interaction (${error.runtimeType}).');
    }
  });

  try {
    await client.connect();
    await client.ready;
    await registry.registerGuild(
      SnowflakeId(applicationId),
      SnowflakeId(guildId),
      command,
    );
    stdout.writeln('Slash command registered. Press Ctrl+C to stop.');
    await ProcessSignal.sigint.watch().first;
  } finally {
    await client.close();
  }
}
