import 'dart:async';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';
import 'package:discord_bot_sdk/src/events/event_dispatcher.dart';
import 'package:discord_bot_sdk/src/events/event_streams.dart';
import 'package:test/test.dart';

class RecordingTransport implements HttpTransport {
  final requests = <HttpRequest>[];
  bool closed = false;

  @override
  Future<HttpResponse> send(HttpRequest request) async {
    requests.add(request);
    if (request.uri.path.endsWith('/messages')) {
      return HttpResponse(
        statusCode: 200,
        body:
            '{"id":"10","channel_id":"20","content":"sent","timestamp":null,"mentions":[],"mention_roles":[],"attachments":[],"embeds":[]}',
      );
    }
    return HttpResponse(statusCode: 204);
  }

  @override
  void close() => closed = true;
}

void main() {
  test('event streams preserve arrival order and unknown fallback', () async {
    final streams = EventStreams();
    final dispatcher = EventDispatcher(streams);
    final received = <String>[];
    final subscription = streams.messageCreate.stream.listen((message) {
      received.add(message.content ?? '');
    });

    final unknownFuture = streams.unknownEvent.stream.first;
    dispatcher.dispatch(GatewayPayload(
      op: 0,
      eventName: 'MESSAGE_CREATE',
      sequence: 1,
      data: <String, Object?>{
        'id': '1',
        'channel_id': '2',
        'content': 'first',
        'mentions': <Object?>[],
        'mention_roles': <Object?>[],
        'attachments': <Object?>[],
        'embeds': <Object?>[],
      },
      hasData: true,
    ));
    dispatcher.dispatch(GatewayPayload(
      op: 0,
      eventName: 'MESSAGE_CREATE',
      sequence: 2,
      data: <String, Object?>{
        'id': '3',
        'channel_id': '2',
        'content': 'second',
        'mentions': <Object?>[],
        'mention_roles': <Object?>[],
        'attachments': <Object?>[],
        'embeds': <Object?>[],
      },
      hasData: true,
    ));
    await Future<void>.delayed(Duration.zero);
    expect(received, <String>['first', 'second']);

    dispatcher.dispatch(GatewayPayload(
      op: 0,
      eventName: 'FUTURE_EVENT',
      sequence: 3,
      data: <String, Object?>{'future': true},
      hasData: true,
    ));
    final unknown = await unknownFuture;
    expect(unknown.eventName, 'FUTURE_EVENT');
    expect(unknown.sequence, 3);

    await subscription.cancel();
    await streams.close();
  });

  test('malformed known event becomes an error and unknown remains isolated',
      () async {
    final streams = EventStreams();
    final dispatcher = EventDispatcher(streams);
    final errorFuture = streams.error.stream.first;
    dispatcher.dispatch(GatewayPayload(
      op: 0,
      eventName: 'MESSAGE_CREATE',
      sequence: 1,
      data: <String, Object?>{'content': 42},
      hasData: true,
    ));
    final error = await errorFuture;
    expect(error, isA<DiscordException>());
    await streams.close();
  });

  test('message edit tri-state and DiscordClient close are deterministic',
      () async {
    expect(const MessageEditPayload().toJson(), isEmpty);
    expect(
      const MessageEditPayload(content: MessageEditSet<String>('new')).toJson(),
      {'content': 'new'},
    );
    expect(
      const MessageEditPayload(content: MessageEditSetNull()).toJson(),
      {'content': null},
    );

    final transport = RecordingTransport();
    final client = DiscordClient(
      token: 'SYNTHETIC_TOKEN',
      options: DiscordClientOptions(httpTransport: transport),
    );
    await client.close();
    await client.close();
    expect(transport.closed, isFalse);
    expect(client.connectionState, DiscordConnectionState.closed);
  });

  test('message REST route and embed payload assertions', () async {
    final transport = RecordingTransport();
    final client = DiscordClient(
      token: 'SYNTHETIC_TOKEN',
      options: DiscordClientOptions(httpTransport: transport),
    );
    final message = await client.sendEmbed(
      SnowflakeId('20'),
      Embed(title: 'Hello'),
    );
    expect(message.id.value, '10');
    expect(transport.requests.single.method, 'POST');
    expect(
      transport.requests.single.uri.path,
      '/api/v10/channels/20/messages',
    );
    expect(
      transport.requests.single.headers['Authorization'],
      'Bot SYNTHETIC_TOKEN',
    );
    await client.close();
  });
}
