import 'package:aove360/data/models/entities/product_cart_item_option_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';

class ProductCartItemModel {
  const ProductCartItemModel({
    required this.id,
    required this.createdAt,
    required this.userId,
    required this.product,
    required this.quantity,
    required this.options,
  });

  final String id;
  final DateTime createdAt;
  final String userId;
  final ProductModel product;
  final int quantity;
  final List<ProductCartItemOptionModel> options;

  double get totalPrice => product.price * quantity;

  String get configurationSummary {
    return localizedConfigurationSummary(false);
  }

  String localizedConfigurationSummary(bool isEnglish) {
    if (options.isEmpty) return '';

    return options
        .map(
          (option) =>
              '${option.quantity}x ${option.localizedVarietyName(isEnglish)}',
        )
        .join(', ');
  }

  ProductCartItemModel copyWith({
    String? id,
    DateTime? createdAt,
    String? userId,
    ProductModel? product,
    int? quantity,
    List<ProductCartItemOptionModel>? options,
  }) {
    return ProductCartItemModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      userId: userId ?? this.userId,
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
      options: options ?? this.options,
    );
  }

  factory ProductCartItemModel.fromJson(Map<String, dynamic> json) {
    return ProductCartItemModel(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      userId: json['user_id'] as String,
      product: ProductModel.fromJson(json['products'] as Map<String, dynamic>),
      quantity: _asInt(json['quantity'], fallback: 1),
      options: _parseOptions(json['product_cart_item_options']),
    );
  }

  static List<ProductCartItemOptionModel> _parseOptions(Object? value) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(ProductCartItemOptionModel.fromJson)
        .toList(growable: false);
  }

  static int _asInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }
}
