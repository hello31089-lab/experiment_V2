class EventItem {
  const EventItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.schedule,
    required this.location,
    required this.imageUrl,
    required this.primaryActionLabel,
    required this.secondaryActionLabel,
    this.matchText,
    this.likesText,
    this.isFeatured = false,
    this.description,
    this.priceLabel,
    this.tags = const [],
    this.isFavorite = false,
    this.isLookingForCompany = false,
    this.ticketUrl,
    this.articlePath,
  });

  final String id;
  final String title;
  final String subtitle;
  final String schedule;
  final String location;
  final String imageUrl;
  final String primaryActionLabel;
  final String secondaryActionLabel;
  final String? matchText;
  final String? likesText;
  final bool isFeatured;
  final String? description;
  final String? priceLabel;
  final List<String> tags;
  final bool isFavorite;
  final bool isLookingForCompany;
  final String? ticketUrl;
  final String? articlePath;

  String get heroTag => 'event-image-$id';
}
