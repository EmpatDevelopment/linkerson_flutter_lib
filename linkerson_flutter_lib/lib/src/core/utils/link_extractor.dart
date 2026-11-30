class LinkExtractor {
  /// Extracts link identifier from URL.
  /// Supports two formats:
  /// - Path segment: https://calendar.google.com/d8n6Ba
  /// - Query parameter: https://calendar.google.com/?link_id=d8n6Ba
  static String? extractDeepLinkIdentifier(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) {
      return null;
    }

    // 1. Try query parameter first
    final fromQuery = uri.queryParameters['link_id']?.trim();
    if (fromQuery != null && fromQuery.isNotEmpty) return fromQuery;

    // 2. Fall back to last path segment
    final fromPath = uri.pathSegments.lastOrNull?.trim();
    if (fromPath != null && fromPath.isNotEmpty) return fromPath;

    return null;
  }
}
