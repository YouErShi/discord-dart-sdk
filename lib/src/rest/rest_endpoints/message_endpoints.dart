import '../../exceptions/serialization_exception.dart';
import '../../models/embed.dart';
import '../../models/model_json.dart';
import '../../models/snowflake.dart';

class AllowedMentions {
  const AllowedMentions({
    this.parse = const [],
    this.roles = const [],
    this.users = const [],
    this.repliedUser,
  });
  final List<String> parse;
  final List<SnowflakeId> roles;
  final List<SnowflakeId> users;
  final bool? repliedUser;

  JsonMap toJson() => Map<String, Object?>.unmodifiable({
        if (parse.isNotEmpty) 'parse': parse,
        if (roles.isNotEmpty)
          'roles': roles.map((item) => item.toJson()).toList(),
        if (users.isNotEmpty)
          'users': users.map((item) => item.toJson()).toList(),
        if (repliedUser != null) 'replied_user': repliedUser,
      });
}

class MessageCreatePayload {
  const MessageCreatePayload({
    this.content,
    this.embeds = const [],
    this.allowedMentions,
  });
  final String? content;
  final List<Embed> embeds;
  final AllowedMentions? allowedMentions;

  JsonMap toJson() {
    if ((content == null || content!.isEmpty) && embeds.isEmpty) {
      throw const DiscordSerializationException(
        'MessageCreatePayload requires content or embeds',
      );
    }
    final json = <String, Object?>{};
    if (content != null) json['content'] = content;
    if (embeds.isNotEmpty) {
      json['embeds'] = embeds.map((embed) => embed.toJson()).toList();
    }
    if (allowedMentions != null) {
      json['allowed_mentions'] = allowedMentions!.toJson();
    }
    return Map<String, Object?>.unmodifiable(json);
  }
}
