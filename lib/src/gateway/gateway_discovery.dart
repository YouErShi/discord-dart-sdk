abstract interface class GatewayDiscovery {
  Future<GatewayDiscoveryInfo> discover();
}

class GatewayDiscoveryInfo {
  GatewayDiscoveryInfo({
    required this.url,
    required this.total,
    required this.remaining,
    required this.resetAfter,
    required this.maxConcurrency,
  });

  final Uri url;
  final int total;
  final int remaining;
  final Duration resetAfter;
  final int maxConcurrency;
}
