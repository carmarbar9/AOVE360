class ShopPaymentSessionModel {
  const ShopPaymentSessionModel({
    required this.orderId,
    required this.checkoutUrl,
    this.reservationId,
  });

  final String orderId;
  final String? reservationId;
  final String checkoutUrl;

  factory ShopPaymentSessionModel.fromJson(Map<String, dynamic> json) {
    return ShopPaymentSessionModel(
      orderId:
          json['orderId'] as String? ?? json['reservationId'] as String? ?? '',
      reservationId: json['reservationId'] as String?,
      checkoutUrl: json['checkoutUrl'] as String? ?? '',
    );
  }
}
