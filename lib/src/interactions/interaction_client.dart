import '../exceptions/interaction_exceptions.dart';
import '../internal/clock.dart';
import '../models/interaction.dart';
import '../models/message.dart';
import '../rest/rest_client.dart';
import 'interaction_response.dart';
import 'interaction_token_state.dart';

class InteractionClient {
  InteractionClient({
    required this.rest,
    required this.interaction,
    required Clock clock,
  }) : state = InteractionTokenState(
          interactionId: interaction.id.value,
          receivedAt: clock.monotonicNow,
          clock: clock,
        );

  final DiscordRestClient rest;
  final Interaction interaction;
  final InteractionTokenState state;

  Future<void> reply(InteractionResponse response) async {
    state.claimInitial();
    state.markReplied();
    try {
      await rest.sendInteractionCallback(
        interaction.id,
        interaction.token,
        response,
      );
    } catch (_) {
      state.markFailed();
      rethrow;
    }
  }

  Future<void> deferReply({bool ephemeral = false}) async {
    state.claimInitial();
    state.markDeferred();
    try {
      await rest.sendInteractionCallback(
        interaction.id,
        interaction.token,
        InteractionResponse(
          type: 5,
          ephemeral: ephemeral,
        ),
      );
    } catch (_) {
      state.markFailed();
      rethrow;
    }
  }

  Future<Message> editReply(InteractionResponse response) {
    _ensureAcknowledged('Original interaction response is not acknowledged');
    return rest.editInteractionOriginal(
      interaction.applicationId,
      interaction.token,
      response,
    );
  }

  Future<Message> followUp(InteractionResponse response) {
    _ensureAcknowledged('Interaction must be acknowledged before follow-up');
    return rest.sendInteractionFollowUp(
      interaction.applicationId,
      interaction.token,
      response,
    );
  }

  void _ensureAcknowledged(String message) {
    _ensureFollowUpAllowed();
    if (state.state != InteractionResponseState.replied &&
        state.state != InteractionResponseState.deferred) {
      throw InteractionAlreadyAcknowledgedException(message);
    }
  }

  void _ensureFollowUpAllowed() {
    if (state.isExpired) {
      state.state = InteractionResponseState.expired;
      throw const InteractionExpiredException(
        'Interaction token is expired',
      );
    }
  }
}
