class TogetherDashboard {
  const TogetherDashboard({
    required this.candidates,
    required this.likes,
    required this.going,
    required this.favorites,
  });

  final List<TogetherCandidate> candidates;
  final List<TogetherCandidate> likes;
  final List<TogetherEvent> going;
  final List<TogetherEvent> favorites;

  factory TogetherDashboard.fromJson(Map<String, dynamic> json) {
    return TogetherDashboard(
      candidates: _parseCandidates(json['candidates']),
      likes: _parseCandidates(json['likes']),
      going: _parseEvents(json['going']),
      favorites: _parseEvents(json['favorites']),
    );
  }

  static List<TogetherCandidate> _parseCandidates(Object? raw) {
    final list = raw as List<dynamic>? ?? const [];
    return list
        .map((item) => TogetherCandidate.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  static List<TogetherEvent> _parseEvents(Object? raw) {
    final list = raw as List<dynamic>? ?? const [];
    return list
        .map((item) => TogetherEvent.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }
}

class TogetherCandidate {
  const TogetherCandidate({
    required this.id,
    required this.userId,
    required this.name,
    required this.age,
    required this.city,
    required this.bio,
    required this.imageUrl,
    required this.eventTitle,
    required this.tags,
    required this.statusLabel,
    required this.highlightColorHex,
    required this.isOnline,
  });

  final String id;
  final String userId;
  final String name;
  final int age;
  final String city;
  final String bio;
  final String imageUrl;
  final String eventTitle;
  final List<String> tags;
  final String statusLabel;
  final String highlightColorHex;
  final bool isOnline;

  factory TogetherCandidate.fromJson(Map<String, dynamic> json) {
    return TogetherCandidate(
      id: json['id'] as String? ?? '',
      userId: json['userId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      age: json['age'] as int? ?? 0,
      city: json['city'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      eventTitle: json['eventTitle'] as String? ?? '',
      statusLabel: json['statusLabel'] as String? ?? '',
      highlightColorHex: json['highlightColor'] as String? ?? '#FF6A55',
      isOnline: json['isOnline'] as bool? ?? false,
      tags: (json['tags'] as List<dynamic>? ?? const [])
          .map((item) => item as String)
          .toList(growable: false),
    );
  }
}

class TogetherEvent {
  const TogetherEvent({
    required this.id,
    required this.title,
    required this.dateLabel,
    required this.location,
    required this.imageUrl,
    required this.chipLabel,
    required this.chipColorHex,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
    required this.lookingForCompany,
  });

  final String id;
  final String title;
  final String dateLabel;
  final String location;
  final String imageUrl;
  final String chipLabel;
  final String chipColorHex;
  final String primaryActionLabel;
  final String secondaryActionLabel;
  final bool lookingForCompany;

  factory TogetherEvent.fromJson(Map<String, dynamic> json) {
    return TogetherEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      dateLabel: json['dateLabel'] as String? ?? '',
      location: json['location'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      chipLabel: json['chipLabel'] as String? ?? '',
      chipColorHex: json['chipColor'] as String? ?? '#E9F7D7',
      primaryActionLabel:
          json['primaryActionLabel'] as String? ?? 'Смотреть анкеты',
      secondaryActionLabel:
          json['secondaryActionLabel'] as String? ?? 'Больше не ищу компанию',
      lookingForCompany: json['lookingForCompany'] as bool? ?? true,
    );
  }
}
