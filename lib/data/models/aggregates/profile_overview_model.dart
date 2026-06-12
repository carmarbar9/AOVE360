import 'package:aove360/data/models/aggregates/profile_history_item_model.dart';

class ProfileOverviewModel {
  const ProfileOverviewModel({
    required this.points,
    required this.availableDiscountBonuses,
    required this.purchasedProducts,
    required this.reservedExperiences,
  });

  final int points;
  final int availableDiscountBonuses;
  final List<ProfileHistoryItemModel> purchasedProducts;
  final List<ProfileHistoryItemModel> reservedExperiences;
}
