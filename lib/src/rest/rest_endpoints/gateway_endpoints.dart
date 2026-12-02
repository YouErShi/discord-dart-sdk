class GatewaySessionStartLimit {
  GatewaySessionStartLimit({
    required this.total,
    required this.remaining,
    required this.resetAfter,
    required this.maxConcurrency,
  });

  final int total;
  final int remaining;
  final Duration resetAfter;
  final int maxConcurrency;

  factory GatewaySessionStartLimit.fromJson(Map<String, Object?> json) {
    final resetAfter = json['reset_after'];
    return GatewaySessionStartLimit(
      total: json['total'] is int ? json['total'] as int : 0,
      remaining: json['remaining'] is int ? json['remaining'] as int : 0,
      resetAfter: resetAfter is num
          ? Duration(
              milliseconds: (resetAfter * 1000).round(),
            )
          : Duration.zero,
      maxConcurrency:
          json['max_concurrency'] is int ? json['max_concurrency'] as int : 1,
    );
  }
}

class GatewayBotInfo {
  GatewayBotInfo({
    required this.url,
    required this.shards,
    required this.sessionStartLimit,
  });

  final Uri url;
  final int shards;
  final GatewaySessionStartLimit sessionStartLimit;

  factory GatewayBotInfo.fromJson(Object? value) {
    if (value is! Map) {
      throw const FormatException('Gateway bot response must be an object');
    }
    final url = value['url'];
    final shards = value['shards'];
    final limit = value['session_start_limit'];
    if (url is! String || shards is! int || limit is! Map) {
      throw const FormatException('Invalid Gateway bot response');
    }
    final parsedUrl = Uri.tryParse(url);
    if (parsedUrl == null) {
      throw const FormatException('Invalid Gateway URL');
    }
    final limitMap = <String, Object?>{};
    for (final entry in limit.entries) {
      if (entry.key is String) {
        limitMap[entry.key as String] = entry.value;
      }
    }
    return GatewayBotInfo(
      url: parsedUrl,
      shards: shards,
      sessionStartLimit: GatewaySessionStartLimit.fromJson(limitMap),
    );
  }

  @override
  String toString() => 'GatewayBotInfo(url: $url, shards: $shards)';
}
