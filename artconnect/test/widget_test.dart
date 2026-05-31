import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:artconnect/app/app.dart';
import 'package:artconnect/core/network/art_connect_api_client.dart';
import 'package:artconnect/features/auth/domain/auth_session.dart';
import 'package:artconnect/features/auth/domain/interest_item.dart';
import 'package:artconnect/features/home/domain/models/city_item.dart';
import 'package:artconnect/features/home/domain/models/event_item.dart';
import 'package:artconnect/features/notifications/domain/notification_item.dart';
import 'package:artconnect/features/profile/domain/profile_data.dart';
import 'package:artconnect/features/together/domain/together_dashboard.dart';

void main() {
  const apiClient = _TestApiClient();

  testWidgets('App shell switches between tabs', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ArtConnectApp(apiClient: apiClient, skipAuth: true),
    );
    await tester.pumpAndSettle();

    expect(find.text('Куда пойдем сегодня?'), findsOneWidget);

    await tester.tap(find.text('Каталог'));
    await tester.pumpAndSettle();

    expect(find.text('Найти событие'), findsOneWidget);

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();

    expect(find.text('Test User'), findsOneWidget);
  });

  testWidgets('Together tab shows candidate feed', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ArtConnectApp(apiClient: apiClient, skipAuth: true),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Вместе'));
    await tester.pumpAndSettle();

    expect(find.text('Test Candidate, 27'), findsOneWidget);
    expect(find.text('Интересно'), findsOneWidget);
  });

  testWidgets('Event route opens event details by id', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ArtConnectApp(apiClient: apiClient, skipAuth: true),
    );
    await tester.pumpAndSettle();

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator.pushNamed('/event/evt_test');
    await tester.pumpAndSettle();

    expect(find.textContaining('Балет'), findsOneWidget);
  });
}

class _TestApiClient implements ArtConnectApiClient {
  const _TestApiClient();

  static const _session = AuthSession(
    accessToken: 'access',
    refreshToken: 'refresh',
    nextStep: 'main',
    userName: 'Test User',
    userEmail: 'test@example.com',
    onboardingCompleted: true,
  );

