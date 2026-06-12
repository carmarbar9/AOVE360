import 'package:aove360/data/models/entities/experience_date_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';

class ExperienceCartItemModel {
  const ExperienceCartItemModel({
    required this.id,
    required this.userId,
    required this.experienceDateId,
    required this.peopleCount,
    required this.createdAt,
    required this.updatedAt,
    required this.experienceDate,
    required this.experience,
  });

  final String id;
  final String userId;
  final String experienceDateId;
  final int peopleCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ExperienceDateModel experienceDate;
  final ExperienceModel experience;

  double get subtotal => experience.price * peopleCount;

  factory ExperienceCartItemModel.fromJson(Map<String, dynamic> json) {
    final dateJson = json['experience_dates'] as Map<String, dynamic>;
    final experienceJson = dateJson['experiences'] as Map<String, dynamic>;

    return ExperienceCartItemModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      experienceDateId: json['experience_date_id'] as String,
      peopleCount: _asInt(json['people_count'], fallback: 1),
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      updatedAt: DateTime.parse(json['updated_at'] as String).toLocal(),
      experienceDate: ExperienceDateModel.fromJson(dateJson),
      experience: ExperienceModel.fromJson(experienceJson),
    );
  }

  static int _asInt(Object? value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
