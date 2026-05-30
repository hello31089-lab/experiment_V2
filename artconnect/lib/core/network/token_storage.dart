import 'package:shared_preferences/shared_preferences.dart';

/// Persists auth tokens between app launches.
class TokenStorage {
  TokenStorage({SharedPreferences? preferences})
    : _preferencesFuture = preferences != null
          ? Future.value(preferences)
          : SharedPreferences.getInstance();

  final Future<SharedPreferences> _preferencesFuture;

  static const _accessTokenKey = 'artconnect_access_token';
  static const _refreshTokenKey = 'artconnect_refresh_token';

  Future<String?> readAccessToken() async {
    final preferences = await _preferencesFuture;
    return preferences.getString(_accessTokenKey);
  }

  Future<String?> readRefreshToken() async {
    final preferences = await _preferencesFuture;
    return preferences.getString(_refreshTokenKey);
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final preferences = await _preferencesFuture;
    await preferences.setString(_accessTokenKey, accessToken);
    await preferences.setString(_refreshTokenKey, refreshToken);
  }

  Future<void> clear() async {
    final preferences = await _preferencesFuture;
    await preferences.remove(_accessTokenKey);
    await preferences.remove(_refreshTokenKey);
  }
}
