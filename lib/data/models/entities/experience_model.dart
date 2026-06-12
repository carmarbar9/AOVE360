import 'package:aove360/data/models/entities/experience_date_model.dart';
import 'package:aove360/data/models/entities/experience_media_model.dart';
import 'package:aove360/utils/localized_text.dart';

class ExperienceModel {
  const ExperienceModel({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.location,
    required this.minPeople,
    required this.maxPeople,
    required this.durationMinutes,
    required this.media,
    required this.dates,
    this.descriptionEn,
  });

  final String id;
  final DateTime createdAt;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String location;
  final String? descriptionEn;
  final int minPeople;
  final int maxPeople;
  final int durationMinutes;
  final List<ExperienceMediaModel> media;
  final List<ExperienceDateModel> dates;

  String get displayTitle => 'Visita Guiada $name';

  String localizedName(bool isEnglish) {
    return name;
  }

  String localizedDescription(bool isEnglish) {
    return LocalizedText.choose(
      spanish: description,
      english: descriptionEn,
      isEnglish: isEnglish,
    );
  }

  String localizedDisplayTitle(bool isEnglish) {
    return isEnglish
        ? 'Guided Tour ${localizedName(true)}'
        : 'Visita Guiada ${localizedName(false)}';
  }

  List<String> get imageUrls {
    final urls = media
        .map((item) => item.url)
        .where((url) => url.trim().isNotEmpty)
        .toList(growable: false);

    if (urls.isNotEmpty) return urls;
    if (imageUrl.trim().isEmpty) return const [];

    return [imageUrl];
  }

  factory ExperienceModel.fromJson(Map<String, dynamic> json) {
    final createdAt = DateTime.parse(json['created_at'] as String);
    final id = json['id'] as String;
    final imageUrl = json['image_url'] as String? ?? '';
    final media = _parseMedia(json['experience_media']);

    return ExperienceModel(
      id: id,
      createdAt: createdAt,
      name: json['name'] as String,
      description: json['description'] as String,
      price: _asDouble(json['price']),
      imageUrl: imageUrl,
      location: json['location'] as String,
      descriptionEn: json['description_en'] as String?,
      minPeople: _asInt(json['min_people'], fallback: 5),
      maxPeople: _asInt(json['max_people'], fallback: 15),
      durationMinutes: _asInt(json['duration_minutes'], fallback: 60),
      media: media.isEmpty && imageUrl.trim().isNotEmpty
          ? [
              ExperienceMediaModel(
                id: 'legacy-image:$id',
                experienceId: id,
                createdAt: createdAt,
                url: imageUrl,
                sortOrder: 0,
              ),
            ]
          : media,
      dates: _parseDates(json['experience_dates']),
    );
  }

  static List<ExperienceMediaModel> _parseMedia(Object? value) {
    if (value is! List) return const [];

    final media =
        value
            .whereType<Map<String, dynamic>>()
            .map(ExperienceMediaModel.fromJson)
            .toList()
          ..sort((a, b) {
            final orderComparison = a.sortOrder.compareTo(b.sortOrder);
            if (orderComparison != 0) return orderComparison;

            return a.createdAt.compareTo(b.createdAt);
          });

    return List.unmodifiable(media);
  }

  static List<ExperienceDateModel> _parseDates(Object? value) {
    if (value is! List) return const [];

    final dates =
        value
            .whereType<Map<String, dynamic>>()
            .map(ExperienceDateModel.fromJson)
            .toList()
          ..sort((a, b) => a.dateTime.compareTo(b.dateTime));

    return List.unmodifiable(dates);
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int _asInt(Object? value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
