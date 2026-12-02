# Events and streams

`DiscordClient` exposes hot asynchronous broadcast streams:

| Stream | Type |
| --- | --- |
| `onReady` | `Stream<User>` |
| `onResumed` | `Stream<ResumedEvent>` |
| `onMessageCreate` | `Stream<Message>` |
| `onMessageUpdate` | `Stream<Message>` |
| `onMessageDelete` | `Stream<MessageDeleteEvent>` |
| `onInteractionCreate` | `Stream<Interaction>` |
| `onUnknownEvent` | `Stream<UnknownGatewayEvent>` |
| `onError` | `Stream<Object>` |

These streams do not replay events to late subscribers. Subscribe before
`connect()` if you need the first event. The separate `ready` future represents
the first bot user readiness.

```dart
import 'dart:io';

import 'package:discord_bot_sdk/discord_bot_sdk.dart';

void subscribe(DiscordClient client) {
  client.onReady.listen((user) {
    stdout.writeln('Ready as ${user.username ?? user.id.value}');
  });
  client.onMessageCreate.listen((message) async {
    // Keep callbacks short; send expensive work to an application queue.
  });
  client.onUnknownEvent.listen((event) {
    stdout.writeln('Unknown event: ${event.eventName}');
  });
  client.onError.listen((error) {
    stderr.writeln('SDK error (${error.runtimeType})');
  });
}
```

The dispatcher publishes through asynchronous broadcast controllers and does
not await subscriber work. A slow listener therefore should not perform
blocking work on the protocol path. Catch failures inside async listener
callbacks; subscriber exceptions are handled by the listener's Zone.

Malformed known event payloads are sent to `onError`; unknown event names are
published to `onUnknownEvent`.
