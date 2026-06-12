import 'package:aove360/utils/experience_date_time.dart';

class ExperienceDateModel {
  const ExperienceDateModel({
    required this.id,
    required this.experienceId,
    required this.dateTime,
  });

  final String id;
  final String experienceId;
  final DateTime dateTime;

  factory ExperienceDateModel.fromJson(Map<String, dynamic> json) {
    return ExperienceDateModel(
      id: json['id'] as String,
      experienceId: json['experience_id'] as String,
      dateTime:
          ExperienceDateTime.parse(json['date_time']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
