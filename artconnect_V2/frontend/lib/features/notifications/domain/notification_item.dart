class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.title,
    required this.text,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String text;
  final String status;
  final DateTime createdAt;

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      text: json['text'] as String? ?? '',
      status: json['status'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
