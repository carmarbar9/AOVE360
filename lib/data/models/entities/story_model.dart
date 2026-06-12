import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/utils/localized_text.dart';

class StoryModel {
  const StoryModel({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    required this.media,
    this.contentEn,
  });

  final String id;
  final String content;
  final String? contentEn;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<StoryMediaModel> media;

  String localizedContent(bool isEnglish) {
    return LocalizedText.choose(
      spanish: content,
      english: contentEn,
      isEnglish: isEnglish,
    );
  }

  StoryModel copyWith({
    String? id,
    String? content,
    String? contentEn,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<StoryMediaModel>? media,
  }) {
    return StoryModel(
      id: id ?? this.id,
      content: content ?? this.content,
      contentEn: contentEn ?? this.contentEn,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      media: media ?? this.media,
    );
  }

  factory StoryModel.fromJson(
    Map<String, dynamic> json, {
    List<StoryMediaModel> media = const [],
  }) {
    return StoryModel(
      id: json['id'] as String,
      content: json['content'] as String,
      contentEn: json['content_en'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      media: media,
    );
  }
}
