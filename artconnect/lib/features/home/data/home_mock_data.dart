import '../domain/models/event_item.dart';

class HomeCity {
  const HomeCity({
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  final String name;
  final double latitude;
  final double longitude;
}

class HomeMockData {
  const HomeMockData._();

  static const cities = [
    HomeCity(
      name: '\u041c\u043e\u0441\u043a\u0432\u0430',
      latitude: 55.7558,
      longitude: 37.6173,
    ),
    HomeCity(
      name:
          '\u0421\u0430\u043d\u043a\u0442-\u041f\u0435\u0442\u0435\u0440\u0431\u0443\u0440\u0433',
      latitude: 59.9343,
      longitude: 30.3351,
    ),
    HomeCity(
      name: '\u041a\u0430\u0437\u0430\u043d\u044c',
      latitude: 55.7961,
      longitude: 49.1064,
    ),
    HomeCity(
      name:
          '\u0415\u043a\u0430\u0442\u0435\u0440\u0438\u043d\u0431\u0443\u0440\u0433',
      latitude: 56.8389,
      longitude: 60.6057,
    ),
    HomeCity(
      name:
          '\u041d\u043e\u0432\u043e\u0441\u0438\u0431\u0438\u0440\u0441\u043a',
      latitude: 55.0084,
      longitude: 82.9357,
    ),
    HomeCity(
      name:
          '\u041d\u0438\u0436\u043d\u0438\u0439 \u041d\u043e\u0432\u0433\u043e\u0440\u043e\u0434',
      latitude: 56.3269,
      longitude: 44.0059,
    ),
    HomeCity(
      name: '\u0421\u043e\u0447\u0438',
      latitude: 43.5855,
      longitude: 39.7231,
    ),
    HomeCity(
      name:
          '\u0412\u043b\u0430\u0434\u0438\u0432\u043e\u0441\u0442\u043e\u043a',
      latitude: 43.1155,
      longitude: 131.8855,
    ),
  ];

  static const featuredEvents = [
    EventItem(
      id: 'featured-april',
      title: 'Пушные\nвыставки апреля',
      subtitle:
          '\u0422\u043e\u043f \u0441\u043e\u0431\u044b\u0442\u0438\u044f '
          '\u043c\u0435\u0441\u044f\u0446\u0430',
      schedule:
          '\u0421\u043c\u043e\u0442\u0440\u0435\u0442\u044c '
          '\u043f\u043e\u0434\u0431\u043e\u0440\u043a\u0443',
      location: '\u041c\u043e\u0441\u043a\u0432\u0430',
      imageUrl:
          'https://images.unsplash.com/photo-1541961017774-22349e4a1262?auto=format&fit=crop&w=1200&q=80',
      primaryActionLabel:
          '\u0421\u043c\u043e\u0442\u0440\u0435\u0442\u044c '
          '\u043f\u043e\u0434\u0431\u043e\u0440\u043a\u0443',
      secondaryActionLabel: '',
      isFeatured: true,
      description:
          '\u0418\u0434\u0435\u0438 \u0434\u043b\u044f \u043f\u0435\u0440\u0432\u043e\u0433\u043e '
          '\u043a\u0443\u043b\u044c\u0442\u0443\u0440\u043d\u043e\u0433\u043e '
          '\u0432\u044b\u0445\u043e\u0434\u0430 \u044d\u0442\u043e\u0439 '
          '\u0432\u0435\u0441\u043d\u043e\u0439',
      tags: [
        '\u0418\u0441\u043a\u0443\u0441\u0441\u0442\u0432\u043e',
        '\u041d\u043e\u0432\u044b\u0435 \u043c\u0435\u0441\u0442\u0430',
        '\u0412\u0435\u0447\u0435\u0440 \u0432 \u0433\u043e\u0440\u043e\u0434\u0435',
      ],
    ),
    EventItem(
      id: 'featured-evening',
      title:
          '\u0412\u0435\u0447\u0435\u0440\u043d\u0438\u0435\n'
          '\u043c\u0430\u0440\u0448\u0440\u0443\u0442\u044b \u043f\u043e '
          '\u0430\u0440\u0442\u0443',
      subtitle:
          '\u0414\u043b\u044f \u0442\u0435\u0445, \u043a\u0442\u043e '
          '\u043b\u044e\u0431\u0438\u0442 \u0441\u043f\u043e\u043a\u043e\u0439\u043d\u044b\u0439 '
          '\u0442\u0435\u043c\u043f',
      schedule:
          '\u041e\u0442\u043a\u0440\u044b\u0442\u044c '
          '\u043c\u0430\u0440\u0448\u0440\u0443\u0442',
      location:
          '\u0421\u0430\u043d\u043a\u0442-\u041f\u0435\u0442\u0435\u0440\u0431\u0443\u0440\u0433',
      imageUrl:
          'https://images.unsplash.com/photo-1518998053901-5348d3961a04?auto=format&fit=crop&w=1200&q=80',
      primaryActionLabel:
          '\u041e\u0442\u043a\u0440\u044b\u0442\u044c '
          '\u043c\u0430\u0440\u0448\u0440\u0443\u0442',
      secondaryActionLabel: '',
      isFeatured: true,
      description:
          '\u041f\u043e\u0434\u0431\u043e\u0440\u043a\u0430 '
          '\u0433\u0430\u043b\u0435\u0440\u0435\u0439, \u043c\u0443\u0437\u0435\u0435\u0432 '
          '\u0438 \u043d\u0435\u0431\u043e\u043b\u044c\u0448\u0438\u0445 '
          '\u043f\u0440\u043e\u0441\u0442\u0440\u0430\u043d\u0441\u0442\u0432 '
          '\u0434\u043b\u044f \u043d\u0435\u0442\u043e\u0440\u043e\u043f\u043b\u0438\u0432\u043e\u0433\u043e '
          '\u043a\u0443\u043b\u044c\u0442\u0443\u0440\u043d\u043e\u0433\u043e '
          '\u0432\u0435\u0447\u0435\u0440\u0430.',
      tags: [
        '\u0413\u0430\u043b\u0435\u0440\u0435\u0438',
        '\u041c\u0443\u0437\u0435\u0438',
        '\u0412\u0435\u0447\u0435\u0440 \u0432 \u0433\u043e\u0440\u043e\u0434\u0435',
      ],
    ),
    EventItem(
      id: 'featured-ballet',
      title:
          '\u0411\u0430\u043b\u0435\u0442 \u0438\n'
          '\u0441\u0446\u0435\u043d\u0438\u0447\u0435\u0441\u043a\u0430\u044f '
          '\u043a\u043b\u0430\u0441\u0441\u0438\u043a\u0430',
      subtitle:
          '\u041f\u0440\u0435\u043c\u044c\u0435\u0440\u044b, '
          '\u0432\u0435\u0447\u0435\u0440\u043d\u0438\u0435 \u043f\u043e\u043a\u0430\u0437\u044b '
          '\u0438 \u043a\u0430\u043c\u0435\u0440\u043d\u044b\u0435 \u0441\u0446\u0435\u043d\u044b',
      schedule:
          '\u0412\u044b\u0431\u0440\u0430\u0442\u044c '
          '\u0441\u043f\u0435\u043a\u0442\u0430\u043a\u043b\u044c',
      location: '\u041a\u0430\u0437\u0430\u043d\u044c',
      imageUrl:
          'https://images.unsplash.com/photo-1503095396549-807759245b35?auto=format&fit=crop&w=1200&q=80',
      primaryActionLabel:
          '\u0412\u044b\u0431\u0440\u0430\u0442\u044c '
          '\u0441\u043f\u0435\u043a\u0442\u0430\u043a\u043b\u044c',
      secondaryActionLabel: '',
      isFeatured: true,
      description:
          '\u041a\u0430\u0440\u0442\u0430 '
          '\u0431\u043b\u0438\u0436\u0430\u0439\u0448\u0438\u0445 '
          '\u0431\u0430\u043b\u0435\u0442\u043d\u044b\u0445 '
          '\u043f\u043e\u0441\u0442\u0430\u043d\u043e\u0432\u043e\u043a '
          '\u0438 \u0441\u043f\u0435\u043a\u0442\u0430\u043a\u043b\u0435\u0439 '
          '\u0434\u043b\u044f \u043b\u044e\u0431\u0438\u0442\u0435\u043b\u0435\u0439 '
          '\u043a\u043b\u0430\u0441\u0441\u0438\u043a\u0438.',
      tags: [
        '\u0411\u0430\u043b\u0435\u0442',
        '\u0421\u0446\u0435\u043d\u0430',
        '\u041a\u043b\u0430\u0441\u0441\u0438\u043a\u0430',
      ],
    ),
  ];

  static const events = [
    EventItem(
      id: 'swan-lake',
      title:
          '\u0411\u0430\u043b\u0435\u0442 \u00ab\u041b\u0435\u0431\u0435\u0434\u0438\u043d\u043e\u0435 '
          '\u043e\u0437\u0435\u0440\u043e\u00bb',
      subtitle: '\u0411\u0430\u043b\u0435\u0442',
      schedule:
          '\u0031\u0032 \u0430\u043f\u0440\u0435\u043b\u044f, '
          '\u0031\u0033\u002e\u0030\u0030',
      location:
          '\u0035 \u043a\u043e\u043d\u0446\u0435\u0440\u0442 '
          '\u0442\u0435\u0430\u0442\u0440',
      imageUrl:
          'https://images.unsplash.com/photo-1503095396549-807759245b35?auto=format&fit=crop&w=900&q=80',
      primaryActionLabel:
          '\u0425\u043e\u0447\u0443 \u043f\u043e\u0439\u0442\u0438',
      secondaryActionLabel:
          '\u041d\u0430\u0439\u0442\u0438 '
          '\u043a\u043e\u043c\u043f\u0430\u043d\u0438\u044e',
      matchText:
          '\u0031\u0032\u0035 \u0445\u043e\u0442\u044f\u0442 '
          '\u043f\u043e\u0439\u0442\u0438',
      likesText:
          '\u0034\u0035 \u0438\u0449\u0443\u0442 '
          '\u043a\u043e\u043c\u043f\u0430\u043d\u0438\u044e',
      description:
          '\u0412\u0435\u0447\u0435\u0440 '
          '\u043a\u043b\u0430\u0441\u0441\u0438\u0447\u0435\u0441\u043a\u043e\u0433\u043e '
          '\u0431\u0430\u043b\u0435\u0442\u0430 \u0441 \u0436\u0438\u0432\u044b\u043c '
          '\u043e\u0440\u043a\u0435\u0441\u0442\u0440\u043e\u043c, '
          '\u0431\u043e\u043b\u044c\u0448\u043e\u0439 \u0441\u0446\u0435\u043d\u043e\u0439 '
          '\u0438 \u043d\u0435\u0442\u043e\u0440\u043e\u043f\u043b\u0438\u0432\u043e\u0439 '
          '\u0430\u0442\u043c\u043e\u0441\u0444\u0435\u0440\u043e\u0439 \u0434\u043b\u044f '
          '\u0442\u0435\u0445, \u043a\u0442\u043e \u0445\u043e\u0447\u0435\u0442 '
          '\u043a\u0440\u0430\u0441\u0438\u0432\u044b\u0439 '
          '\u043a\u0443\u043b\u044c\u0442\u0443\u0440\u043d\u044b\u0439 '
          '\u0432\u044b\u0445\u043e\u0434.',
      priceLabel: '\u043e\u0442 \u0032\u00a0400 \u20bd',
      tags: [
        '\u0411\u0430\u043b\u0435\u0442',
        '\u041a\u043b\u0430\u0441\u0441\u0438\u043a\u0430',
        '\u0412\u0435\u0447\u0435\u0440 \u0432\u0434\u0432\u043e\u0435\u043c',
      ],
    ),
    EventItem(
      id: 'van-gogh',
      title:
          '\u0412\u044b\u0441\u0442\u0430\u0432\u043a\u0430 '
          '\u00ab\u0412\u0430\u043d \u0413\u043e\u0433, '
          '\u0416\u0438\u0432\u044b\u0435 \u043f\u043e\u043b\u043e\u0442\u043d\u0430\u00bb',
      subtitle: '\u0412\u044b\u0441\u0442\u0430\u0432\u043a\u0430',
      schedule:
          '\u0414\u043e \u0033\u0030 \u0430\u043f\u0440\u0435\u043b\u044f',
      location:
          '\u0410\u0440\u0442\u043f\u0440\u043e\u0441\u0442\u0440\u0430\u043d\u0441\u0442\u0432\u043e',
      imageUrl:
          'https://images.unsplash.com/photo-1577083552431-6e5fd01988f1?auto=format&fit=crop&w=900&q=80',
      primaryActionLabel:
          '\u0425\u043e\u0447\u0443 \u043f\u043e\u0439\u0442\u0438',
      secondaryActionLabel:
          '\u041d\u0430\u0439\u0442\u0438 '
          '\u043a\u043e\u043c\u043f\u0430\u043d\u0438\u044e',
      matchText:
          '\u0038\u0034 \u0445\u043e\u0442\u044f\u0442 '
          '\u043f\u043e\u0439\u0442\u0438',
      likesText:
          '\u0033\u0037 \u0438\u0449\u0443\u0442 '
          '\u043a\u043e\u043c\u043f\u0430\u043d\u0438\u044e',
      description:
          '\u0418\u043c\u043c\u0435\u0440\u0441\u0438\u0432\u043d\u0430\u044f '
          '\u0432\u044b\u0441\u0442\u0430\u0432\u043a\u0430 '
          '\u0441 \u043a\u0440\u0443\u043f\u043d\u044b\u043c\u0438 '
          '\u043f\u0440\u043e\u0435\u043a\u0446\u0438\u044f\u043c\u0438, '
          '\u0446\u0432\u0435\u0442\u043e\u043c \u0438 \u043c\u0443\u0437\u044b\u043a\u043e\u0439. '
          '\u0425\u043e\u0440\u043e\u0448\u0430 '
          '\u0434\u043b\u044f \u0441\u043f\u043e\u043a\u043e\u0439\u043d\u043e\u0439 '
          '\u043f\u0440\u043e\u0433\u0443\u043b\u043a\u0438 '
          '\u0438 \u0440\u0430\u0437\u0433\u043e\u0432\u043e\u0440\u0430 '
          '\u043f\u043e\u0441\u043b\u0435.',
      priceLabel: '\u043e\u0442 \u0031\u00a0200 \u20bd',
      tags: [
        '\u0412\u044b\u0441\u0442\u0430\u0432\u043a\u0430',
        '\u0418\u043c\u043c\u0435\u0440\u0441\u0438\u0432',
        '\u0410\u0440\u0442-\u043f\u0440\u043e\u0433\u0443\u043b\u043a\u0430',
      ],
    ),
  ];
}
