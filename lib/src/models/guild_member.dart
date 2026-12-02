import '../exceptions/serialization_exception.dart';
import 'model_json.dart';
import 'snowflake.dart';
import 'user.dart';

class GuildMember {
  GuildMember({
    this.user,
    this.nick,
    List<SnowflakeId> roles = const [],
    this.joinedAt,
    this.premiumSince,
    this.pending,
    this.permissions,
    Map<String, Object?> extraFields = const {},
  })  : roles = List<SnowflakeId>.unmodifiable(List.of(roles)),
        extraFields = Map<String, Object?>.unmodifiable(Map.of(extraFields));

  final User? user;
  final String? nick;
  final List<SnowflakeId> roles;
  final DateTime? joinedAt;
  final DateTime? premiumSince;
  final bool? pending;
  final String? permissions;
  final Map<String, Object?> extraFields;

  factory GuildMember.fromJson(Object? value) {
    final json = jsonMap(value, 'GuildMember');
    const known = {
      'user',
      'nick',
      'roles',
      'joined_at',
      'premium_since',
      'pending',
      'permissions',
    };
    final rawRoles = json['roles'];
    final roles = rawRoles == null
        ? <SnowflakeId>[]
        : (rawRoles is List
            ? rawRoles.map((item) => SnowflakeId.fromJson(item)).toList()
            : throw const DiscordSerializationException(
                'GuildMember.roles has an invalid type'));
    return GuildMember(
      user: json['user'] == null ? null : User.fromJson(json['user']),
      nick: nullableString(json, 'nick', 'GuildMember'),
      roles: roles,
      joinedAt: nullableUtcDateTime(json, 'joined_at', 'GuildMember'),
      premiumSince: nullableUtcDateTime(json, 'premium_since', 'GuildMember'),
      pending: nullableBool(json, 'pending', 'GuildMember'),
      permissions: nullableString(json, 'permissions', 'GuildMember'),
      extraFields: unknownJsonFields(json, known),
    );
  }

  JsonMap toJson() {
    final json = <String, Object?>{
      'roles': roles.map((role) => role.toJson()).toList(),
    };
    if (user != null) json['user'] = user!.toJson();
    if (nick != null) json['nick'] = nick;
    if (joinedAt != null) {
      json['joined_at'] = joinedAt!.toUtc().toIso8601String();
    }
    if (premiumSince != null) {
      json['premium_since'] = premiumSince!.toUtc().toIso8601String();
    }
    if (pending != null) json['pending'] = pending;
    if (permissions != null) json['permissions'] = permissions;
    for (final entry in extraFields.entries) {
      json.putIfAbsent(entry.key, () => entry.value);
    }
    return Map<String, Object?>.unmodifiable(json);
  }

  @override
  String toString() => 'GuildMember(nick: $nick)';
}
