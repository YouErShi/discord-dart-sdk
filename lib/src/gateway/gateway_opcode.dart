enum GatewayOpcode {
  dispatch(0),
  heartbeat(1),
  identify(2),
  resume(6),
  reconnect(7),
  requestGuildMembers(8),
  invalidSession(9),
  hello(10),
  heartbeatAck(11);

  const GatewayOpcode(this.value);
  final int value;

  static GatewayOpcode? fromValue(int value) =>
      GatewayOpcode.values.where((item) => item.value == value).firstOrNull;
}
