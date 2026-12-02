import 'attachment.dart';
import 'embed.dart';
import 'model_json.dart';
import 'snowflake.dart';
import 'user.dart';

class Message {
  Message({
    required this.id,
    required this.channelId,
    this.guildId,
    this.author,
    this.content,
    this.timestamp,
    this.editedTimestamp,
    this.type,
    this.tts,
    this.mentionEveryone,
    List<User> mentions = const [],
    List<SnowflakeId> mentionRoles = const [],
    List<Attachment> attachments = const [],
    List<Embed> embeds = const [],
    this.pinned,
    this.flags,
    Map<String, Object?> extraFields = const {},
    Set<String> presentKeys = const {},
  })  : mentions = List<User>.unmodifiable(List.of(mentions)),
        mentionRoles = List<SnowflakeId>.unmodifiable(List.of(mentionRoles)),
        attachments = List<Attachment>.unmodifiable(List.of(attachments)),
        embeds = List<Embed>.unmodifiable(List.of(embeds)),
        extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields)),
        presentKeys = Set<String>.unmodifiable(Set.of(presentKeys));

  final SnowflakeId id;
  final SnowflakeId channelId;
  final SnowflakeId? guildId;
  final User? author;
  final String? content;
  final DateTime? timestamp;
  final DateTime? editedTimestamp;
  final int? type;
  final bool? tts;
  final bool? mentionEveryone;
  final List<User> mentions;
  final List<SnowflakeId> mentionRoles;
  final List<Attachment> attachments;
  final List<Embed> embeds;
  final bool? pinned;
  final int? flags;
  final Map<String, Object?> extraFields;
  final Set<String> presentKeys;

  factory Message.fromJson(Object? value) {
    final json = jsonMap(value, 'Message');
    const known = {
      'id',
      'channel_id',
      'guild_id',
      'author',
      'content',
      'timestamp',
      'edited_timestamp',
      'type',
      'tts',
      'mention_everyone',
      'mentions',
      'mention_roles',
      'attachments',
      'embeds',
      'pinned',
      'flags',
    };
    final guildId = nullableString(json, 'guild_id', 'Message');
    final rawMentions = json['mentions'];
    final mentions = rawMentions is List
        ? rawMentions.map((item) => User.fromJson(item)).toList()
        : <User>[];
    final rawMentionRoles = json['mention_roles'];
    final mentionRoles = rawMentionRoles is List
        ? rawMentionRoles.map((item) => SnowflakeId.fromJson(item)).toList()
        : <SnowflakeId>[];
    final rawAttachments = json['attachments'];
    final attachments = rawAttachments is List
        ? rawAttachments.map((item) => Attachment.fromJson(item)).toList()
        : <Attachment>[];
    final rawEmbeds = json['embeds'];
    final embeds = rawEmbeds is List
        ? rawEmbeds.map((item) => Embed.fromJson(item)).toList()
        : <Embed>[];
    return Message(
      id: SnowflakeId.fromJson(json['id']),
      channelId: SnowflakeId.fromJson(json['channel_id']),
      guildId: guildId == null ? null : SnowflakeId(guildId),
      author: json['author'] == null ? null : User.fromJson(json['author']),
      content: nullableString(json, 'content', 'Message'),
      timestamp: nullableUtcDateTime(json, 'timestamp', 'Message'),
      editedTimestamp: nullableUtcDateTime(json, 'edited_timestamp', 'Message'),
      type: nullableInt(json, 'type', 'Message'),
      tts: nullableBool(json, 'tts', 'Message'),
      mentionEveryone: nullableBool(json, 'mention_everyone', 'Message'),
      mentions: mentions,
      mentionRoles: mentionRoles,
      attachments: attachments,
      embeds: embeds,
      pinned: nullableBool(json, 'pinned', 'Message'),
      flags: nullableInt(json, 'flags', 'Message'),
      extraFields: unknownJsonFields(json, known),
      presentKeys: json.keys.toSet(),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{};
    json['id'] = id.toJson();
    json['channel_id'] = channelId.toJson();
    if (presentKeys.contains('guild_id') || guildId != null) {
      json['guild_id'] = guildId?.toJson();
    }
    if (presentKeys.contains('author') || author != null) {
      json['author'] = author?.toJson();
    }
    if (presentKeys.contains('content') || content != null) {
      json['content'] = content;
    }
    if (presentKeys.contains('timestamp') || timestamp != null) {
      json['timestamp'] = timestamp?.toUtc().toIso8601String();
    }
    if (presentKeys.contains('edited_timestamp') || editedTimestamp != null) {
      json['edited_timestamp'] = editedTimestamp?.toUtc().toIso8601String();
    }
    if (presentKeys.contains('type') || type != null) json['type'] = type;
    if (presentKeys.contains('tts') || tts != null) json['tts'] = tts;
    if (presentKeys.contains('mention_everyone') || mentionEveryone != null) {
      json['mention_everyone'] = mentionEveryone;
    }
    if (presentKeys.contains('mentions') || mentions.isNotEmpty) {
      json['mentions'] = mentions.map((item) => item.toJson()).toList();
    }
    if (presentKeys.contains('mention_roles') || mentionRoles.isNotEmpty) {
      json['mention_roles'] =
          mentionRoles.map((item) => item.toJson()).toList();
    }
    if (presentKeys.contains('attachments') || attachments.isNotEmpty) {
      json['attachments'] = attachments.map((item) => item.toJson()).toList();
    }
    if (presentKeys.contains('embeds') || embeds.isNotEmpty) {
      json['embeds'] = embeds.map((item) => item.toJson()).toList();
    }
    if (presentKeys.contains('pinned') || pinned != null) {
      json['pinned'] = pinned;
    }
    if (presentKeys.contains('flags') || flags != null) json['flags'] = flags;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'Message(id: $id, channelId: $channelId)';
}

sealed class MessageEditValue {
  const MessageEditValue();
}

class MessageEditUnset extends MessageEditValue {
  const MessageEditUnset();
}

class MessageEditSet<T> extends MessageEditValue {
  const MessageEditSet(this.value);
  final T value;
}

class MessageEditSetNull extends MessageEditValue {
  const MessageEditSetNull();
}

class MessageEditPayload {
  const MessageEditPayload({
    this.content = const MessageEditUnset(),
  });
  final MessageEditValue content;

  JsonMap toJson() {
    final json = <String, Object?>{};
    switch (content) {
      case final MessageEditSet<String> setValue:
        json['content'] = setValue.value;
      case MessageEditSetNull():
        json['content'] = null;
      case MessageEditUnset():
        break;
      case final MessageEditSet<Object?> setValue:
        throw ArgumentError.value(
          setValue.value,
          'content',
          'Message content must be a String',
        );
    }
    return Map<String, Object?>.unmodifiable(json);
  }
}
