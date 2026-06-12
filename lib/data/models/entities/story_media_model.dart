enum StoryMediaType { image, video, unknown }

class StoryMediaModel {
  const StoryMediaModel({
    required this.id,
    required this.storyId,
    required this.url,
    required this.type,
    required this.order,
    required this.createdAt,
  });

  final String id;
  final String storyId;
  final String url;
  final StoryMediaType type;
  final int order;
  final DateTime createdAt;

  bool get isVideo => type == StoryMediaType.video;

  StoryMediaModel copyWith({
    String? id,
    String? storyId,
    String? url,
    StoryMediaType? type,
    int? order,
    DateTime? createdAt,
  }) {
    return StoryMediaModel(
      id: id ?? this.id,
      storyId: storyId ?? this.storyId,
      url: url ?? this.url,
      type: type ?? this.type,
      order: order ?? this.order,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String typeToJson(StoryMediaType type) {
    switch (type) {
      case StoryMediaType.image:
        return 'image';
      case StoryMediaType.video:
        return 'video';
      case StoryMediaType.unknown:
        return 'unknown';
    }
  }

  factory StoryMediaModel.fromJson(Map<String, dynamic> json) {
    return StoryMediaModel(
      id: json['id'] as String,
      storyId: json['story_id'] as String,
      url: json['url'] as String,
      type: _typeFromString(json['type'] as String?),
      order: _asInt(json['order']),
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  static StoryMediaType _typeFromString(String? value) {
    switch (value?.toLowerCase()) {
      case 'image':
      case 'imagen':
        return StoryMediaType.image;
      case 'video':
        return StoryMediaType.video;
      default:
        return StoryMediaType.unknown;
    }
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }
}
