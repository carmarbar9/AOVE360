class ExperienceMediaModel {
  const ExperienceMediaModel({
    required this.id,
    required this.experienceId,
    required this.createdAt,
    required this.url,
    required this.sortOrder,
  });

  final String id;
  final String experienceId;
  final DateTime createdAt;
  final String url;
  final int sortOrder;

  factory ExperienceMediaModel.fromJson(Map<String, dynamic> json) {
    return ExperienceMediaModel(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      url: json['url'] as String,
      sortOrder: _asInt(json['sort_order']),
    );
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
