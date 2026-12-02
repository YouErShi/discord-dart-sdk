String interactionCallbackUriText(
  String base,
  String applicationId,
  String interactionId,
  String interactionToken,
) =>
    '$base/interactions/$applicationId/$interactionToken/callback';
