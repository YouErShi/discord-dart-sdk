import 'dart:async';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../exceptions/gateway_exceptions.dart';
import '../internal/clock.dart';
import '../internal/random_source.dart';
import '../internal/timer_factory.dart';
import '../models/gateway_payload.dart';
import '../models/user.dart';
import 'gateway_connection.dart';
import 'gateway_discovery.dart';
import 'gateway_heartbeat.dart';
import 'gateway_intents.dart';
import 'gateway_opcode.dart';
import 'gateway_session.dart';
import 'gateway_state.dart';

class WebSocketChannelGatewaySocket implements GatewaySocket {
  WebSocketChannelGatewaySocket(this.channel);
  final WebSocketChannel channel;

  @override
  Stream<Object?> get stream => channel.stream;

  @override
  Future<void> send(Object? frame) async => channel.sink.add(frame);

  @override
  Future<void> close([int? closeCode, String? reason]) async =>
      channel.sink.close(closeCode, reason);
}

class PackageGatewaySocketFactory implements GatewaySocketFactory {
  @override
  Future<GatewaySocket> connect(Uri uri) async {
    final channel = WebSocketChannel.connect(uri);
    await channel.ready;
    return WebSocketChannelGatewaySocket(channel);
  }
}

class GatewayClient {
  GatewayClient({
    required this.token,
    required this.intents,
    required this.discovery,
    GatewaySocketFactory? socketFactory,
    GatewaySessionStore? sessionStore,
    Clock clock = const SystemClock(),
    TimerFactory timers = const SystemTimerFactory(),
    RandomSource? random,
  })  : socketFactory = socketFactory ?? PackageGatewaySocketFactory(),
        sessionStore = sessionStore ?? InMemoryGatewaySessionStore(),
        _clock = clock,
        _timers = timers,
        _random = random ?? SystemRandomSource();

  final String token;
  final GatewayIntents intents;
  final GatewayDiscovery discovery;
  final GatewaySocketFactory socketFactory;
  final GatewaySessionStore sessionStore;
  final Clock _clock;
  final TimerFactory _timers;
  final RandomSource _random;

  GatewayState state = GatewayState.idle;
  GatewayConnection? _connection;
  GatewaySessionSnapshot? _session;
  Uri? _initialGatewayUrl;
  int _generation = 0;
  int _sequence = 0;
  bool _closed = false;

  final StreamController<GatewayPayload> _payloads =
      StreamController<GatewayPayload>.broadcast();
  final Completer<User> _ready = Completer<User>();

  Stream<GatewayPayload> get payloads => _payloads.stream;
  Future<User> get ready => _ready.future;
  bool get isConnected => state == GatewayState.connected;
  GatewaySessionSnapshot? get session => _session;

  Future<void> connect() async {
    if (_closed) throw StateError('Gateway client is closed');
    if (state == GatewayState.connected ||
        state == GatewayState.connecting ||
        state == GatewayState.identifying ||
        state == GatewayState.resuming) {
      return;
    }
    state = GatewayState.discovering;
    final info = await discovery.discover();
    _initialGatewayUrl ??= info.url;
    _session ??= await sessionStore.load();
    await _open(info.url);
  }

  Future<void> _open(Uri baseUrl) async {
    if (_closed) return;
    state = GatewayState.connecting;
    final generation = ++_generation;
    final uri = baseUrl.replace(
      queryParameters: <String, String>{
        'v': '10',
        'encoding': 'json',
      },
    );
    GatewaySocket socket;
    try {
      socket = await socketFactory.connect(uri);
    } catch (error) {
      state = GatewayState.backoff;
      throw GatewayConnectionException(error.toString());
    }
    final connection = GatewayConnection(
      generation: generation,
      token: token,
      intents: intents,
      socket: socket,
      clock: _clock,
      timers: _timers,
      random: _random,
    );
    _connection = connection;
    state = GatewayState.awaitingHello;
    connection.onError = (error) {
      if (_connection?.generation != generation || _closed) return;
      _payloads.addError(error);
      _teardown(generation, resumable: true);
    };
    connection.onDone = () {
      if (_connection?.generation != generation || _closed) return;
      _teardown(generation, resumable: true);
    };
    connection.onFrame = (payload) {
      if (_connection?.generation != generation || _closed) return;
      _handleFrame(generation, connection, payload);
    };
    await connection.start();
  }

