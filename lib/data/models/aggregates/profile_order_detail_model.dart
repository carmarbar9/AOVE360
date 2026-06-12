class ProfileOrderDetailModel {
  const ProfileOrderDetailModel({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.subtotal,
    required this.shippingCost,
    required this.discountAmount,
    required this.finalPrice,
    required this.pointsGiven,
    required this.fullName,
    required this.email,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.province,
    required this.country,
    required this.phoneNumber,
    required this.notes,
    required this.items,
    this.reservationCustomers = const [],
  });

  final String id;
  final DateTime createdAt;
  final String status;
  final double subtotal;
  final double shippingCost;
  final double discountAmount;
  final double finalPrice;
  final int pointsGiven;
  final String fullName;
  final String email;
  final String address;
  final String city;
  final String postalCode;
  final String province;
  final String country;
  final String phoneNumber;
  final String notes;
  final List<ProfileOrderDetailItemModel> items;
  final List<ProfileReservationCustomerModel> reservationCustomers;
}

class ProfileReservationCustomerModel {
  const ProfileReservationCustomerModel({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.peopleCount,
    required this.finalPrice,
    required this.notes,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final int peopleCount;
  final double finalPrice;
  final String notes;
}

class ProfileOrderDetailItemModel {
  const ProfileOrderDetailItemModel({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.type,
    required this.options,
    this.reservedDate,
  });

  final String id;
  final String title;
  final String imageUrl;
  final int quantity;
  final double unitPrice;
  final ProfileOrderDetailItemType type;
  final List<ProfileOrderDetailItemOptionModel> options;
  final DateTime? reservedDate;

  double get totalPrice => unitPrice * quantity;

  String get optionsSummary {
    if (options.isEmpty) return '';

    return options
        .map((option) => '${option.quantity}x ${option.varietyName}')
        .join(', ');
  }
}

class ProfileOrderDetailItemOptionModel {
  const ProfileOrderDetailItemOptionModel({
    required this.varietyName,
    required this.quantity,
  });

  final String varietyName;
  final int quantity;
}

enum ProfileOrderDetailItemType { product, experience }
