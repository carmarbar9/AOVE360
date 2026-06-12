import 'package:aove360/data/models/entities/experience_cart_item_model.dart';

class ExperienceReservationRequestModel {
  const ExperienceReservationRequestModel({
    required this.cartItems,
    required this.subtotal,
    required this.discountAmount,
    required this.finalPrice,
    required this.pointsGiven,
    required this.useDiscountBonus,
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.notes,
  });

  final List<ExperienceCartItemModel> cartItems;
  final double subtotal;
  final double discountAmount;
  final double finalPrice;
  final int pointsGiven;
  final bool useDiscountBonus;
  final String fullName;
  final String email;
  final String phoneNumber;
  final String notes;
}
