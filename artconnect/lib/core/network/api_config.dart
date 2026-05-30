import 'package:flutter/foundation.dart';

/// Runtime API configuration for ArtConnect HTTP client.
class ApiConfig {
  const ApiConfig._();

  static const String apiPrefix = '/api/v1';

  static const String _configuredBaseUrl = String.fromEnvironment(
    'ARTCONNECT_API_BASE_URL',
  );

  static String get baseUrl {
    if (_configuredBaseUrl.isNotEmpty) {
      return _configuredBaseUrl;
    }

    if (kIsWeb) {
      return '';
    }

    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:8000'
        : 'http://localhost:8000';
  }

  static Uri uri(String path, [Map<String, String>? query]) {
    final normalizedPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$baseUrl$normalizedPath').replace(queryParameters: query);
  }

  static String assetUrl(String url) {
    if (url.isEmpty ||
        url.startsWith('http://') ||
        url.startsWith('https://')) {
      return url;
    }

    final normalizedPath = url.startsWith('/') ? url : '/$url';
    return '$baseUrl$normalizedPath';
  }
}
