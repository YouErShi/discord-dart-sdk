import '../internal/clock.dart';
import '../exceptions/interaction_exceptions.dart';

enum InteractionResponseState {
  unacknowledged,
  replied,
  deferred,
  expired,
  failed,
}

class InteractionTokenState {
  InteractionTokenState({
    required this.interactionId,
    required this.receivedAt,
    required Clock clock,
  })  : _clock = clock,
        state = InteractionResponseState.unacknowledged;

  final String interactionId;
  final Duration receivedAt;
  final Clock _clock;
  InteractionResponseState state;

  bool get isExpired =>
      _clock.monotonicNow - receivedAt >= const Duration(minutes: 15);

  bool get initialDeadlineExpired =>
      _clock.monotonicNow - receivedAt >= const Duration(seconds: 3);

  void claimInitial() {
    if (isExpired) {
      state = InteractionResponseState.expired;
      throw const InteractionExpiredException(
        'Interaction token is expired',
      );
    }
    if (initialDeadlineExpired) {
      state = InteractionResponseState.expired;
      throw const InteractionExpiredException(
        'Interaction initial response deadline exceeded',
      );
    }
    if (state != InteractionResponseState.unacknowledged) {
      throw const InteractionAlreadyAcknowledgedException(
        'Interaction already acknowledged',
      );
    }
  }

  void markReplied() => state = InteractionResponseState.replied;
  void markDeferred() => state = InteractionResponseState.deferred;
  void markFailed() => state = InteractionResponseState.failed;
}
