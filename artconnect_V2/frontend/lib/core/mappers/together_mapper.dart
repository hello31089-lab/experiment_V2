import '../../features/together/domain/together_dashboard.dart';

/// Maps Together API payloads into UI models.
class TogetherMapper {
  const TogetherMapper._();

  static TogetherCandidate candidateFromCard(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>? ?? const {};
    final event = json['event'] as Map<String, dynamic>? ?? const {};
    final city = user['city'] as Map<String, dynamic>?;
    final interests = (user['interests'] as List<dynamic>? ?? const [])
        .map((item) => (item as Map<String, dynamic>)['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    final viewerState =
        json['viewerState'] as Map<String, dynamic>? ?? const {};

    final statusLabel = viewerState['hasMutualInterest'] == true
        ? 'Взаимный интерес'
        : viewerState['hasLiked'] == true
        ? 'Вы отметили интерес'
        : 'Новая анкета';

    return TogetherCandidate(
      id: json['cardId'] as String? ?? json['likeId'] as String? ?? '',
      userId: user['id'] as String? ?? '',
      name: user['name'] as String? ?? '',
      age: user['age'] as int? ?? 0,
      city: city?['name'] as String? ?? '',
      bio: user['about'] as String? ?? '',
      imageUrl:
          user['avatarUrl'] as String? ??
          user['photoUrl'] as String? ??
          user['imageUrl'] as String? ??
          '',
      eventTitle: event['title'] as String? ?? '',
      tags: interests,
      statusLabel: statusLabel,
      highlightColorHex: '#DDF6DA',
      isOnline: false,
    );
  }

  static TogetherEvent eventFromCard(Map<String, dynamic> json) {
    final city = json['city'] as Map<String, dynamic>? ?? const {};
    final startAt = DateTime.tryParse(
      json['startAt'] as String? ?? '',
    )?.toLocal();
    final dateLabel = startAt == null
        ? ''
        : '${startAt.day.toString().padLeft(2, '0')}.${startAt.month.toString().padLeft(2, '0')} '
              '${startAt.hour.toString().padLeft(2, '0')}:${startAt.minute.toString().padLeft(2, '0')}';

    return TogetherEvent(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      dateLabel: dateLabel,
      location: city['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      chipLabel: json['isLookingForCompany'] == true
          ? 'Ищу компанию'
          : 'Событие',
      chipColorHex: json['isLookingForCompany'] == true ? '#E9F7D7' : '#FFF1C9',
      primaryActionLabel: 'Смотреть анкеты',
      secondaryActionLabel: 'Больше не ищу компанию',
      lookingForCompany: json['isLookingForCompany'] as bool? ?? false,
    );
  }
}
