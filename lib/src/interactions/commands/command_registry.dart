import '../../models/application_command.dart';
import '../../models/snowflake.dart';
import '../../rest/rest_client.dart';
import 'command_builder.dart';

class CommandRegistry {
  CommandRegistry(this.rest);
  final DiscordRestClient rest;

  Future<ApplicationCommand> registerGlobal(
    SnowflakeId applicationId,
    CommandBuilder command,
  ) =>
      rest.registerGlobalCommand(applicationId, command.build());

  Future<ApplicationCommand> registerGuild(
    SnowflakeId applicationId,
    SnowflakeId guildId,
    CommandBuilder command,
  ) =>
      rest.registerGuildCommand(applicationId, guildId, command.build());
}
