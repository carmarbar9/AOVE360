import 'package:aove360/utils/localized_text.dart';

class AwardModel {
  const AwardModel({
    required this.id,
    required this.createdAt,
    required this.title,
    required this.description,
    required this.awardImage,
    required this.productImage,
    this.descriptionEn,
    this.year,
  });

  final String id;
  final DateTime createdAt;
  final String title;
  final String description;
  final String? descriptionEn;
  final String awardImage;
  final String productImage;
  final int? year;

  String localizedTitle(bool isEnglish) {
    return title;
  }

  String localizedDescription(bool isEnglish) {
    return LocalizedText.choose(
      spanish: description,
      english: descriptionEn,
      isEnglish: isEnglish,
    );
  }

  AwardModel copyWith({
    String? id,
    DateTime? createdAt,
    String? title,
    String? description,
    String? descriptionEn,
    String? awardImage,
    String? productImage,
    int? year,
    bool clearYear = false,
  }) {
    return AwardModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      title: title ?? this.title,
      description: description ?? this.description,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      awardImage: awardImage ?? this.awardImage,
      productImage: productImage ?? this.productImage,
      year: clearYear ? null : year ?? this.year,
    );
  }

  factory AwardModel.fromJson(Map<String, dynamic> json) {
    return AwardModel(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      title: json['title'] as String,
      description: json['description'] as String,
      descriptionEn: json['description_en'] as String?,
      awardImage: json['award_image'] as String,
      productImage: json['product_image'] as String,
      year: _asIntOrNull(json['year']),
    );
  }

  static int? _asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
