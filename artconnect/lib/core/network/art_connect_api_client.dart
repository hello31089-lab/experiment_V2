import '../../features/auth/domain/auth_session.dart';
import '../../features/auth/domain/interest_item.dart';
import '../../features/home/domain/models/city_item.dart';
import '../../features/home/domain/models/event_item.dart';
import '../../features/notifications/domain/notification_item.dart';
import '../../features/profile/domain/profile_data.dart';
import '../../features/together/domain/together_dashboard.dart';

/// Contract for ArtConnect backend access used by the UI layer.
abstract class ArtConnectApiClient {
  Future<AuthSession> login({required String email, required String password});

  Future<AuthSession> register({
    required String email,
    required String password,
    required String name,
  });

  Future<void> logout();

  Future<AuthSession?> restoreSession();

  Future<List<InterestItem>> fetchInterests();

  Future<AuthSession> saveInterests(List<String> interestIds);

  Future<List<CityItem>> fetchCities();

  Future<CityItem?> fetchCurrentCity();

  Future<CityItem> saveCurrentCity(String cityId);

  Future<List<EventItem>> fetchHomeBanners({String? cityId});

  Future<List<EventItem>> fetchHomeEvents({String? cityId});

  Future<EventItem> fetchEventDetail(String eventId);

  Future<EventItem> setFavorite(String eventId, {required bool isFavorite});

  Future<EventItem> setCompanySearch(
    String eventId, {
    required bool isLookingForCompany,
  });

  Future<TogetherDashboard> fetchTogetherDashboard();

  Future<void> likeTogetherCard(String cardId);

  Future<void> skipTogetherCard(String cardId);

  Future<ProfileData> fetchProfile();

  Future<ProfileData> updateProfile({
    required String name,
    required int? age,
    required String tagline,
    required String about,
  });

  Future<ProfileData> updateProfileContacts(List<ProfileContactInput> contacts);

  Future<ProfileData> uploadProfileAvatar({
    required String fileName,
    required List<int> bytes,
    required String contentType,
  });

  Future<MediaAsset> uploadMediaAsset({
    required String purpose,
    required String fileName,
    required List<int> bytes,
    required String contentType,
  });

  Future<PublicUserProfile> fetchPublicProfile(String userId);

  Future<void> reportUser(String userId, {required String reason});

  Future<void> blockUser(String userId);

  Future<AuthSession> changeAccountEmail({
    required String currentPassword,
    required String newEmail,
  });

  Future<void> changeAccountPassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> deleteAccount();

  Future<MasterApplication?> fetchMasterApplication();

  Future<MasterApplication> submitMasterApplication({
    required String description,
    required String portfolioUrl,
    required List<String> portfolioAssetIds,
  });

  Future<List<MasterEvent>> fetchMasterEvents();

  Future<MasterEvent> createMasterEvent(MasterEventDraft draft);

  Future<List<MasterApplication>> fetchAdminMasterApplications({
    required String adminToken,
  });

  Future<MasterApplication> approveMasterApplication({
    required String userId,
    required String adminToken,
  });

  Future<MasterApplication> rejectMasterApplication({
    required String userId,
    required String reason,
    required String adminToken,
  });

  Future<List<MasterEvent>> fetchAdminPendingEvents({
    required String adminToken,
  });

  Future<MasterEvent> approveAdminEvent({
    required String eventId,
    required String adminToken,
  });

  Future<MasterEvent> rejectAdminEvent({
    required String eventId,
    required String reason,
    required String adminToken,
  });

  Future<NotificationsSummary> fetchNotificationsSummary();

  Future<List<NotificationItem>> fetchNotifications();

  Future<void> markNotificationsRead();
}

/// Lightweight notifications badge model.
class NotificationsSummary {
  const NotificationsSummary({
    required this.hasUnread,
    required this.unreadCount,
  });

  final bool hasUnread;
  final int unreadCount;
}
