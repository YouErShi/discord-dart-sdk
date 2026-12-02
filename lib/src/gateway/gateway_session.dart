class GatewaySessionSnapshot {
  GatewaySessionSnapshot({
    required this.sessionId,
    required this.resumeGatewayUrl,
    required this.sequence,
  });

  final String sessionId;
  final String resumeGatewayUrl;
  final int sequence;

  GatewaySessionSnapshot copyWith({int? sequence}) => GatewaySessionSnapshot(
        sessionId: sessionId,
        resumeGatewayUrl: resumeGatewayUrl,
        sequence: sequence ?? this.sequence,
      );
}

abstract interface class GatewaySessionStore {
  Future<GatewaySessionSnapshot?> load();
  Future<void> save(GatewaySessionSnapshot snapshot);
  Future<void> clear();
}

class InMemoryGatewaySessionStore implements GatewaySessionStore {
  GatewaySessionSnapshot? _snapshot;

  @override
  Future<void> clear() async => _snapshot = null;

  @override
  Future<GatewaySessionSnapshot?> load() async => _snapshot;

  @override
  Future<void> save(GatewaySessionSnapshot snapshot) async =>
      _snapshot = snapshot;
}
