import 'dart:convert';
import 'dart:io';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:test/test.dart';

Map<String, dynamic> loadFixtures() {
  final file = File('test/fixtures/models.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  test('fixture JSON round trips for core models', () {
    final fixtures = loadFixtures();

    final user = User.fromJson(fixtures['user']);
    expect(User.fromJson(user.toJson()).toJson(), user.toJson());
    expect(user.extraFields['future_user_field'], 'preserved');

    final guild = Guild.fromJson(fixtures['guild']);
    expect(Guild.fromJson(guild.toJson()).toJson(), guild.toJson());

    final channel = Channel.fromJson(fixtures['channel']);
    expect(Channel.fromJson(channel.toJson()).toJson(), channel.toJson());

    final message = Message.fromJson(fixtures['message']);
    expect(Message.fromJson(message.toJson()).toJson(), message.toJson());
    expect(message.editedTimestamp, isNull);
    expect(message.extraFields['future_message_field'], 'preserved');

    final attachment = Attachment.fromJson(fixtures['attachment']);
    expect(
        Attachment.fromJson(attachment.toJson()).toJson(), attachment.toJson());

    final embed = Embed.fromJson(fixtures['embed']);
    expect(Embed.fromJson(embed.toJson()).toJson(), embed.toJson());

    final member = GuildMember.fromJson(fixtures['guildMember']);
    expect(GuildMember.fromJson(member.toJson()).toJson(), member.toJson());
    expect(member.permissions, '18446744073709551615');

    final interaction = Interaction.fromJson(fixtures['interaction']);
    expect(
      Interaction.fromJson(interaction.toJson()).toJson(),
      interaction.toJson(),
    );
    expect(interaction.appPermissions, '18446744073709551615');
    expect(interaction.toString(), isNot(contains('SYNTHETIC')));

    final command = ApplicationCommand.fromJson(fixtures['applicationCommand']);
    expect(
      ApplicationCommand.fromJson(command.toJson()).toJson(),
      command.toJson(),
    );
    expect(command.options.last.type, 99);
    expect(command.options.first.choices.single.value, 'string-value');

    final payload = GatewayPayload.fromJson(fixtures['gatewayPayload']);
    expect(
      GatewayPayload.fromJson(payload.toJson()).toJson(),
      payload.toJson(),
    );
  });

  test('Snowflake preserves wide IDs and rejects invalid strings', () {
    const wide = '18446744073709551615';
    expect(SnowflakeId(wide).toJson(), wide);
    expect(SnowflakeId(wide).compareTo(SnowflakeId(wide)), 0);
    expect(() => SnowflakeId('0123'), throwsArgumentError);
    expect(() => SnowflakeId('-1'), throwsArgumentError);
    expect(() => SnowflakeId(' 123'), throwsArgumentError);
    expect(
        () => SnowflakeId.fromJson(123),
        throwsA(
          isA<DiscordSerializationException>(),
        ));
  });

  test('compatibility parser accepts only exact safe integers', () {
    expect(
      SnowflakeId.fromJson(9007199254740991, compatibility: true).value,
      '9007199254740991',
    );
    expect(
      () => SnowflakeId.fromJson(-1, compatibility: true),
      throwsA(isA<DiscordSerializationException>()),
    );
  });

  test('required and wrong JSON fields fail structurally', () {
    expect(
      () => User.fromJson(<String, Object?>{}),
      throwsA(isA<DiscordSerializationException>()),
    );
    expect(
      () => Channel.fromJson(<String, Object?>{'id': '1', 'type': 'text'}),
      throwsA(isA<DiscordSerializationException>()),
    );
    expect(
      () => GatewayPayload.fromJson(<String, Object?>{'op': 'zero'}),
      throwsA(isA<DiscordSerializationException>()),
    );
  });

  test('partial Message preserves missing versus explicit null', () {
    final partial = Message.fromJson(<String, Object?>{
      'id': '1',
      'channel_id': '2',
      'content': null,
      'edited_timestamp': null,
    });
    expect(partial.content, isNull);
    expect(partial.presentKeys, contains('content'));
    expect(partial.presentKeys, contains('edited_timestamp'));
    expect(partial.presentKeys, isNot(contains('timestamp')));
    expect(partial.toJson()['content'], isNull);
    expect(partial.toJson().containsKey('timestamp'), isFalse);
  });

  test('message edit payload preserves all three patch states', () {
    expect(const MessageEditPayload().toJson(), isEmpty);
    expect(
      const MessageEditPayload(
        content: MessageEditSet<String>('updated'),
      ).toJson(),
      {'content': 'updated'},
    );
    expect(
      const MessageEditPayload(content: MessageEditSetNull()).toJson(),
      {'content': null},
    );
  });

  test('unknown fields and unknown option types remain representable', () {
    final guild = Guild.fromJson(<String, Object?>{
      'id': '1',
      'unknown': <String, Object?>{'nested': true},
    });
    expect(guild.extraFields['unknown'], isA<Map<String, Object?>>());
    expect(guild.toJson()['unknown'], isA<Map<String, Object?>>());

    final command = ApplicationCommand.fromJson(<String, Object?>{
      'name': 'future',
      'options': [
        <String, Object?>{
          'type': 123,
          'name': 'unknown',
        },
      ],
    });
    expect(command.options.single.type, 123);
  });

  test('Gateway payload preserves explicit null data', () {
    final payload = GatewayPayload.fromJson(<String, Object?>{
      'op': 9,
      'd': null,
    });
    expect(payload.data, isNull);
    expect(payload.toJson().containsKey('d'), isTrue);
    expect(payload.toJson()['d'], isNull);
  });
}
