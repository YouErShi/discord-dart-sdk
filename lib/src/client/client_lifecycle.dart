class ClientLifecycle {
  bool closed = false;

  void ensureOpen() {
    if (closed) throw StateError('Discord client is closed');
  }
}
