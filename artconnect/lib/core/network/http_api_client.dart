import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../features/auth/domain/auth_session.dart';
import '../../features/auth/domain/interest_item.dart';
import '../../features/home/domain/models/city_item.dart';
import '../../features/home/domain/models/event_item.dart';
import '../../features/notifications/domain/notification_item.dart';
import '../../features/profile/domain/profile_data.dart';
import '../../features/together/domain/together_dashboard.dart';
import '../mappers/event_mapper.dart';
import '../mappers/together_mapper.dart';
import 'api_config.dart';
import 'api_exception.dart';
import 'art_connect_api_client.dart';
import 'token_storage.dart';

/// HTTP implementation of [ArtConnectApiClient] for `/api/v1` backend.
class HttpApiClient implements ArtConnectApiClient {
  HttpApiClient({http.Client? httpClient, TokenStorage? tokenStorage})
    : _httpClient = httpClient ?? http.Client(),
      _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _httpClient;
  final TokenStorage _tokenStorage;

  String? _accessToken;
  String? _refreshToken;

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/auth/login',
      body: {'email': email, 'password': password},
      authorized: false,
    );
    return _saveAuthPayload(json);
  }

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/auth/register',
      body: {'email': email, 'password': password, 'name': name},
      authorized: false,
    );
    return _saveAuthPayload(json);
  }

  @override
  Future<void> logout() async {
    final refreshToken =
        _refreshToken ?? await _tokenStorage.readRefreshToken();
    if (refreshToken != null && refreshToken.isNotEmpty) {
      try {
        await _requestJson(
          method: 'POST',
          path: '${ApiConfig.apiPrefix}/auth/logout',
          body: {'refreshToken': refreshToken},
          authorized: false,
        );
      } on ApiException {
        // Ignore logout network errors and clear local session anyway.
      }
    }

    await _clearLocalSession();
  }

  @override
  Future<AuthSession?> restoreSession() async {
    _accessToken = await _tokenStorage.readAccessToken();
    _refreshToken = await _tokenStorage.readRefreshToken();
    if (_accessToken == null || _refreshToken == null) {
      return null;
    }

    try {
      final json = await _requestJson(
        method: 'GET',
        path: '${ApiConfig.apiPrefix}/auth/me',
      );
      final user = json['user'] as Map<String, dynamic>? ?? const {};
      return AuthSession(
        accessToken: _accessToken!,
        refreshToken: _refreshToken!,
        nextStep: json['nextStep'] as String? ?? 'main',
        userName: user['name'] as String? ?? '',
        userEmail: user['email'] as String? ?? '',
        onboardingCompleted: user['onboardingCompleted'] as bool? ?? false,
      );
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _clearLocalSession();
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<List<InterestItem>> fetchInterests() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/interests',
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => InterestItem.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<AuthSession> saveInterests(List<String> interestIds) async {
    final json = await _requestJson(
      method: 'PUT',
      path: '${ApiConfig.apiPrefix}/users/me/interests',
      body: {'interestIds': interestIds},
    );
    return _saveAuthPayload(json);
  }

  @override
  Future<List<CityItem>> fetchCities() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/cities',
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => CityItem.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<CityItem?> fetchCurrentCity() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/users/me/city',
    );
    final city = json['city'] as Map<String, dynamic>?;
    if (city == null) {
      return null;
    }
    return CityItem.fromJson(city);
  }

  @override
  Future<CityItem> saveCurrentCity(String cityId) async {
    final json = await _requestJson(
      method: 'PUT',
      path: '${ApiConfig.apiPrefix}/users/me/city',
      body: {'cityId': cityId},
    );
    return CityItem.fromJson(json['city'] as Map<String, dynamic>);
  }

  @override
  Future<List<EventItem>> fetchHomeBanners({String? cityId}) async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/home/banners',
      query: cityId == null ? null : {'cityId': cityId},
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => EventMapper.fromBanner(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<List<EventItem>> fetchHomeEvents({String? cityId}) async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/home/events',
      query: cityId == null ? null : {'cityId': cityId},
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => EventMapper.fromCard(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<EventItem> fetchEventDetail(String eventId) async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/events/$eventId',
    );
    final event = json['event'] as Map<String, dynamic>? ?? const {};
    return EventMapper.fromDetail(event);
  }

  @override
  Future<EventItem> setFavorite(
    String eventId, {
    required bool isFavorite,
  }) async {
    await _requestJson(
      method: isFavorite ? 'POST' : 'DELETE',
      path: '${ApiConfig.apiPrefix}/events/$eventId/favorite',
    );
    return fetchEventDetail(eventId);
  }

  @override
  Future<EventItem> setCompanySearch(
    String eventId, {
    required bool isLookingForCompany,
  }) async {
    await _requestJson(
      method: isLookingForCompany ? 'POST' : 'DELETE',
      path: '${ApiConfig.apiPrefix}/events/$eventId/company-search',
    );
    return fetchEventDetail(eventId);
  }

  @override
  Future<TogetherDashboard> fetchTogetherDashboard() async {
    final results = await Future.wait<Object>([
      _requestJson(
        method: 'GET',
        path: '${ApiConfig.apiPrefix}/together/cards',
      ),
      _requestJson(
        method: 'GET',
        path: '${ApiConfig.apiPrefix}/together/likes',
      ),
      _requestJson(
        method: 'GET',
        path: '${ApiConfig.apiPrefix}/together/going-events',
      ),
      _requestJson(
        method: 'GET',
        path: '${ApiConfig.apiPrefix}/together/favorites',
      ),
    ]);

    final cardsJson = results[0] as Map<String, dynamic>;
    final likesJson = results[1] as Map<String, dynamic>;
    final goingJson = results[2] as Map<String, dynamic>;
    final favoritesJson = results[3] as Map<String, dynamic>;

    final candidates = (cardsJson['items'] as List<dynamic>? ?? const [])
        .map(
          (item) =>
              TogetherMapper.candidateFromCard(item as Map<String, dynamic>),
        )
        .toList(growable: false);
    final likes = (likesJson['items'] as List<dynamic>? ?? const [])
        .map(
          (item) =>
              TogetherMapper.candidateFromCard(item as Map<String, dynamic>),
        )
        .toList(growable: false);
    final going = (goingJson['items'] as List<dynamic>? ?? const [])
        .map(
          (item) => TogetherMapper.eventFromCard(item as Map<String, dynamic>),
        )
        .toList(growable: false);
    final favorites = (favoritesJson['items'] as List<dynamic>? ?? const [])
        .map(
          (item) => TogetherMapper.eventFromCard(item as Map<String, dynamic>),
        )
        .toList(growable: false);

    return TogetherDashboard(
      candidates: candidates,
      likes: likes,
      going: going,
      favorites: favorites,
    );
  }

  @override
  Future<void> likeTogetherCard(String cardId) async {
    await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/together/cards/$cardId/like',
    );
  }

  @override
  Future<void> skipTogetherCard(String cardId) async {
    await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/together/cards/$cardId/skip',
    );
  }

  @override
  Future<ProfileData> fetchProfile() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/users/me/profile',
    );
    return _profileFromPayload(json);
  }

  @override
  Future<ProfileData> updateProfile({
    required String name,
    required int? age,
    required String tagline,
    required String about,
  }) async {
    final json = await _requestJson(
      method: 'PATCH',
      path: '${ApiConfig.apiPrefix}/users/me/profile',
      body: {'name': name, 'age': age, 'tagline': tagline, 'about': about},
    );
    return _profileFromPayload(json);
  }

  @override
  Future<ProfileData> updateProfileContacts(
    List<ProfileContactInput> contacts,
  ) async {
    final json = await _requestJson(
      method: 'PUT',
      path: '${ApiConfig.apiPrefix}/users/me/contacts',
      body: {'contacts': contacts.map((contact) => contact.toJson()).toList()},
    );
    return _profileFromPayload(json);
  }

  @override
  Future<ProfileData> uploadProfileAvatar({
    required String fileName,
    required List<int> bytes,
    required String contentType,
  }) async {
    final asset = await uploadMediaAsset(
      purpose: 'avatar',
      fileName: fileName,
      bytes: bytes,
      contentType: contentType,
    );
    final assetId = asset.id;
    if (assetId.isEmpty) {
      throw const ApiException('Backend не вернул идентификатор файла.');
    }

    final json = await _requestJson(
      method: 'PUT',
      path: '${ApiConfig.apiPrefix}/users/me/avatar',
      body: {'assetId': assetId},
    );
    return _profileFromPayload(json);
  }

  @override
  Future<MediaAsset> uploadMediaAsset({
    required String purpose,
    required String fileName,
    required List<int> bytes,
    required String contentType,
  }) async {
    final mediaJson = await _uploadMediaAsset(
      purpose: purpose,
      fileName: fileName,
      bytes: bytes,
      contentType: contentType,
    );
    final asset = mediaJson['asset'] as Map<String, dynamic>? ?? const {};
    return MediaAsset.fromJson(asset);
  }

  @override
  Future<PublicUserProfile> fetchPublicProfile(String userId) async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/users/$userId/profile',
    );
    final profile = json['profile'] as Map<String, dynamic>? ?? const {};
    return PublicUserProfile.fromJson(profile);
  }

  @override
  Future<void> reportUser(String userId, {required String reason}) async {
    await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/users/$userId/report',
      body: {'reason': reason},
    );
  }

  @override
  Future<void> blockUser(String userId) async {
    await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/users/$userId/block',
    );
  }

  @override
  Future<AuthSession> changeAccountEmail({
    required String currentPassword,
    required String newEmail,
  }) async {
    final json = await _requestJson(
      method: 'PATCH',
      path: '${ApiConfig.apiPrefix}/auth/me/email',
      body: {'currentPassword': currentPassword, 'newEmail': newEmail},
    );
    return _saveAuthPayload(json);
  }

  @override
  Future<void> changeAccountPassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _requestJson(
      method: 'PATCH',
      path: '${ApiConfig.apiPrefix}/auth/me/password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  @override
  Future<void> deleteAccount() async {
    await _requestJson(
      method: 'DELETE',
      path: '${ApiConfig.apiPrefix}/auth/me',
    );
    await _clearLocalSession();
  }

  @override
  Future<MasterApplication?> fetchMasterApplication() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/users/me/master-application',
    );
    final application = json['application'];
    if (application is! Map<String, dynamic>) {
      return null;
    }
    return MasterApplication.fromJson(application);
  }

  @override
  Future<MasterApplication> submitMasterApplication({
    required String description,
    required String portfolioUrl,
    required List<String> portfolioAssetIds,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/users/me/master-application',
      body: {
        'description': description,
        'portfolioUrl': portfolioUrl,
        'portfolioAssetIds': portfolioAssetIds,
      },
    );
    return MasterApplication.fromJson(
      json['application'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  Future<List<MasterEvent>> fetchMasterEvents() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/master/events',
    );
    return _masterEventsFromPayload(json);
  }

  @override
  Future<MasterEvent> createMasterEvent(MasterEventDraft draft) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/master/events',
      body: draft.toJson(),
    );
    return MasterEvent.fromJson(
      json['event'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  Future<List<MasterApplication>> fetchAdminMasterApplications({
    required String adminToken,
  }) async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/admin/master-applications',
      authorized: false,
      headers: {'X-Admin-Token': adminToken},
    );
    final items = json['applications'] as List<dynamic>? ?? const [];
    return items
        .map((item) => MasterApplication.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<MasterApplication> approveMasterApplication({
    required String userId,
    required String adminToken,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/admin/master-applications/$userId/approve',
      authorized: false,
      headers: {'X-Admin-Token': adminToken},
    );
    return MasterApplication.fromJson(
      json['application'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  Future<MasterApplication> rejectMasterApplication({
    required String userId,
    required String reason,
    required String adminToken,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/admin/master-applications/$userId/reject',
      body: {'reason': reason},
      authorized: false,
      headers: {'X-Admin-Token': adminToken},
    );
    return MasterApplication.fromJson(
      json['application'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  Future<List<MasterEvent>> fetchAdminPendingEvents({
    required String adminToken,
  }) async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/admin/events',
      authorized: false,
      headers: {'X-Admin-Token': adminToken},
    );
    return _masterEventsFromPayload(json);
  }

  @override
  Future<MasterEvent> approveAdminEvent({
    required String eventId,
    required String adminToken,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/admin/events/$eventId/approve',
      authorized: false,
      headers: {'X-Admin-Token': adminToken},
    );
    return MasterEvent.fromJson(
      json['event'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  Future<MasterEvent> rejectAdminEvent({
    required String eventId,
    required String reason,
    required String adminToken,
  }) async {
    final json = await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/admin/events/$eventId/reject',
      body: {'reason': reason},
      authorized: false,
      headers: {'X-Admin-Token': adminToken},
    );
    return MasterEvent.fromJson(
      json['event'] as Map<String, dynamic>? ?? const {},
    );
  }

  @override
  Future<NotificationsSummary> fetchNotificationsSummary() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/notifications/summary',
    );
    return NotificationsSummary(
      hasUnread: json['hasUnread'] as bool? ?? false,
      unreadCount: json['unreadCount'] as int? ?? 0,
    );
  }

  @override
  Future<List<NotificationItem>> fetchNotifications() async {
    final json = await _requestJson(
      method: 'GET',
      path: '${ApiConfig.apiPrefix}/notifications',
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => NotificationItem.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<void> markNotificationsRead() async {
    await _requestJson(
      method: 'POST',
      path: '${ApiConfig.apiPrefix}/notifications/read',
    );
  }

  ProfileData _profileFromPayload(Map<String, dynamic> json) {
    final profile = json['profile'] as Map<String, dynamic>? ?? json;
    return ProfileData.fromJson(profile);
  }

  List<MasterEvent> _masterEventsFromPayload(Map<String, dynamic> json) {
    final items = json['events'] as List<dynamic>? ?? const [];
    return items
        .map((item) => MasterEvent.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<Map<String, dynamic>> _uploadMediaAsset({
    required String purpose,
    required String fileName,
    required List<int> bytes,
    required String contentType,
    bool allowRetry = true,
  }) async {
    final headers = <String, String>{};
    final token = _accessToken ?? await _tokenStorage.readAccessToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    final request =
        http.MultipartRequest(
            'POST',
            ApiConfig.uri('${ApiConfig.apiPrefix}/media/assets'),
          )
          ..headers.addAll(headers)
          ..fields['purpose'] = purpose
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: fileName,
              contentType: MediaType.parse(contentType),
            ),
          );

    final streamedResponse = await _httpClient.send(request);
    final response = http.Response(
      await streamedResponse.stream.bytesToString(),
      streamedResponse.statusCode,
      headers: streamedResponse.headers,
      request: streamedResponse.request,
      reasonPhrase: streamedResponse.reasonPhrase,
    );

    if (response.statusCode == 401 && allowRetry) {
      final refreshed = await _refreshTokens();
      if (refreshed) {
        return _uploadMediaAsset(
          purpose: purpose,
          fileName: fileName,
          bytes: bytes,
          contentType: contentType,
          allowRetry: false,
        );
      }
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _parseError(response);
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<AuthSession> _saveAuthPayload(Map<String, dynamic> json) async {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    final accessToken = json['accessToken'] as String? ?? '';
    final refreshToken = json['refreshToken'] as String? ?? '';
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    await _tokenStorage.saveTokens(
      accessToken: accessToken,
      refreshToken: refreshToken,
    );

    return AuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken,
      nextStep: json['nextStep'] as String? ?? 'main',
      userName: user['name'] as String? ?? '',
      userEmail: user['email'] as String? ?? '',
      onboardingCompleted: user['onboardingCompleted'] as bool? ?? false,
    );
  }

  Future<Map<String, dynamic>> _requestJson({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String>? query,
    Map<String, String>? headers,
    bool authorized = true,
    bool allowRetry = true,
  }) async {
    late final http.Response response;
    try {
      response = await _send(
        method: method,
        path: path,
        body: body,
        query: query,
        extraHeaders: headers,
        authorized: authorized,
      );
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Сервер временно недоступен. Повторите попытку позже.',
      );
    }

    if (response.statusCode == 401 && authorized && allowRetry) {
      final refreshed = await _refreshTokens();
      if (refreshed) {
        return _requestJson(
          method: method,
          path: path,
          body: body,
          query: query,
          headers: headers,
          authorized: authorized,
          allowRetry: false,
        );
      }
    }

    if (response.statusCode == 204) {
      return const {};
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw _parseError(response);
    }

    if (response.body.isEmpty) {
      return const {};
    }

    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<http.Response> _send({
    required String method,
    required String path,
    Map<String, dynamic>? body,
    Map<String, String>? query,
    Map<String, String>? extraHeaders,
    required bool authorized,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (extraHeaders != null) {
      headers.addAll(extraHeaders);
    }
    if (authorized) {
      final token = _accessToken ?? await _tokenStorage.readAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    final uri = ApiConfig.uri(path, query);
    switch (method) {
      case 'GET':
        return _httpClient.get(uri, headers: headers);
      case 'POST':
        return _httpClient.post(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'PATCH':
        return _httpClient.patch(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'PUT':
        return _httpClient.put(
          uri,
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        );
      case 'DELETE':
        return _httpClient.delete(uri, headers: headers);
      default:
        throw ApiException('Неподдерживаемый HTTP-метод: $method');
    }
  }

  Future<bool> _refreshTokens() async {
    final refreshToken =
        _refreshToken ?? await _tokenStorage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    try {
      final json = await _requestJson(
        method: 'POST',
        path: '${ApiConfig.apiPrefix}/auth/refresh',
        body: {'refreshToken': refreshToken},
        authorized: false,
        allowRetry: false,
      );
      _accessToken = json['accessToken'] as String?;
      _refreshToken = json['refreshToken'] as String?;
      if (_accessToken == null || _refreshToken == null) {
        return false;
      }
      await _tokenStorage.saveTokens(
        accessToken: _accessToken!,
        refreshToken: _refreshToken!,
      );
      return true;
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await _clearLocalSession();
        return false;
      }
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Сервер временно недоступен. Повторите попытку позже.',
      );
    }
  }

  Future<void> _clearLocalSession() async {
    _accessToken = null;
    _refreshToken = null;
    await _tokenStorage.clear();
  }

  ApiException _parseError(http.Response response) {
    try {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final error = json['error'] as Map<String, dynamic>?;
      final message = error?['message'] as String?;
      if (message != null && message.isNotEmpty) {
        return ApiException(message, statusCode: response.statusCode);
      }
    } catch (_) {
      // Fall through to generic message.
    }

    return ApiException(
      'Запрос завершился с кодом ${response.statusCode}.',
      statusCode: response.statusCode,
    );
  }
}
