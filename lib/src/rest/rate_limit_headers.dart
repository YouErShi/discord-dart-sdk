class RateLimitHeaders {
  const RateLimitHeaders({
    this.limit,
    this.remaining,
    this.reset,
    this.resetAfter,
    this.bucket,
  });

  final int? limit;
  final int? remaining;
  final double? reset;
  final Duration? resetAfter;
  final String? bucket;

  static String? _header(Map<String, String> headers, String name) {
    final lower = name.toLowerCase();
    for (final entry in headers.entries) {
      if (entry.key.toLowerCase() == lower) return entry.value;
    }
    return null;
  }

  static int? _int(Map<String, String> headers, String name) =>
      int.tryParse(_header(headers, name) ?? '');

  static double? _double(Map<String, String> headers, String name) =>
      double.tryParse(_header(headers, name) ?? '');

  factory RateLimitHeaders.parse(Map<String, String> headers) {
    final resetAfter = _double(headers, 'X-RateLimit-Reset-After');
    final remaining = _int(headers, 'X-RateLimit-Remaining');
    return RateLimitHeaders(
      limit: _int(headers, 'X-RateLimit-Limit'),
      remaining: remaining == null ? null : (remaining < 0 ? 0 : remaining),
      reset: _double(headers, 'X-RateLimit-Reset'),
      resetAfter: resetAfter == null
          ? null
          : Duration(microseconds: (resetAfter * 1000000).round()),
      bucket: _header(headers, 'X-RateLimit-Bucket'),
    );
  }
}
