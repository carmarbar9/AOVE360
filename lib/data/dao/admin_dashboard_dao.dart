import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/utils/experience_date_time.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboardDao {
  AdminDashboardDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;
  List<AdminDashboardExperienceReservationModel> _lastExperienceReservations =
      const [];

  Future<BaseResult<List<AdminDashboardOrderModel>>> getOrders() async {
    try {
      final response = await _client.functions.invoke(
        'admin-dashboard-orders',
        body: {'action': 'list'},
      );
      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return const BaseResultError('No se pudieron cargar los pedidos');
      }

      final orders = data['orders'];
      if (orders is! List) {
        return const BaseResultError('No se pudieron cargar los pedidos');
      }

      final experienceReservations = data['experienceReservations'];
      _lastExperienceReservations = experienceReservations is List
          ? experienceReservations
                .whereType<Map<String, dynamic>>()
                .map(_experienceReservationFromJson)
                .toList(growable: false)
          : const [];

      return BaseResultSuccess(
        orders
            .whereType<Map<String, dynamic>>()
            .map(_orderFromJson)
            .toList(growable: false),
      );
    } on FunctionException catch (error) {
      return BaseResultError(_functionErrorMessage(error));
    } catch (_) {
      return const BaseResultError('No se pudieron cargar los pedidos');
    }
  }

  Future<BaseResult<List<AdminDashboardExperienceReservationModel>>>
  getExperienceReservations() async {
    return BaseResultSuccess(_lastExperienceReservations);
  }

  Future<BaseResult<AdminDashboardOrderModel>> markOrderAsShipped(
    String orderId,
  ) async {
    try {
      final response = await _client.functions.invoke(
        'admin-dashboard-orders',
        body: {'action': 'mark_shipped', 'orderId': orderId},
      );
      final data = response.data;
      if (data is! Map<String, dynamic> ||
          data['order'] is! Map<String, dynamic>) {
        return const BaseResultError(
          'No se pudo marcar el pedido como enviado',
        );
      }

      return BaseResultSuccess(
        _orderFromJson(data['order'] as Map<String, dynamic>),
      );
    } on FunctionException catch (error) {
      return BaseResultError(_functionErrorMessage(error));
    } catch (_) {
      return const BaseResultError('No se pudo marcar el pedido como enviado');
    }
  }

  Future<BaseResult<ProfileOrderDetailModel>> getOrderDetail(
    String orderId,
  ) async {
    try {
      final response = await _client.functions.invoke(
        'admin-dashboard-orders',
        body: {'action': 'detail', 'orderId': orderId},
      );
      final data = response.data;
      if (data is! Map<String, dynamic> ||
          data['order'] is! Map<String, dynamic>) {
        return const BaseResultError('No se pudo cargar el pedido');
      }

      return BaseResultSuccess(
        _orderDetailFromJson(data['order'] as Map<String, dynamic>),
      );
    } on FunctionException catch (error) {
      return BaseResultError(_functionErrorMessage(error));
    } catch (_) {
      return const BaseResultError('No se pudo cargar el pedido');
    }
  }

  AdminDashboardOrderModel _orderFromJson(Map<String, dynamic> json) {
    return AdminDashboardOrderModel(
      id: json['id'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status:
          json['status'] as String? ?? AdminDashboardOrderModel.completedStatus,
      finalPrice: _asDouble(json['final_price']),
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      postalCode: json['postal_code'] as String? ?? '',
      province: json['province'] as String? ?? '',
      country: json['country'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      items: _parseItems(json['order_items']),
    );
  }

  AdminDashboardExperienceReservationModel _experienceReservationFromJson(
    Map<String, dynamic> json,
  ) {
    return AdminDashboardExperienceReservationModel(
      id: json['id'] as String? ?? '',
      experienceDateId: json['experience_date_id'] as String? ?? '',
      experienceName: json['experience_name'] as String? ?? 'Experiencia',
      imageUrl: json['image_url'] as String? ?? '',
      dateTime:
          ExperienceDateTime.parse(json['date_time']) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      peopleCount: _asInt(json['people_count']),
      reservationCount: _asInt(json['reservation_count']),
      finalPrice: _asDouble(json['final_price']),
    );
  }

  List<AdminDashboardOrderItemModel> _parseItems(Object? value) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(_itemFromJson)
        .toList(growable: false);
  }

  AdminDashboardOrderItemModel _itemFromJson(Map<String, dynamic> json) {
    final product = _asMap(json['products']);

    return AdminDashboardOrderItemModel(
      id: json['id'] as String? ?? '',
      title:
          json['product_name'] as String? ??
          product?['name'] as String? ??
          'Artículo',
      quantity: _asInt(json['quantity'], fallback: 1),
      unitPrice: _asDouble(json['price']),
    );
  }

  ProfileOrderDetailModel _orderDetailFromJson(Map<String, dynamic> json) {
    final reservationCustomers = _parseReservationCustomers(
      json['reservation_customers'],
    );
    final createdAt = reservationCustomers.isNotEmpty
        ? ExperienceDateTime.parse(json['created_at'])
        : DateTime.tryParse(json['created_at'] as String? ?? '') ??
              DateTime.fromMillisecondsSinceEpoch(0);

    return ProfileOrderDetailModel(
      id: json['id'] as String? ?? '',
      createdAt: createdAt ?? DateTime.fromMillisecondsSinceEpoch(0),
      status:
          json['status'] as String? ?? AdminDashboardOrderModel.completedStatus,
      subtotal: _asDouble(json['subtotal']),
      shippingCost: _asDouble(json['shipping_cost']),
      discountAmount: _asDouble(json['discount_amount']),
      finalPrice: _asDouble(json['final_price']),
      pointsGiven: _asInt(json['points_given']),
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: json['address'] as String? ?? '',
      city: json['city'] as String? ?? '',
      postalCode: json['postal_code'] as String? ?? '',
      province: json['province'] as String? ?? '',
      country: json['country'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      notes: '',
      items: _parseDetailItems(json['order_items']),
      reservationCustomers: reservationCustomers,
    );
  }

  List<ProfileReservationCustomerModel> _parseReservationCustomers(
    Object? value,
  ) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(
          (json) => ProfileReservationCustomerModel(
            fullName: json['full_name'] as String? ?? '',
            email: json['email'] as String? ?? '',
            phoneNumber: json['phone_number'] as String? ?? '',
            peopleCount: _asInt(json['people_count'], fallback: 1),
            finalPrice: _asDouble(json['final_price']),
            notes: json['notes'] as String? ?? '',
          ),
        )
        .toList(growable: false);
  }

  List<ProfileOrderDetailItemModel> _parseDetailItems(Object? value) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(_detailItemFromJson)
        .whereType<ProfileOrderDetailItemModel>()
        .toList(growable: false);
  }

  ProfileOrderDetailItemModel? _detailItemFromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    if (id == null) return null;

    final product = _asMap(json['products']);
    final title =
        json['product_name'] as String? ?? product?['name'] as String?;
    final imageUrl =
        json['product_image_url'] as String? ??
        product?['image_url'] as String?;
    if (title == null || imageUrl == null) return null;
    final isExperience = json['item_type'] == 'experience';

    return ProfileOrderDetailItemModel(
      id: id,
      title: title,
      imageUrl: imageUrl,
      quantity: _asInt(json['quantity'], fallback: 1),
      unitPrice: _asDouble(json['price']),
      type: isExperience
          ? ProfileOrderDetailItemType.experience
          : ProfileOrderDetailItemType.product,
      options: _parseDetailOptions(json['order_item_options']),
      reservedDate: _asDate(json['reserved_date']),
    );
  }

  List<ProfileOrderDetailItemOptionModel> _parseDetailOptions(Object? value) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(
          (json) => ProfileOrderDetailItemOptionModel(
            varietyName: json['variety_name'] as String? ?? '',
            quantity: _asInt(json['quantity'], fallback: 1),
          ),
        )
        .toList(growable: false);
  }

  Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    return null;
  }

  int _asInt(Object? value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  double _asDouble(Object? value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0;
    return 0;
  }

  DateTime? _asDate(Object? value) {
    return ExperienceDateTime.parse(value);
  }

  String _functionErrorMessage(FunctionException error) {
    final details = error.details;
    if (details is Map<String, dynamic>) {
      final message = details['error'];
      if (message is String && message.trim().isNotEmpty) return message;
    }
    if (details is String && details.trim().isNotEmpty) return details;
    if (error.reasonPhrase != null && error.reasonPhrase!.trim().isNotEmpty) {
      return error.reasonPhrase!;
    }
    return 'No se pudo completar la operación (${error.status})';
  }
}
