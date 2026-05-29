import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../features/profile/domain/profile_data.dart';
import '../../features/together/domain/together_dashboard.dart';

class MockApiClient {
  MockApiClient({http.Client? httpClient, String? baseUrl})
    : _httpClient = httpClient ?? http.Client(),
      _baseUrl = baseUrl ?? _defaultBaseUrl;

  final http.Client _httpClient;
  final String _baseUrl;

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://localhost:3000';
    }

    return defaultTargetPlatform == TargetPlatform.android
        ? 'http://10.0.2.2:3000'
        : 'http://localhost:3000';
  }

  Future<TogetherDashboard> fetchTogetherDashboard() async {
    final json = await _getJson('/api/together');
    return TogetherDashboard.fromJson(json);
  }

  Future<ProfileData> fetchProfile() async {
    final json = await _getJson('/api/profile');
    return ProfileData.fromJson(json);
  }

  Future<Map<String, dynamic>> _getJson(String path) async {
    final response = await _httpClient.get(Uri.parse('$_baseUrl$path'));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw MockApiException(
        'Запрос $path завершился с кодом ${response.statusCode}.',
      );
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}

class MockApiException implements Exception {
  const MockApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
