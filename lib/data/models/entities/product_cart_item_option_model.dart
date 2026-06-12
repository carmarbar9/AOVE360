class ProductCartItemOptionModel {
  const ProductCartItemOptionModel({
    required this.id,
    required this.productCartItemId,
    required this.varietyId,
    required this.varietyName,
    required this.quantity,
  });

  final String id;
  final String productCartItemId;
  final String? varietyId;
  final String varietyName;
  final int quantity;

  String localizedVarietyName(bool isEnglish) {
    return varietyName;
  }

  factory ProductCartItemOptionModel.fromJson(Map<String, dynamic> json) {
    final variety = json['product_varieties'];

    return ProductCartItemOptionModel(
      id: json['id'] as String,
      productCartItemId: json['product_cart_item_id'] as String,
      varietyId: json['variety_id'] as String?,
      varietyName:
          json['variety_name'] as String? ??
          (variety is Map<String, dynamic>
              ? variety['name'] as String?
              : null) ??
          '',
      quantity: _asInt(json['quantity'], fallback: 1),
    );
  }

  static int _asInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
