import '../models/user.dart';
import '../models/snowflake.dart';

class ReadyEvent {
  const ReadyEvent(this.user);
  final User user;
}

class ResumedEvent {
  const ResumedEvent();
}

class MessageDeleteEvent {
  const MessageDeleteEvent({
    required this.messageId,
    required this.channelId,
    this.guildId,
  });
  final SnowflakeId messageId;
  final SnowflakeId channelId;
  final SnowflakeId? guildId;
}
