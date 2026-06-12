class AdminDashboardOrderModel {
  const AdminDashboardOrderModel({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.finalPrice,
    required this.fullName,
    required this.email,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.province,
    required this.country,
    required this.phoneNumber,
    required this.items,
  });

  static const String completedStatus = 'completed';
  static const String shippedStatus = 'shipped';

  final String id;
  final DateTime createdAt;
  final String status;
  final double finalPrice;
  final String fullName;
  final String email;
  final String address;
  final String city;
  final String postalCode;
  final String province;
  final String country;
  final String phoneNumber;
  final List<AdminDashboardOrderItemModel> items;

  bool get isShipped => status == shippedStatus;

  int get itemCount => items.fold(0, (total, item) => total + item.quantity);

  String get shortId =>
      id.length <= 8 ? id.toUpperCase() : id.substring(0, 8).toUpperCase();

  String get statusLabel => isShipped ? 'Enviado' : 'Completado';

  String get shippingSummary {
    final location = [
      postalCode,
      city,
      province,
      country,
    ].where((value) => value.trim().isNotEmpty).join(', ');
    if (address.trim().isEmpty) return location;
    if (location.isEmpty) return address;
    return '$address · $location';
  }
}

class AdminDashboardOrderItemModel {
  const AdminDashboardOrderItemModel({
    required this.id,
    required this.title,
    required this.quantity,
    required this.unitPrice,
    this.reservedDate,
  });

  final String id;
  final String title;
  final int quantity;
  final double unitPrice;
  final DateTime? reservedDate;

  double get totalPrice => unitPrice * quantity;
}

class AdminDashboardExperienceReservationModel {
  const AdminDashboardExperienceReservationModel({
    required this.id,
    required this.experienceDateId,
    required this.experienceName,
    required this.imageUrl,
    required this.dateTime,
    required this.peopleCount,
    required this.reservationCount,
    required this.finalPrice,
  });

  final String id;
  final String experienceDateId;
  final String experienceName;
  final String imageUrl;
  final DateTime dateTime;
  final int peopleCount;
  final int reservationCount;
  final double finalPrice;

  String get shortId => experienceDateId.length <= 8
      ? experienceDateId.toUpperCase()
      : experienceDateId.substring(0, 8).toUpperCase();
}
