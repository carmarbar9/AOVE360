import 'package:aove360/data/models/entities/product_variety_model.dart';
import 'package:aove360/utils/localized_text.dart';

class ProductModel {
  const ProductModel({
    required this.id,
    required this.createdAt,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.type,
    required this.available,
    required this.isConfigurable,
    required this.configurationSlots,
    required this.varieties,
    this.descriptionEn,
    this.typeEn,
  });

  final String id;
  final DateTime createdAt;
  final String name;
  final String description;
  final String? descriptionEn;
  final double price;
  final String imageUrl;
  final String type;
  final String? typeEn;
  final bool available;
  final bool isConfigurable;
  final int? configurationSlots;
  final List<ProductVarietyModel> varieties;

  List<ProductVarietyModel> get availableVarieties {
    return varieties
        .where((variety) => variety.available)
        .toList(growable: false);
  }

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

  String localizedType(bool isEnglish) {
    return LocalizedText.choose(
      spanish: type,
      english: typeEn,
      isEnglish: isEnglish,
    );
  }

  ProductModel copyWith({
    String? id,
    DateTime? createdAt,
    String? name,
    String? description,
    String? descriptionEn,
    double? price,
    String? imageUrl,
    String? type,
    String? typeEn,
    bool? available,
    bool? isConfigurable,
    int? configurationSlots,
    List<ProductVarietyModel>? varieties,
  }) {
    return ProductModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      name: name ?? this.name,
      description: description ?? this.description,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      type: type ?? this.type,
      typeEn: typeEn ?? this.typeEn,
      available: available ?? this.available,
      isConfigurable: isConfigurable ?? this.isConfigurable,
      configurationSlots: configurationSlots ?? this.configurationSlots,
      varieties: varieties ?? this.varieties,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      name: json['name'] as String,
      description: json['description'] as String,
      descriptionEn: json['description_en'] as String?,
      price: _asDouble(json['price']),
      imageUrl: json['image_url'] as String,
      type: json['type'] as String,
      typeEn: json['type_en'] as String?,
      available: json['available'] as bool? ?? true,
      isConfigurable: json['is_configurable'] as bool? ?? false,
      configurationSlots: _asNullableInt(json['configuration_slots']),
      varieties: _parseVarieties(json['product_varieties']),
    );
  }

  static List<ProductVarietyModel> _parseVarieties(Object? value) {
    if (value is! List) return const [];

    final varieties =
        value
            .whereType<Map<String, dynamic>>()
            .map(ProductVarietyModel.fromJson)
            .toList()
          ..sort((a, b) {
            final orderComparison = a.sortOrder.compareTo(b.sortOrder);
            if (orderComparison != 0) return orderComparison;

            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });

    return List.unmodifiable(varieties);
  }

  static double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  static int? _asNullableInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
