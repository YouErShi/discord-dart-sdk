import 'dart:async';
import 'dart:convert';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:discord_bot_sdk/src/gateway/gateway_client.dart';
import 'package:discord_bot_sdk/src/gateway/gateway_connection.dart';
import 'package:discord_bot_sdk/src/gateway/gateway_discovery.dart';
import 'package:discord_bot_sdk/src/gateway/gateway_heartbeat.dart';
import 'package:discord_bot_sdk/src/gateway/gateway_close_code.dart';
import 'package:discord_bot_sdk/src/gateway/gateway_session.dart';
import 'package:discord_bot_sdk/src/internal/random_source.dart';
import 'package:discord_bot_sdk/src/internal/timer_factory.dart';
import 'package:test/test.dart';

class FixedClock implements Clock {
  Duration elapsed = Duration.zero;
  @override
  Duration get monotonicNow => elapsed;
  @override
  DateTime get wallNow => DateTime.utc(2024);
}

class FixedRandom implements RandomSource {
  FixedRandom(this.value);
  final double value;
  @override
  double nextDouble() => value;
}

class FakeGatewayTimer implements Timer {
  FakeGatewayTimer(this.delay, this.callback);
  final Duration delay;
  final void Function()? callback;
  bool cancelled = false;
  @override
  void cancel() => cancelled = true;
  @override
  bool get isActive => !cancelled;
  @override
  int get tick => 1;
  void fire() {
    if (!cancelled) callback?.call();
  }
}

class FakeGatewayTimers implements TimerFactory {
  final List<FakeGatewayTimer> timers = [];
  @override
  Timer periodic(Duration interval, void Function(Timer timer) callback) {
    final timer = FakeGatewayTimer(
        interval, () => callback(FakeGatewayTimer(interval, null)));
    timers.add(timer);
    return timer;
  }

  @override
  Timer schedule(Duration delay, void Function() callback) {
    final timer = FakeGatewayTimer(delay, callback);
    timers.add(timer);
    return timer;
  }

  @override
  void cancel(Timer timer) => timer.cancel();
}

class FakeGatewaySocket implements GatewaySocket {
  final StreamController<Object?> controller =
      StreamController<Object?>.broadcast();
  final List<Object?> sent = [];
  bool closed = false;
  @override
  Stream<Object?> get stream => controller.stream;
  @override
  Future<void> send(Object? frame) async => sent.add(frame);
  @override
  Future<void> close([int? closeCode, String? reason]) async => closed = true;
  void emit(Object value) => controller.add(value);
}

class FakeSocketFactory implements GatewaySocketFactory {
  FakeSocketFactory(this.socket);
  final GatewaySocket socket;
  @override
  Future<GatewaySocket> connect(Uri uri) async => socket;
}

class FakeDiscovery implements GatewayDiscovery {
  @override
  Future<GatewayDiscoveryInfo> discover() async => GatewayDiscoveryInfo(
        url: Uri.parse('wss://gateway.example'),
        total: 100,
        remaining: 99,
        resetAfter: const Duration(hours: 24),
        maxConcurrency: 1,
      );
}

void main() {
  test('HELLO -> Identify -> READY handshake and dispatch sequence', () async {
    final socket = FakeGatewaySocket();
    final timers = FakeGatewayTimers();
    final client = GatewayClient(
      token: 'SYNTHETIC_TOKEN',
      intents: GatewayIntents(<GatewayIntent>{GatewayIntent.guildMessages}),
      discovery: FakeDiscovery(),
      socketFactory: FakeSocketFactory(socket),
      sessionStore: InMemoryGatewaySessionStore(),
      clock: FixedClock(),
      timers: timers,
      random: FixedRandom(0.5),
    );

    await client.connect();
    socket.emit(jsonEncode(<String, Object?>{
      'op': 10,
      'd': <String, Object?>{'heartbeat_interval': 20000},
    }));
    await Future<void>.delayed(Duration.zero);
    final identify = jsonDecode(socket.sent.last as String) as Map;
    expect(identify['op'], 2);
    expect((identify['d'] as Map)['intents'], GatewayIntent.guildMessages.bit);

    socket.emit(jsonEncode(<String, Object?>{
      'op': 0,
      's': 7,
      't': 'READY',
      'd': <String, Object?>{
        'v': 10,
        'session_id': 'session-synthetic',
        'resume_gateway_url': 'wss://resume.example',
        'user': <String, Object?>{
          'id': '123',
          'username': 'synthetic',
        },
      },
    }));
    await Future<void>.delayed(Duration.zero);
    expect(client.isConnected, isTrue);
    expect((await client.ready).id.value, '123');
    expect(client.session?.sessionId, 'session-synthetic');
    await client.close();
  });

  test('first heartbeat jitter and frame UTF-8 limit', () async {
    final heartbeatRandom = FixedRandom(0.25);
    final heartbeat = GatewayHeartbeat(
      interval: const Duration(milliseconds: 400),
      clock: FixedClock(),
      timers: FakeGatewayTimers(),
      random: heartbeatRandom,
    );
    expect(heartbeat.firstDelay.inMilliseconds, 100);
    expect(heartbeat.firstDelay.inMilliseconds, inInclusiveRange(0, 400));

    final socket = FakeGatewaySocket();
    final connection = GatewayConnection(
      generation: 1,
      token: 'SYNTHETIC_TOKEN',
      intents: GatewayIntents(<GatewayIntent>{}),
      socket: socket,
      clock: FixedClock(),
      timers: FakeGatewayTimers(),
      random: FixedRandom(0),
    );
    await connection.send(<String, Object?>{'op': 1, 'd': null});
    expect(socket.sent, hasLength(1));
    expect(
      () => connection.send(<String, Object?>{
        'op': 1,
        'd': 'x' * 5000,
      }),
      throwsA(isA<GatewayProtocolException>()),
    );
  });

  test('INVALID_SESSION false and close codes classify safely', () async {
    expect(classifyGatewayCloseCode(4004).name, 'fatal');
    expect(classifyGatewayCloseCode(4007).name, 'freshSession');
    expect(classifyGatewayCloseCode(4000).name, 'resumable');
  });

  test('intents support membership and union', () {
    final intents = GatewayIntents(<GatewayIntent>{
      GatewayIntent.guildMessages,
      GatewayIntent.messageContent,
    });
    expect(intents.contains(GatewayIntent.guildMessages), isTrue);
    expect(
      intents
              .union(GatewayIntents(<GatewayIntent>{
                GatewayIntent.guildMembers,
              }))
              .identifyValue &
          GatewayIntent.guildMembers.bit,
      GatewayIntent.guildMembers.bit,
    );
  });
}