  static const _event = EventItem(
    id: 'evt_test',
    title: 'Балет «Лебединое озеро»',
    subtitle: 'Балет',
    schedule: '12 апреля, 13.00',
    location: '5 концерт театр',
    imageUrl: '',
    primaryActionLabel: 'Хочу пойти',
    secondaryActionLabel: 'Найти компанию',
    description: 'О мероприятии',
    priceLabel: 'от 2 400 ₽',
    tags: ['Балет'],
  );

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) async => _session;

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String name,
  }) async => _session;

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSession?> restoreSession() async => _session;

  @override
  Future<List<InterestItem>> fetchInterests() async => const [
    InterestItem(id: 'int_1', name: 'Керамика', slug: 'ceramics'),
  ];

  @override
  Future<AuthSession> saveInterests(List<String> interestIds) async => _session;

  @override
  Future<List<CityItem>> fetchCities() async => const [
    CityItem(
      id: 'city_moscow',
      name: 'Москва',
      region: 'Москва',
      isDefault: true,
    ),
  ];

  @override
  Future<CityItem?> fetchCurrentCity() async => const CityItem(
    id: 'city_moscow',
    name: 'Москва',
    region: 'Москва',
    isDefault: true,
  );

  @override
  Future<CityItem> saveCurrentCity(String cityId) async => const CityItem(
    id: 'city_moscow',
    name: 'Москва',
    region: 'Москва',
    isDefault: true,
  );

  @override
  Future<List<EventItem>> fetchHomeBanners({String? cityId}) async => const [];

  @override
  Future<List<EventItem>> fetchHomeEvents({String? cityId}) async => const [
    _event,
  ];

  @override
  Future<EventItem> fetchEventDetail(String eventId) async => _event;

  @override
  Future<EventItem> setFavorite(
    String eventId, {
    required bool isFavorite,
  }) async => _event;

  @override
  Future<EventItem> setCompanySearch(
    String eventId, {
    required bool isLookingForCompany,
  }) async => _event;

  @override
  Future<TogetherDashboard> fetchTogetherDashboard() async {
    return const TogetherDashboard(
      candidates: [
        TogetherCandidate(
          id: 'candidate',
          userId: 'usr_candidate',
          name: 'Test Candidate',
          age: 27,
          city: 'Test City',
          bio: 'Test bio',
          imageUrl: '',
          eventTitle: 'Test Event',
          tags: ['tag'],
          statusLabel: 'Online',
          highlightColorHex: '#DDF6DA',
          isOnline: true,
        ),
      ],
      likes: [],
      going: [],
      favorites: [],
    );
  }

  @override
  Future<void> likeTogetherCard(String cardId) async {}

  @override
  Future<void> skipTogetherCard(String cardId) async {}

  @override
  Future<ProfileData> fetchProfile() async {
    return const ProfileData(
      name: 'Test User',
      about: 'Test about',
      tagline: 'Test tagline',
      avatarUrl: '',
      interests: ['testing'],
      contacts: [],
      settings: [],
      studio: ProfileStudio(
        title: 'Test Studio',
        subtitle: 'Test craft',
        ctaLabel: 'Create',
        imageUrls: [],
      ),
    );
  }

  @override
  Future<ProfileData> updateProfile({
    required String name,
    required int? age,
    required String tagline,
    required String about,
  }) {
    return fetchProfile();
  }

  @override
  Future<ProfileData> updateProfileContacts(
    List<ProfileContactInput> contacts,
  ) {
    return fetchProfile();
  }

  @override
  Future<ProfileData> uploadProfileAvatar({
    required String fileName,
    required List<int> bytes,
    required String contentType,
  }) {
    return fetchProfile();
  }

  @override
  Future<MediaAsset> uploadMediaAsset({
    required String purpose,
    required String fileName,
    required List<int> bytes,
    required String contentType,
  }) async {
    return const MediaAsset(
      id: 'asset',
      purpose: 'avatar',
      url: '',
      contentType: 'image/png',
      size: 1,
      ownerUserId: 'usr_test',
    );
  }

  @override
  Future<PublicUserProfile> fetchPublicProfile(String userId) async {
    return const PublicUserProfile(
      id: 'usr_candidate',
      name: 'Test Candidate',
      age: 27,
      cityName: 'Test City',
      about: 'Test bio',
      avatarUrl: '',
      interests: ['tag'],
      isMaster: false,
      contacts: [],
      hasMutualInterest: false,
      masterProfile: null,
    );
  }

  @override
  Future<void> reportUser(String userId, {required String reason}) async {}

  @override
  Future<void> blockUser(String userId) async {}

  @override
  Future<AuthSession> changeAccountEmail({
    required String currentPassword,
    required String newEmail,
  }) async {
    return _session;
  }

  @override
  Future<void> changeAccountPassword({
    required String currentPassword,
    required String newPassword,
  }) async {}

  @override
  Future<void> deleteAccount() async {}

  @override
  Future<MasterApplication?> fetchMasterApplication() async => null;

  @override
  Future<MasterApplication> submitMasterApplication({
    required String description,
    required String portfolioUrl,
    required List<String> portfolioAssetIds,
  }) async {
    return const MasterApplication(
      userId: 'usr_test',
      userEmail: 'test@example.com',
      userName: 'Test User',
      status: 'pending',
      description: 'Test',
      portfolioUrl: '',
      portfolioAssetIds: [],
      createdAt: null,
      reviewedAt: null,
      rejectionReason: null,
    );
  }

  @override
  Future<List<MasterEvent>> fetchMasterEvents() async => const [];

  @override
  Future<MasterEvent> createMasterEvent(MasterEventDraft draft) async {
    return const MasterEvent(
      id: 'evt_master',
      status: 'pending',
      title: 'Test event',
      description: '',
      startAt: '',
      address: '',
      cityName: '',
      categorySlug: 'workshop',
      imageUrls: [],
      ticketUrl: '',
      priceType: 'free',
      priceAmount: null,
      isPushkinCard: false,
      isOnline: false,
      rejectionReason: null,
    );
  }

  @override
  Future<List<MasterApplication>> fetchAdminMasterApplications({
    required String adminToken,
  }) async {
    return const [];
  }

  @override
  Future<MasterApplication> approveMasterApplication({
    required String userId,
    required String adminToken,
  }) {
    return submitMasterApplication(
      description: 'Test',
      portfolioUrl: '',
      portfolioAssetIds: const [],
    );
  }

  @override
  Future<MasterApplication> rejectMasterApplication({
    required String userId,
    required String reason,
    required String adminToken,
  }) {
    return submitMasterApplication(
      description: 'Test',
      portfolioUrl: '',
      portfolioAssetIds: const [],
    );
  }

  @override
  Future<List<MasterEvent>> fetchAdminPendingEvents({
    required String adminToken,
  }) async {
    return const [];
  }

  @override
  Future<MasterEvent> approveAdminEvent({
    required String eventId,
    required String adminToken,
  }) {
    return createMasterEvent(
      MasterEventDraft(
        title: 'Test event',
        description: '',
        startAt: DateTime(2026),
        address: '',
        cityId: '',
        categorySlug: 'workshop',
        tagIds: const [],
        imageAssetIds: const [],
        ticketUrl: '',
        priceType: 'free',
        priceAmount: null,
        isPushkinCard: false,
        isOnline: false,
      ),
    );
  }

  @override
  Future<MasterEvent> rejectAdminEvent({
    required String eventId,
    required String reason,
    required String adminToken,
  }) {
    return approveAdminEvent(eventId: eventId, adminToken: adminToken);
  }

  @override
  Future<NotificationsSummary> fetchNotificationsSummary() async {
    return const NotificationsSummary(hasUnread: false, unreadCount: 0);
  }

  @override
  Future<List<NotificationItem>> fetchNotifications() async => const [];

  @override
  Future<void> markNotificationsRead() async {}
}
