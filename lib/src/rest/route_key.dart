class RouteKey {
  const RouteKey({
    required this.method,
    required this.routeTemplate,
    this.majorResourceKey = '',
  });

  final String method;
  final String routeTemplate;
  final String majorResourceKey;

  String get provisionalId =>
      '${method.toUpperCase()} $routeTemplate@$majorResourceKey';

  @override
  bool operator ==(Object other) =>
      other is RouteKey &&
      other.method == method &&
      other.routeTemplate == routeTemplate &&
      other.majorResourceKey == majorResourceKey;

  @override
  int get hashCode => Object.hash(
        method.toUpperCase(),
        routeTemplate,
        majorResourceKey,
      );

  @override
  String toString() => provisionalId;
}
