import 'package:intl/intl.dart';

import '../../features/home/domain/models/event_item.dart';

/// Maps backend event JSON into UI [EventItem] models.
class EventMapper {
  const EventMapper._();

  static final _dateFormat = DateFormat('d MMMM, HH:mm', 'ru');

  static EventItem fromCard(
    Map<String, dynamic> json, {
    bool isFeatured = false,
  }) {
    final city = json['city'] as Map<String, dynamic>? ?? const {};
    final category = json['category'] as Map<String, dynamic>? ?? const {};
    final tags = (json['tags'] as List<dynamic>? ?? const [])
        .map((item) => (item as Map<String, dynamic>)['name'] as String? ?? '')
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    final companionsCount = json['companionsCount'] as int? ?? 0;
    final startAt = DateTime.tryParse(
      json['startAt'] as String? ?? '',
    )?.toLocal();

    return EventItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: category['name'] as String? ?? '',
      schedule: startAt == null ? '' : _dateFormat.format(startAt),
      location: city['name'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      primaryActionLabel: 'Хочу пойти',
      secondaryActionLabel: 'Найти компанию',
      matchText: companionsCount > 0 ? '$companionsCount хотят пойти' : null,
      likesText: json['isLookingForCompany'] == true
          ? 'Вы ищете компанию'
          : null,
      isFeatured: isFeatured,
      description: null,
      priceLabel: _formatPrice(json['price'] as Map<String, dynamic>?),
      tags: tags,
      isFavorite: json['isFavorite'] as bool? ?? false,
      isLookingForCompany: json['isLookingForCompany'] as bool? ?? false,
      articlePath: json['articlePath'] as String?,
    );
  }

  static EventItem fromBanner(Map<String, dynamic> json) {
    return EventItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      schedule: 'Смотреть подборку',
      location: '',
      imageUrl: json['imageUrl'] as String? ?? '',
      primaryActionLabel: 'Открыть',
      secondaryActionLabel: '',
      isFeatured: true,
      tags: const [],
      articlePath: json['articlePath'] as String?,
    );
  }

  static EventItem fromDetail(Map<String, dynamic> json) {
    final card = fromCard(json);
    return EventItem(
      id: card.id,
      title: card.title,
      subtitle: card.subtitle,
      schedule: card.schedule,
      location: json['address'] as String? ?? card.location,
      imageUrl:
          (json['images'] as List<dynamic>? ?? const [])
              .cast<String>()
              .firstOrNull ??
          card.imageUrl,
      primaryActionLabel: card.primaryActionLabel,
      secondaryActionLabel: card.secondaryActionLabel,
      matchText: card.matchText,
      likesText: card.likesText,
      isFeatured: card.isFeatured,
      description: json['description'] as String? ?? '',
      priceLabel: _formatPrice(json['price'] as Map<String, dynamic>?),
      tags: card.tags,
      isFavorite: json['isFavorite'] as bool? ?? false,
      isLookingForCompany: json['isLookingForCompany'] as bool? ?? false,
      ticketUrl: json['ticketUrl'] as String?,
      articlePath: json['articlePath'] as String?,
    );
  }

  static String? _formatPrice(Map<String, dynamic>? price) {
    if (price == null) {
      return null;
    }

    final type = price['type'] as String? ?? '';
    if (type == 'free') {
      return 'Бесплатно';
    }

    final amount = price['amountFrom'];
    if (amount == null) {
      return null;
    }

    final currency = price['currency'] as String? ?? 'RUB';
    final symbol = currency == 'RUB' ? '₽' : currency;
    return 'от $amount $symbol';
  }
}

extension<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
