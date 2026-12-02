import 'dart:async';
import 'dart:convert';

import '../exceptions/gateway_exceptions.dart';
import '../internal/clock.dart';
import '../internal/random_source.dart';
import '../internal/timer_factory.dart';
import 'gateway_heartbeat.dart';
import 'gateway_intents.dart';
import 'gateway_opcode.dart';
import 'gateway_session.dart';

abstract interface class GatewaySocket {
  Stream<Object?> get stream;
  Future<void> send(Object? frame);
  Future<void> close([int? closeCode, String? reason]);
}

abstract interface class GatewaySocketFactory {
  Future<GatewaySocket> connect(Uri uri);
}

class GatewayConnection {
  GatewayConnection({
    required this.generation,
    required this.token,
    required this.intents,
    required this.socket,
    required Clock clock,
    required TimerFactory timers,
    required RandomSource random,
  });

  final int generation;
  final String token;
  final GatewayIntents intents;
  final GatewaySocket socket;
  StreamSubscription<Object?>? _subscription;
  GatewayHeartbeat? heartbeat;
  int? sequence;
  bool helloReceived = false;
  bool identifySent = false;
  bool resumeSent = false;
  bool closed = false;
  void Function(Map<String, Object?> payload)? onFrame;
  void Function(Object error)? onError;
  void Function()? onDone;

  Future<void> start() async {
    _subscription = socket.stream.listen(
      (event) {
        if (closed) return;
        try {
          final text = event is String
              ? event
              : event is List<int>
                  ? utf8.decode(event)
                  : throw const GatewayProtocolException(
                      'Gateway frame must be text',
                    );
          final decoded = jsonDecode(text);
          if (decoded is! Map) {
            throw const GatewayProtocolException(
              'Gateway frame must be a JSON object',
            );
          }
          final payload = <String, Object?>{};
          for (final entry in decoded.entries) {
            if (entry.key is String) {
              payload[entry.key as String] = entry.value;
            }
          }
          onFrame?.call(payload);
        } catch (error) {
          onError?.call(error);
        }
      },
      onError: (Object error) => onError?.call(error),
      onDone: () => onDone?.call(),
    );
  }

  Future<void> send(Map<String, Object?> payload) async {
    if (closed) return;
    final encoded = utf8.encode(jsonEncode(payload));
    if (encoded.length > 4096) {
      throw const GatewayProtocolException(
        'Gateway frame exceeds 4096 UTF-8 bytes',
      );
    }
    await socket.send(utf8.decode(encoded));
  }

  Future<void> sendHeartbeat(GatewaySessionSnapshot? session) async {
    if (heartbeat?.ackPending == true) {
      await close(4000, 'Heartbeat acknowledged timeout');
      return;
    }
    heartbeat?.markSent();
    await send(<String, Object?>{
      'op': GatewayOpcode.heartbeat.value,
      'd': sequence,
    });
  }

  Future<void> close([int? closeCode, String? reason]) async {
    if (closed) return;
    closed = true;
    heartbeat?.cancel();
    await _subscription?.cancel();
    await socket.close(closeCode, reason);
  }
}
