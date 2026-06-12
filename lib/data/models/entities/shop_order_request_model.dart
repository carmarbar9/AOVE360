import 'package:aove360/data/models/entities/product_cart_item_model.dart';

class ShopOrderRequestModel {
  const ShopOrderRequestModel({
    required this.productCartItems,
    required this.subtotal,
    required this.shippingCost,
    required this.discountAmount,
    required this.finalPrice,
    required this.pointsGiven,
    required this.useDiscountBonus,
    required this.fullName,
    required this.email,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.province,
    required this.country,
    required this.phoneNumber,
  });

  final List<ProductCartItemModel> productCartItems;
  final double subtotal;
  final double shippingCost;
  final double discountAmount;
  final double finalPrice;
  final int pointsGiven;
  final bool useDiscountBonus;
  final String fullName;
  final String email;
  final String address;
  final String city;
  final String postalCode;
  final String province;
  final String country;
  final String phoneNumber;
}
