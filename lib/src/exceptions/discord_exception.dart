class DiscordException implements Exception {
  const DiscordException(
    this.message, {
    this.code,
    this.status,
    this.metadata = const {},
  });

  final String message;
  final int? code;
  final int? status;
  final Map<String, Object?> metadata;

  @override
  String toString() => 'DiscordException: $message';
}
