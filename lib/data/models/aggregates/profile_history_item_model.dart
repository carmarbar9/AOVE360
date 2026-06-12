enum ProfileHistoryItemType { product, experience }

class ProfileHistoryItemModel {
  const ProfileHistoryItemModel({
    required this.id,
    required this.orderId,
    required this.type,
    required this.title,
    required this.imageUrl,
    required this.orderDate,
    required this.orderTotal,
    required this.price,
    required this.quantity,
    this.reservedDate,
  });

  final String id;
  final String orderId;
  final ProfileHistoryItemType type;
  final String title;
  final String imageUrl;
  final DateTime orderDate;
  final double orderTotal;
  final double price;
  final int quantity;
  final DateTime? reservedDate;
}
