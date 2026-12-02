import 'dart:async';
import 'dart:convert';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:discord_bot_sdk/src/internal/timer_factory.dart';
import 'package:test/test.dart';

class ResponseFakeClock implements Clock {
  @override
  Duration get monotonicNow => Duration.zero;

  @override
  DateTime get wallNow => DateTime.utc(2024);
}

class ResponseFakeTimer implements Timer {
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;

  @override
  bool get isActive => !cancelled;

  @override
  int get tick => 1;
}

class ResponseFakeTimerFactory implements TimerFactory {
  @override
  Timer periodic(Duration interval, void Function(Timer timer) callback) =>
      ResponseFakeTimer();

  @override
  Timer schedule(Duration delay, void Function() callback) =>
      ResponseFakeTimer();

  @override
  void cancel(Timer timer) => timer.cancel();
}

class ResponseFakeTransport implements HttpTransport {
  final requests = <HttpRequest>[];
  final responses = <HttpResponse>[];

  @override
  Future<HttpResponse> send(HttpRequest request) async {
    requests.add(request);
    if (responses.isEmpty) {
      throw StateError('No fake response configured');
    }
    return responses.removeAt(0);
  }

  @override
  void close() {}
}

Object? decodeRequestBody(HttpRequest request) {
  expect(request.body, isA<String>());
  return jsonDecode(request.body as String);
}

void main() {
  test('deferReply, editReply, and followUp send their correct wire bodies',
      () async {
    final transport = ResponseFakeTransport()
      ..responses.add(HttpResponse(statusCode: 204))
      ..responses.add(HttpResponse(
        statusCode: 200,
        body: '{"id":"901","channel_id":"55","content":"Finished"}',
      ))
      ..responses.add(HttpResponse(
        statusCode: 200,
        body: '{"id":"902","channel_id":"55","content":"More"}',
      ));
    final clock = ResponseFakeClock();
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: clock,
      timers: ResponseFakeTimerFactory(),
    );
    final responder = InteractionClient(
      rest: rest,
      interaction: Interaction(
        id: SnowflakeId('10'),
        applicationId: SnowflakeId('20'),
        type: 2,
        token: 'SYNTHETIC_INTERACTION_TOKEN',
        version: 1,
      ),
      clock: clock,
    );

    await responder.deferReply(ephemeral: true);
    await expectLater(
      responder.deferReply(),
      throwsA(isA<InteractionAlreadyAcknowledgedException>()),
    );
    final edited = await responder.editReply(
      const InteractionResponse(type: 4, content: 'Finished'),
    );
    final followUp = await responder.followUp(
      const InteractionResponse(
        type: 4,
        content: 'More',
        ephemeral: true,
      ),
    );

    expect(edited.content, 'Finished');
    expect(followUp.content, 'More');
    expect(transport.requests, hasLength(3));
    final callback = transport.requests[0];
    expect(callback.method, 'POST');
    expect(
      callback.uri.path,
      '/api/v10/interactions/10/SYNTHETIC_INTERACTION_TOKEN/callback',
    );
    expect(
      decodeRequestBody(callback),
      {
        'type': 5,
        'data': {'flags': 64}
      },
    );

    final editRequest = transport.requests[1];
    expect(editRequest.method, 'PATCH');
    expect(
      editRequest.uri.path,
      '/api/v10/webhooks/20/SYNTHETIC_INTERACTION_TOKEN/messages/@original',
    );
    expect(decodeRequestBody(editRequest), {'content': 'Finished'});

    final followUpRequest = transport.requests[2];
    expect(followUpRequest.method, 'POST');
    expect(
      followUpRequest.uri.path,
      '/api/v10/webhooks/20/SYNTHETIC_INTERACTION_TOKEN',
    );
    expect(
      decodeRequestBody(followUpRequest),
      {'content': 'More', 'flags': 64},
    );
    await rest.close();
  });

  test('failed initial callback transitions the responder to failed', () async {
    final transport = ResponseFakeTransport()
      ..responses.add(HttpResponse(
        statusCode: 500,
        body: '{"message":"temporary failure"}',
      ));
    final clock = ResponseFakeClock();
    final rest = DiscordRestClient(
      token: 'SYNTHETIC_TOKEN',
      transport: transport,
      clock: clock,
      timers: ResponseFakeTimerFactory(),
    );
    final responder = InteractionClient(
      rest: rest,
      interaction: Interaction(
        id: SnowflakeId('10'),
        applicationId: SnowflakeId('20'),
        type: 2,
        token: 'SYNTHETIC_INTERACTION_TOKEN',
        version: 1,
      ),
      clock: clock,
    );

    await expectLater(
      responder.deferReply(),
      throwsA(isA<DiscordServerException>()),
    );
    expect(responder.state.state, InteractionResponseState.failed);
    expect(
      () => responder.followUp(
        const InteractionResponse(type: 4, content: 'Not allowed'),
      ),
      throwsA(isA<InteractionAlreadyAcknowledgedException>()),
    );
    await rest.close();
  });
}
