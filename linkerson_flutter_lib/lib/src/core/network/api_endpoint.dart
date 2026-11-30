enum ApiEndpoint {
  sendFingerprint(
    path: '/api/v1/match',
  ),
  handlePostDeeplink(
    path: '/api/v1/deeplink',
  );

  const ApiEndpoint({required this.path});

  final String path;
}
