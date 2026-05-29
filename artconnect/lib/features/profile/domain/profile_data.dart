class ProfileData {
  const ProfileData({
    required this.name,
    required this.about,
    required this.tagline,
    required this.avatarUrl,
    required this.interests,
    required this.contacts,
    required this.settings,
    required this.studio,
  });

  final String name;
  final String about;
  final String tagline;
  final String avatarUrl;
  final List<String> interests;
  final List<ProfileContact> contacts;
  final List<ProfileMenuItem> settings;
  final ProfileStudio studio;

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      name: json['name'] as String? ?? '',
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
      studio: ProfileStudio.fromJson(
        json['studio'] as Map<String, dynamic>? ?? const {},
      ),
    );
  }
}

class ProfileContact {
  const ProfileContact({
    required this.label,
    required this.url,
    required this.icon,
  });

  final String label;
  final String url;
  final String icon;

  factory ProfileContact.fromJson(Map<String, dynamic> json) {
    return ProfileContact(
      label: json['label'] as String? ?? '',
      url: json['url'] as String? ?? '',
      icon: json['icon'] as String? ?? 'link',
    );
  }
}

class ProfileMenuItem {
  const ProfileMenuItem({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  factory ProfileMenuItem.fromJson(Map<String, dynamic> json) {
    return ProfileMenuItem(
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

  factory ProfileStudio.fromJson(Map<String, dynamic> json) {
    return ProfileStudio(
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      ctaLabel: json['ctaLabel'] as String? ?? '',
      imageUrls: (json['imageUrls'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(growable: false),
    );
  }
}
