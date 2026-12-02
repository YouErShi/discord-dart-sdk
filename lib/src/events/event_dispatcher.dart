import '../exceptions/serialization_exception.dart';
import '../models/gateway_payload.dart';
import '../models/interaction.dart';
import '../models/message.dart';
import '../models/snowflake.dart';
import '../models/user.dart';
import 'discord_event.dart';
import 'event_streams.dart';
import 'unknown_gateway_event.dart';

class EventDispatcher {
  EventDispatcher(this.streams);
  final EventStreams streams;

  void dispatch(GatewayPayload payload) {
    final name = payload.eventName;
    if (name == null) return;
    try {
      switch (name) {
        case 'READY':
          final readyData = payload.data;
          if (readyData is! Map) {
            throw const DiscordSerializationException(
              'READY data must be an object',
            );
          }
          final readyMap = _map(readyData);
          final user = readyMap['user'];
          if (user is! Map) {
            throw const DiscordSerializationException(
              'READY user must be an object',
            );
          }
          streams.ready.add(User.fromJson(_map(user)));
          break;
        case 'RESUMED':
          streams.resumed.add(const ResumedEvent());
          break;
        case 'MESSAGE_CREATE':
          streams.messageCreate.add(Message.fromJson(payload.data));
          break;
        case 'MESSAGE_UPDATE':
          streams.messageUpdate.add(Message.fromJson(payload.data));
          break;
        case 'MESSAGE_DELETE':
          final data = payload.data;
          if (data is! Map) {
            throw const DiscordSerializationException(
              'MESSAGE_DELETE data must be an object',
            );
          }
          final map = _map(data);
          streams.messageDelete.add(MessageDeleteEvent(
            messageId: SnowflakeId.fromJson(map['id']),
            channelId: SnowflakeId.fromJson(map['channel_id']),
            guildId: map['guild_id'] == null
                ? null
                : SnowflakeId(map['guild_id'] as String),
          ));
          break;
        case 'INTERACTION_CREATE':
          streams.interactionCreate.add(Interaction.fromJson(payload.data));
          break;
        default:
          streams.unknownEvent.add(UnknownGatewayEvent(
            eventName: name,
            sequence: payload.sequence,
            rawData: payload.data,
          ));
          break;
      }
    } catch (error) {
      streams.error.add(error);
    }
  }

  Map<String, Object?> _map(Map<Object?, Object?> value) {
    final result = <String, Object?>{};
    for (final entry in value.entries) {
      if (entry.key is String) {
        result[entry.key as String] = entry.value;
      }
    }
    return result;
  }
}
