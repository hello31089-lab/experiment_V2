class CityItem {
  const CityItem({
    required this.id,
    required this.name,
    required this.region,
    this.isDefault = false,
    this.latitude,
    this.longitude,
  });

  final String id;
  final String name;
  final String region;
  final bool isDefault;
  final double? latitude;
  final double? longitude;

  factory CityItem.fromJson(Map<String, dynamic> json) {
    return CityItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      region: json['region'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }
}
