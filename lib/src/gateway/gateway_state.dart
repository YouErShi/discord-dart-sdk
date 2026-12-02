enum GatewayState {
  idle,
  discovering,
  connecting,
  awaitingHello,
  identifying,
  resuming,
  connected,
  reconnecting,
  backoff,
  closing,
  closed,
  failed,
}
