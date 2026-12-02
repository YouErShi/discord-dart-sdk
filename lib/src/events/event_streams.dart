import 'dart:async';

import '../models/interaction.dart';
import '../models/message.dart';
import '../models/user.dart';
import 'discord_event.dart';
import 'unknown_gateway_event.dart';

class EventStreams {
  final ready = StreamController<User>.broadcast(sync: false);
  final resumed = StreamController<ResumedEvent>.broadcast(sync: false);
  final messageCreate = StreamController<Message>.broadcast(sync: false);
  final messageUpdate = StreamController<Message>.broadcast(sync: false);
  final messageDelete =
      StreamController<MessageDeleteEvent>.broadcast(sync: false);
  final interactionCreate =
      StreamController<Interaction>.broadcast(sync: false);
  final unknownEvent =
      StreamController<UnknownGatewayEvent>.broadcast(sync: false);
  final error = StreamController<Object>.broadcast(sync: false);

  Future<void> close() async {
    await ready.close();
    await resumed.close();
    await messageCreate.close();
    await messageUpdate.close();
    await messageDelete.close();
    await interactionCreate.close();
    await unknownEvent.close();
    await error.close();
  }
}
