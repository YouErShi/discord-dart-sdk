import 'dart:async';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:discord_bot_sdk/src/internal/timer_factory.dart';
import 'package:test/test.dart';

class TypingFakeClock implements Clock {
  @override
  Duration get monotonicNow => Duration.zero;

  @override
  DateTime get wallNow => DateTime.utc(2024);
}

class TypingFakeTimer implements Timer {
  TypingFakeTimer(this.callback);
  final void Function()? callback;
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 1;
}

class TypingFakeTimerFactory implements TimerFactory {
  final timers = <TypingFakeTimer>[];

  @override
  Timer periodic(Duration interval, void Function(Timer timer) callback) {
    final timer = TypingFakeTimer(null);
    timers.add(timer);
    return timer;
  }

  @override
  Timer schedule(Duration delay, void Function() callback) {
    final timer = TypingFakeTimer(callback);
    timers.add(timer);
    return timer;
  }

  @override
  void cancel(Timer timer) => timer.cancel();
}

class TypingFakeTransport implements HttpTransport {
  final requests = <HttpRequest>[];
  final events = <String>[];
  final responses = <HttpResponse>[];
  Completer<HttpResponse>? firstResponse;
  Completer<void>? firstRequestSeen;

  @override
  Future<HttpResponse> send(HttpRequest request) {
    requests.add(request);
    if (request.uri.path.endsWith('/typing')) {
      events.add('typing');
      if (firstRequestSeen != null && !firstRequestSeen!.isCompleted) {
        firstRequestSeen!.complete();
      }
    } else {
      events.add('message');
    }

    if (firstResponse != null && requests.length == 1) {
      return firstResponse!.future;
    }
    if (responses.isEmpty) {
      throw StateError('No fake response configured');
    }
    return Future<HttpResponse>.value(responses.removeAt(0));
  }

  @override
  void close() {}
}

void main() {
  test(
      'typing endpoint uses channel route, auth headers, and accepts empty 204',
      () async {
    final transport = TypingFakeTransport()
      ..responses.add(HttpResponse(statusCode: 204));
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: TypingFakeClock(),
      timers: TypingFakeTimerFactory(),
    );

    await rest.triggerTyping(SnowflakeId('12345'));

    final request = transport.requests.single;
    expect(request.method, 'POST');
    expect(
      request.uri,
      Uri.parse('https://discord.com/api/v10/channels/12345/typing'),
    );
    expect(request.headers['Authorization'], 'Bot SYNTHETIC_TOKEN');
    expect(request.headers['Accept'], 'application/json');
    expect(request.headers['User-Agent'], contains('discord_bot_sdk'));
    expect(request.body, isNull);
    await rest.close();
  });

  test('learned shared rate-limit pauses remain isolated by channel', () async {
    final transport = TypingFakeTransport()
      ..firstResponse = Completer<HttpResponse>()
      ..firstRequestSeen = Completer<void>()
      ..responses.add(HttpResponse(statusCode: 204));
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: TypingFakeClock(),
      timers: TypingFakeTimerFactory(),
    );

    final first = rest.triggerTyping(SnowflakeId('111'));
    final firstFailure = expectLater(
      first,
      throwsA(isA<ClientClosedException>()),
    );
    await transport.firstRequestSeen!.future;
    transport.firstResponse!.complete(HttpResponse(
      statusCode: 429,
      headers: const {
        'Retry-After': '30',
        'X-RateLimit-Scope': 'shared',
        'X-RateLimit-Bucket': 'learned-typing-bucket',
      },
    ));
    await Future<void>.delayed(Duration.zero);

    final second = rest.triggerTyping(SnowflakeId('222'));
    final secondCompletion = expectLater(second, completes);
    try {
      await Future<void>.delayed(Duration.zero);
      expect(transport.requests, hasLength(2));
      expect(transport.requests.last.uri.path, '/api/v10/channels/222/typing');
    } finally {
      await rest.close();
    }
    await firstFailure;
    await secondCompletion;
  });

  test('typingReply waits for typing, then sends the callback payload',
      () async {
    final transport = TypingFakeTransport()
      ..responses.add(HttpResponse(statusCode: 204))
      ..responses.add(HttpResponse(
        statusCode: 200,
        body: '{"id":"900","channel_id":"55","content":"pong"}',
      ));
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: TypingFakeClock(),
      timers: TypingFakeTimerFactory(),
    );

    final message = await rest.typingReply(
      SnowflakeId('55'),
      () {
        transport.events.add('action');
        return const MessageCreatePayload(content: 'pong');
      },
    );

    expect(message.content, 'pong');
    expect(transport.events, ['typing', 'action', 'message']);
    expect(transport.requests[0].uri.path, '/api/v10/channels/55/typing');
    expect(transport.requests[1].uri.path, '/api/v10/channels/55/messages');
    await rest.close();
  });

  test('typingReply propagates action errors without sending a message',
      () async {
    final transport = TypingFakeTransport()
      ..responses.add(HttpResponse(statusCode: 204));
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: TypingFakeClock(),
      timers: TypingFakeTimerFactory(),
    );

    await expectLater(
      rest.typingReply(
        SnowflakeId('55'),
        () => throw StateError('action failed'),
      ),
      throwsA(isA<StateError>()),
    );
    expect(transport.requests, hasLength(1));
    expect(transport.requests.single.uri.path, '/api/v10/channels/55/typing');
    await rest.close();
  });
}
