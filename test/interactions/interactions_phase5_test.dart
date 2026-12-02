import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:test/test.dart';

class InteractionFakeClock implements Clock {
  Duration elapsed = Duration.zero;
  @override
  Duration get monotonicNow => elapsed;
  @override
  DateTime get wallNow => DateTime.utc(2024);
}

void main() {
  test('command builder validates and preserves unknown option types', () {
    final command = CommandBuilder('ping', description: 'Ping the bot')
      ..addOption(const CommandOption(
        type: 99,
        name: 'future_option',
        description: 'Unknown future option',
      ));
    final payload = command.build();
    expect(payload['name'], 'ping');
    expect(
      ((payload['options'] as List<Object?>).single as Map)['type'],
      99,
    );

    expect(
      () => CommandBuilder('', description: 'Invalid').build(),
      throwsArgumentError,
    );
  });

  test('command interaction data preserves string and numeric values', () {
    final data = CommandInteractionData.fromJson(<String, Object?>{
      'name': 'ping',
      'options': <Object?>[
        <String, Object?>{'name': 'text', 'type': 3, 'value': 'hello'},
        <String, Object?>{'name': 'count', 'type': 4, 'value': 7},
      ],
    });
    expect(data.name, 'ping');
    expect(data.options.first.value, 'hello');
    expect(data.options.last.value, 7);
  });

  test('only one initial acknowledgement can claim', () {
    final clock = InteractionFakeClock();
    final state = InteractionTokenState(
      interactionId: '1',
      receivedAt: clock.monotonicNow,
      clock: clock,
    );
    state.claimInitial();
    state.markReplied();
    expect(
      state.claimInitial,
      throwsA(isA<InteractionAlreadyAcknowledgedException>()),
    );
  });

  test('initial three-second and token fifteen-minute guards', () {
    final clock = InteractionFakeClock();
    final initial = InteractionTokenState(
      interactionId: '2',
      receivedAt: clock.monotonicNow,
      clock: clock,
    );
    clock.elapsed += const Duration(seconds: 3);
    expect(initial.claimInitial, throwsA(isA<InteractionExpiredException>()));

    final followUp = InteractionTokenState(
      interactionId: '3',
      receivedAt: Duration.zero,
      clock: clock,
    );
    clock.elapsed = const Duration(minutes: 15);
    expect(followUp.isExpired, isTrue);
  });

  test('interaction tokens are absent from string output', () {
    final interaction = Interaction(
      id: SnowflakeId('1'),
      applicationId: SnowflakeId('2'),
      type: 2,
      token: 'SYNTHETIC_INTERACTION_TOKEN',
      version: 1,
    );
    expect(interaction.toString(), isNot(contains('SYNTHETIC')));
  });
}
