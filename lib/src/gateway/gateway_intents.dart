enum GatewayIntent {
  guilds(1 << 0),
  guildMembers(1 << 1),
  guildModeration(1 << 2),
  guildExpressions(1 << 3),
  guildIntegrations(1 << 4),
  guildWebhooks(1 << 5),
  guildInvites(1 << 6),
  guildVoiceStates(1 << 7),
  guildPresences(1 << 8),
  guildMessages(1 << 9),
  guildMessageReactions(1 << 10),
  guildMessageTyping(1 << 11),
  directMessages(1 << 12),
  directMessageReactions(1 << 13),
  directMessageTyping(1 << 14),
  messageContent(1 << 15),
  guildScheduledEvents(1 << 16),
  autoModerationConfiguration(1 << 20),
  autoModerationExecution(1 << 21),
  guildMessagePolls(1 << 24),
  directMessagePolls(1 << 25);

  const GatewayIntent(this.bit);
  final int bit;
}

class GatewayIntents {
  GatewayIntents(Iterable<GatewayIntent> intents)
      : value = intents.fold<int>(0, (result, intent) => result | intent.bit);

  GatewayIntents.raw(this.value) {
    if (value < 0) {
      throw ArgumentError.value(value, 'value', 'Intent bitfield is negative');
    }
  }

  final int value;

  bool contains(GatewayIntent intent) => value & intent.bit != 0;
  GatewayIntents union(GatewayIntents other) =>
      GatewayIntents.raw(value | other.value);
  int get identifyValue => value;
}
