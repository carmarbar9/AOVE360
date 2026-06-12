class ProductVarietyModel {
  const ProductVarietyModel({
    required this.id,
    required this.productId,
    required this.createdAt,
    required this.name,
    required this.available,
    required this.sortOrder,
  });

  final String id;
  final String productId;
  final DateTime createdAt;
  final String name;
  final bool available;
  final int sortOrder;

  String localizedName(bool isEnglish) {
    return name;
  }

  factory ProductVarietyModel.fromJson(Map<String, dynamic> json) {
    return ProductVarietyModel(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      name: json['name'] as String,
      available: json['available'] as bool? ?? true,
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
