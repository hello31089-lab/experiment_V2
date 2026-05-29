class ProfileData {
  const ProfileData({
    required this.name,
    this.age,
    required this.about,
    required this.tagline,
    required this.avatarUrl,
    required this.interests,
    required this.contacts,
    required this.settings,
    required this.studio,
    this.isMaster = false,
    this.masterApplicationStatus,
    this.masterProfile,
  });

  final String name;
  final int? age;
  final String about;
  final String tagline;
  final String avatarUrl;
  final List<String> interests;
  final List<ProfileContact> contacts;
  final List<ProfileMenuItem> settings;
  final ProfileStudio studio;
  final bool isMaster;
  final MasterApplicationStatus? masterApplicationStatus;
  final MasterProfile? masterProfile;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    final masterProfile = json['masterProfile'] is Map<String, dynamic>
        ? MasterProfile.fromJson(json['masterProfile'] as Map<String, dynamic>)
        : null;
    final studio = ProfileStudio.fromJson(
      json['studio'] as Map<String, dynamic>? ?? const {},
      masterProfile: masterProfile,
    );

    return ProfileData(
      name: json['name'] as String? ?? '',
      age: json['age'] as int?,
      about: json['about'] as String? ?? '',
      tagline: json['tagline'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      interests: (json['interests'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(growable: false),
      contacts: (json['contacts'] as List<dynamic>? ?? const [])
          .map((item) => ProfileContact.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      settings: (json['settings'] as List<dynamic>? ?? const [])
          .map((item) => ProfileMenuItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      studio: studio,
      isMaster: json['isMaster'] as bool? ?? false,
      masterApplicationStatus:
          json['masterApplicationStatus'] is Map<String, dynamic>
          ? MasterApplicationStatus.fromJson(
              json['masterApplicationStatus'] as Map<String, dynamic>,
            )
          : null,
      masterProfile: masterProfile,
    );
  }
}

class ProfileContact {
  const ProfileContact({
    required this.id,
    required this.type,
    required this.label,
    required this.value,
    required this.url,
    required this.icon,
  });

  final String id;
  final String type;
  final String label;
  final String value;
  final String url;
  final String icon;

  factory ProfileContact.fromJson(Map<String, dynamic> json) {
    return ProfileContact(
      id: json['id'] as String? ?? '',
      type: json['type'] as String? ?? '',
      label: json['label'] as String? ?? '',
      value: json['value'] as String? ?? '',
      url: json['url'] as String? ?? '',
      icon: json['icon'] as String? ?? 'link',
    );
  }
}

class ProfileMenuItem {
  const ProfileMenuItem({
    required this.id,
    required this.title,
    required this.subtitle,
  });

  final String id;
  final String title;
  final String subtitle;

  factory ProfileMenuItem.fromJson(Map<String, dynamic> json) {
    return ProfileMenuItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
    );
  }
}

class ProfileStudio {
  const ProfileStudio({
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.imageUrls,
  });

  final String title;
  final String subtitle;
  final String ctaLabel;
  final List<String> imageUrls;

  factory ProfileStudio.fromJson(
    Map<String, dynamic> json, {
    MasterProfile? masterProfile,
  }) {
    final imageUrls = (json['imageUrls'] as List<dynamic>? ?? const [])
        .map((item) => item as String)
        .toList(growable: false);
    final portfolioUrls = masterProfile == null
        ? const <String>[]
        : masterProfile.portfolioAssetIds
              .map(_mediaUrlFromAssetId)
              .toList(growable: false);

    return ProfileStudio(
      title: json['title'] as String? ?? masterProfile?.studioTitle ?? '',
      subtitle:
          json['subtitle'] as String? ??
          (masterProfile?.portfolioUrl.isNotEmpty == true
              ? masterProfile!.portfolioUrl
              : ''),
      ctaLabel: json['ctaLabel'] as String? ?? '',
      imageUrls: imageUrls.isNotEmpty ? imageUrls : portfolioUrls,
    );
  }
}

class ProfileContactInput {
  const ProfileContactInput({required this.type, required this.value});

  final String type;
  final String value;

  Map<String, dynamic> toJson() {
    return {'type': type, 'value': value};
  }
}

class MasterApplicationStatus {
  const MasterApplicationStatus({
    required this.status,
    required this.rejectionReason,
  });

  final String status;
  final String? rejectionReason;

  bool get isPending => status == 'pending';
  bool get isRejected => status == 'rejected';
  bool get isApproved => status == 'approved';

  String get label {
    return switch (status) {
      'pending' => 'На рассмотрении',
      'approved' => 'Одобрена',
      'rejected' => 'Отклонена',
      _ => 'Неизвестный статус',
    };
  }

  factory MasterApplicationStatus.fromJson(Map<String, dynamic> json) {
    return MasterApplicationStatus(
      status: json['status'] as String? ?? '',
      rejectionReason: json['rejectionReason'] as String?,
    );
  }
}

class MasterProfile {
  const MasterProfile({
    required this.studioTitle,
    required this.portfolioUrl,
    required this.portfolioAssetIds,
  });

  final String studioTitle;
  final String portfolioUrl;
  final List<String> portfolioAssetIds;

  factory MasterProfile.fromJson(Map<String, dynamic> json) {
    return MasterProfile(
      studioTitle: json['studioTitle'] as String? ?? '',
      portfolioUrl: json['portfolioUrl'] as String? ?? '',
      portfolioAssetIds:
          (json['portfolioAssetIds'] as List<dynamic>? ?? const [])
              .map((item) => item as String)
              .toList(growable: false),
    );
  }
}

class PublicUserProfile {
  const PublicUserProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.cityName,
    required this.about,
    required this.avatarUrl,
    required this.interests,
    required this.isMaster,
    required this.contacts,
    required this.hasMutualInterest,
    required this.masterProfile,
  });

  final String id;
  final String name;
  final int? age;
  final String cityName;
  final String about;
  final String avatarUrl;
  final List<String> interests;
  final bool isMaster;
  final List<ProfileContact> contacts;
  final bool hasMutualInterest;
  final MasterProfile? masterProfile;

  String get title {
    if (age == null || age! <= 0) {
      return name;
    }
    return '$name, $age';
  }

  factory PublicUserProfile.fromJson(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>?;
    return PublicUserProfile(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      age: json['age'] as int?,
      cityName: city?['name'] as String? ?? '',
      about: json['about'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      interests: (json['interests'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(growable: false),
      isMaster: json['isMaster'] as bool? ?? false,
      contacts: (json['contacts'] as List<dynamic>? ?? const [])
          .map((item) => ProfileContact.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      hasMutualInterest: json['hasMutualInterest'] as bool? ?? false,
      masterProfile: json['masterProfile'] is Map<String, dynamic>
          ? MasterProfile.fromJson(
              json['masterProfile'] as Map<String, dynamic>,
            )
          : null,
    );
  }
}

class MediaAsset {
  const MediaAsset({
    required this.id,
    required this.purpose,
    required this.url,
    required this.contentType,
    required this.size,
    required this.ownerUserId,
  });

  final String id;
  final String purpose;
  final String url;
  final String contentType;
  final int size;
  final String ownerUserId;

  factory MediaAsset.fromJson(Map<String, dynamic> json) {
    return MediaAsset(
      id: json['id'] as String? ?? '',
      purpose: json['purpose'] as String? ?? '',
      url: json['url'] as String? ?? '',
      contentType: json['contentType'] as String? ?? '',
      size: json['size'] as int? ?? 0,
      ownerUserId: json['ownerUserId'] as String? ?? '',
    );
  }
}

class MasterApplication {
  const MasterApplication({
    required this.userId,
    required this.userEmail,
    required this.userName,
    required this.status,
    required this.description,
    required this.portfolioUrl,
    required this.portfolioAssetIds,
    required this.createdAt,
    required this.reviewedAt,
    required this.rejectionReason,
  });

  final String userId;
  final String userEmail;
  final String userName;
  final String status;
  final String description;
  final String portfolioUrl;
  final List<String> portfolioAssetIds;
  final String? createdAt;
  final String? reviewedAt;
  final String? rejectionReason;

  MasterApplicationStatus get statusInfo {
    return MasterApplicationStatus(
      status: status,
      rejectionReason: rejectionReason,
    );
  }

  factory MasterApplication.fromJson(Map<String, dynamic> json) {
    return MasterApplication(
      userId: json['userId'] as String? ?? '',
      userEmail: json['userEmail'] as String? ?? '',
      userName: json['userName'] as String? ?? '',
      status: json['status'] as String? ?? '',
      description: json['description'] as String? ?? '',
      portfolioUrl: json['portfolioUrl'] as String? ?? '',
      portfolioAssetIds:
          (json['portfolioAssetIds'] as List<dynamic>? ?? const [])
              .map((item) => item as String)
              .toList(growable: false),
      createdAt: json['createdAt'] as String?,
      reviewedAt: json['reviewedAt'] as String?,
      rejectionReason: json['rejectionReason'] as String?,
    );
  }
}

class MasterEvent {
  const MasterEvent({
    required this.id,
    required this.status,
    required this.title,
    required this.description,
    required this.startAt,
    required this.address,
    required this.cityName,
    required this.categorySlug,
    required this.imageUrls,
    required this.ticketUrl,
    required this.priceType,
    required this.priceAmount,
    required this.isPushkinCard,
    required this.isOnline,
    required this.rejectionReason,
  });

  final String id;
  final String status;
  final String title;
  final String description;
  final String startAt;
  final String address;
  final String cityName;
  final String categorySlug;
  final List<String> imageUrls;
  final String ticketUrl;
  final String priceType;
  final Object? priceAmount;
  final bool isPushkinCard;
  final bool isOnline;
  final String? rejectionReason;

  String get statusLabel {
    return switch (status) {
      'pending' => 'На модерации',
      'approved' => 'Опубликовано',
      'rejected' => 'Отклонено',
      _ => 'Черновик',
    };
  }

  factory MasterEvent.fromJson(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>?;
    return MasterEvent(
      id: json['id'] as String? ?? '',
      status: json['status'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      startAt: json['startAt'] as String? ?? '',
      address: json['address'] as String? ?? '',
      cityName: city?['name'] as String? ?? '',
      categorySlug: json['categorySlug'] as String? ?? '',
      imageUrls: (json['imageUrls'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(growable: false),
      ticketUrl: json['ticketUrl'] as String? ?? '',
      priceType: json['priceType'] as String? ?? 'free',
      priceAmount: json['priceAmount'],
      isPushkinCard: json['isPushkinCard'] as bool? ?? false,
      isOnline: json['isOnline'] as bool? ?? false,
      rejectionReason: json['rejectionReason'] as String?,
    );
  }
}

class MasterEventDraft {
  const MasterEventDraft({
    required this.title,
    required this.description,
    required this.startAt,
    required this.address,
    required this.cityId,
    required this.categorySlug,
    required this.tagIds,
    required this.imageAssetIds,
    required this.ticketUrl,
    required this.priceType,
    required this.priceAmount,
    required this.isPushkinCard,
    required this.isOnline,
  });

  final String title;
  final String description;
  final DateTime startAt;
  final String address;
  final String cityId;
  final String categorySlug;
  final List<String> tagIds;
  final List<String> imageAssetIds;
  final String ticketUrl;
  final String priceType;
  final int? priceAmount;
  final bool isPushkinCard;
  final bool isOnline;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'startAt': _toIso8601WithOffset(startAt),
      'address': address,
      'cityId': cityId,
      'categorySlug': categorySlug,
      'tagIds': tagIds,
      'imageAssetIds': imageAssetIds,
      'ticketUrl': ticketUrl,
      'priceType': priceType,
      'priceAmount': priceAmount,
      'isPushkinCard': isPushkinCard,
      'isOnline': isOnline,
    };
  }
}

String _mediaUrlFromAssetId(String assetId) {
  return '/api/v1/media/assets/$assetId/content';
}

String _toIso8601WithOffset(DateTime value) {
  final local = value.isUtc ? value.toLocal() : value;
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final absolute = offset.abs();
  final hours = absolute.inHours.toString().padLeft(2, '0');
  final minutes = (absolute.inMinutes % 60).toString().padLeft(2, '0');
  return '${local.toIso8601String()}$sign$hours:$minutes';
}