  void _handleFrame(
    int generation,
    GatewayConnection connection,
    Map<String, Object?> payload,
  ) {
    final op = payload['op'];
    if (op is! int) {
      connection.close();
      throw const GatewayProtocolException('Gateway opcode is missing');
    }
    final d = payload['d'];
    switch (GatewayOpcode.fromValue(op)) {
      case GatewayOpcode.hello:
        if (d is! Map || d['heartbeat_interval'] is! num) {
          connection.close();
          throw const GatewayProtocolException('Malformed HELLO');
        }
        final interval =
            Duration(milliseconds: (d['heartbeat_interval'] as num).round());
        if (interval <= Duration.zero) {
          connection.close();
          throw const GatewayProtocolException(
            'HELLO heartbeat interval must be positive',
          );
        }
        connection.helloReceived = true;
        connection.heartbeat = GatewayHeartbeat(
          interval: interval,
          clock: _clock,
          timers: _timers,
          random: _random,
        );
        connection.heartbeat!.start(() {
          if (_connection?.generation == generation && !_closed) {
            connection.sendHeartbeat(_session);
          }
        });
        if (_session != null) {
          state = GatewayState.resuming;
          connection.resumeSent = true;
          connection.send(<String, Object?>{
            'op': GatewayOpcode.resume.value,
            'd': <String, Object?>{
              'token': token,
              'session_id': _session!.sessionId,
              'seq': _session!.sequence,
            },
          });
        } else {
          state = GatewayState.identifying;
          connection.identifySent = true;
          connection.send(<String, Object?>{
            'op': GatewayOpcode.identify.value,
            'd': <String, Object?>{
              'token': token,
              'intents': intents.identifyValue,
              'properties': <String, Object?>{
                'os': 'dart',
                'browser': 'discord_bot_sdk',
                'device': 'discord_bot_sdk',
              },
            },
          });
        }
      case GatewayOpcode.heartbeat:
        if (_connection?.generation == generation) {
          connection.sendHeartbeat(_session);
        }
      case GatewayOpcode.heartbeatAck:
        connection.heartbeat?.acknowledged();
      case GatewayOpcode.dispatch:
        final gatewayPayload = GatewayPayload.fromJson(payload);
        if (gatewayPayload.sequence != null) {
          _sequence = gatewayPayload.sequence!;
          connection.sequence = _sequence;
          if (_session != null) {
            _session = _session!.copyWith(sequence: _sequence);
            sessionStore.save(_session!);
          }
        }
        if (gatewayPayload.eventName == 'READY') {
          _handleReady(gatewayPayload.data);
        } else if (gatewayPayload.eventName == 'RESUMED') {
          state = GatewayState.connected;
        }
        if (!_payloads.isClosed) _payloads.add(gatewayPayload);
      case GatewayOpcode.reconnect:
        connection.close();
        _teardown(generation, resumable: true);
      case GatewayOpcode.invalidSession:
        if (d is! bool) {
          throw const GatewayProtocolException(
            'INVALID_SESSION data must be boolean',
          );
        }
        if (d) {
          _teardown(generation, resumable: true);
        } else {
          _session = null;
          sessionStore.clear();
          _teardown(generation, resumable: false);
        }
      default:
        break;
    }
  }

  void _handleReady(Object? data) {
    if (data is! Map) {
      throw const GatewayProtocolException('READY data must be an object');
    }
    final map = <String, Object?>{};
    for (final entry in data.entries) {
      if (entry.key is String) map[entry.key as String] = entry.value;
    }
    final sessionId = map['session_id'];
    final resumeUrl = map['resume_gateway_url'];
    final user = map['user'];
    if (sessionId is! String || resumeUrl is! String || user is! Map) {
      throw const GatewayProtocolException('Malformed READY payload');
    }
    _session = GatewaySessionSnapshot(
      sessionId: sessionId,
      resumeGatewayUrl: resumeUrl,
      sequence: _sequence,
    );
    sessionStore.save(_session!);
    state = GatewayState.connected;
    final botUser = User.fromJson(user);
    if (!_ready.isCompleted) _ready.complete(botUser);
  }

  void _teardown(int generation, {required bool resumable}) {
    if (_connection?.generation != generation || _closed) return;
    final connection = _connection!;
    connection.close();
    _connection = null;
    state = GatewayState.reconnecting;
    if (!resumable) {
      _session = null;
      sessionStore.clear();
    }
  }

  Future<void> disconnect() async {
    if (_closed) return;
    _session = null;
    await sessionStore.clear();
    await _closeSocket(normal: true);
  }

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    state = GatewayState.closing;
    await _closeSocket(normal: true);
    state = GatewayState.closed;
    if (!_payloads.isClosed) await _payloads.close();
  }

  Future<void> _closeSocket({required bool normal}) async {
    final connection = _connection;
    _connection = null;
    if (connection != null) {
      await connection.close(normal ? 1000 : 4000);
    }
  }
}
