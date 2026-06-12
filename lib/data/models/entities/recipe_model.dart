import 'package:aove360/utils/localized_text.dart';

class RecipeModel {
  const RecipeModel({
    required this.id,
    required this.createdAt,
    required this.title,
    required this.description,
    required this.oilRecommendation,
    required this.ingredients,
    required this.preparation,
    required this.imageUrl,
    this.titleEn,
    this.descriptionEn,
    this.ingredientsEn,
    this.preparationEn,
  });

  final String id;
  final DateTime createdAt;
  final String title;
  final String? titleEn;
  final String description;
  final String? descriptionEn;
  final String oilRecommendation;
  final String ingredients;
  final String? ingredientsEn;
  final String preparation;
  final String? preparationEn;
  final String imageUrl;

  String localizedTitle(bool isEnglish) {
    return LocalizedText.choose(
      spanish: title,
      english: titleEn,
      isEnglish: isEnglish,
    );
  }

  String localizedDescription(bool isEnglish) {
    return LocalizedText.choose(
      spanish: description,
      english: descriptionEn,
      isEnglish: isEnglish,
    );
  }

  String localizedOilRecommendation(bool isEnglish) {
    return oilRecommendation;
  }

  String localizedIngredients(bool isEnglish) {
    return LocalizedText.choose(
      spanish: ingredients,
      english: ingredientsEn,
      isEnglish: isEnglish,
    );
  }

  String localizedPreparation(bool isEnglish) {
    return LocalizedText.choose(
      spanish: preparation,
      english: preparationEn,
      isEnglish: isEnglish,
    );
  }

  RecipeModel copyWith({
    String? id,
    DateTime? createdAt,
    String? title,
    String? titleEn,
    String? description,
    String? descriptionEn,
    String? oilRecommendation,
    String? ingredients,
    String? ingredientsEn,
    String? preparation,
    String? preparationEn,
    String? imageUrl,
  }) {
    return RecipeModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      description: description ?? this.description,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      oilRecommendation: oilRecommendation ?? this.oilRecommendation,
      ingredients: ingredients ?? this.ingredients,
      ingredientsEn: ingredientsEn ?? this.ingredientsEn,
      preparation: preparation ?? this.preparation,
      preparationEn: preparationEn ?? this.preparationEn,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    return RecipeModel(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      title: json['title'] as String,
      titleEn: json['title_en'] as String?,
      description: json['description'] as String,
      descriptionEn: json['description_en'] as String?,
      oilRecommendation: json['oil_recommendation'] as String,
      ingredients: json['ingredients'] as String,
      ingredientsEn: json['ingredients_en'] as String?,
      preparation: json['preparation'] as String,
      preparationEn: json['preparation_en'] as String?,
      imageUrl: json['image_url'] as String,
    );
  }
}
