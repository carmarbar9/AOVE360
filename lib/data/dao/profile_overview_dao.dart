import 'package:aove360/data/models/aggregates/profile_history_item_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/models/aggregates/profile_overview_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/utils/experience_date_time.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileOverviewDao {
  ProfileOverviewDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<BaseResult<ProfileOverviewModel>> getCurrentOverview() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const BaseResultError("No hay usuario autenticado");
    }

    try {
      final points = await _getUserPoints(user.id);
      final availableDiscountBonuses = await _getAvailableDiscountBonuses(
        user.id,
      );
      final history = await _getUserHistory(user.id);

      final purchasedProducts = history
          .where((item) => item.type == ProfileHistoryItemType.product)
          .toList(growable: false);
      final reservedExperiences = history
          .where((item) => item.type == ProfileHistoryItemType.experience)
          .toList(growable: false);

      return BaseResultSuccess(
        ProfileOverviewModel(
          points: points,
          availableDiscountBonuses: availableDiscountBonuses,
          purchasedProducts: purchasedProducts,
          reservedExperiences: reservedExperiences,
        ),
      );
    } catch (_) {
      return const BaseResultError("No se pudo cargar el perfil");
    }
  }

  Future<BaseResult<ProfileOrderDetailModel>> getOrderDetail(
    String orderId,
  ) async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const BaseResultError("No hay usuario autenticado");
    }

    try {
      final data = await _client
          .from('orders')
          .select('''
            id,
            created_at,
            status,
            subtotal,
            shipping_cost,
            discount_amount,
            final_price,
            points_given,
            full_name,
            email,
            address,
            city,
            postal_code,
            province,
            country,
            phone_number,
            order_items(
              id,
              product_name,
              product_image_url,
              product_type,
              quantity,
              price,
              products(id,name,image_url),
              order_item_options(id,variety_name,quantity)
            )
          ''')
          .eq('id', orderId)
          .eq('user_id', user.id)
          .single();

      return BaseResultSuccess(_orderDetailFromJson(data));
    } catch (_) {
      try {
        final reservation = await _client
            .from('experience_reservations')
            .select('''
              id,
              created_at,
              status,
              subtotal,
              discount_amount,
              final_price,
              points_given,
              full_name,
              email,
              phone_number,
              notes,
              people_count,
              reserved_date_time,
              experience_name,
              experience_location,
              experience_image_url,
              experience_price,
              price_per_person,
              experience_dates(
                id,
                date_time,
                experiences(id,name,image_url)
              )
            ''')
            .eq('id', orderId)
            .eq('user_id', user.id)
            .single();

        return BaseResultSuccess(_reservationDetailFromJson(reservation));
      } catch (_) {
        return const BaseResultError("No se pudo cargar el pedido");
      }
    }
  }

  Future<int> _getUserPoints(String userId) async {
    final data = await _client
        .from('user_points')
        .select('points')
        .eq('user_id', userId)
        .maybeSingle();

    if (data == null) return 0;

    return _asInt(data['points']);
  }

  Future<int> _getAvailableDiscountBonuses(String userId) async {
    final data = await _client
        .from('user_discount_bonuses')
        .select('id')
        .eq('user_id', userId)
        .eq('status', 'available');

    return data.length;
  }

  Future<List<ProfileHistoryItemModel>> _getUserHistory(String userId) async {
    final data = await _client
        .from('order_items')
        .select('''
          id,
          order_id,
          product_name,
          product_image_url,
          product_type,
          quantity,
          price,
          orders!inner(created_at,user_id,status,final_price),
          products(id,name,image_url)
        ''')
        .eq('orders.user_id', userId)
        .inFilter('orders.status', ['completed', 'shipped']);

    final items = data
        .whereType<Map<String, dynamic>>()
        .map(_historyItemFromJson)
        .whereType<ProfileHistoryItemModel>()
        .toList();

    final reservations = await _client
        .from('experience_reservations')
        .select('''
          id,
          created_at,
          final_price,
          people_count,
          reserved_date_time,
          experience_name,
          experience_location,
          experience_image_url,
          experience_price,
          price_per_person,
          experience_dates(
            id,
            date_time,
            experiences(id,name,image_url)
          )
        ''')
        .eq('user_id', userId)
        .eq('status', 'completed');

    items.addAll(
      reservations
          .whereType<Map<String, dynamic>>()
          .map(_reservationHistoryItemFromJson)
          .whereType<ProfileHistoryItemModel>(),
    );

    items.sort((a, b) => b.orderDate.compareTo(a.orderDate));
    return items;
  }

  ProfileHistoryItemModel? _historyItemFromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final orderId = json['order_id'] as String?;
    final quantity = _asInt(json['quantity'], fallback: 1);
    final price = _asDouble(json['price']) * quantity;
    final order = _asMap(json['orders']);
    final orderTotal = _asDouble(order?['final_price']);
    final product = _asMap(json['products']);

    if (id == null || orderId == null) return null;

    final title =
        _nonEmptyString(json['product_name']) ??
        _nonEmptyString(product?['name']) ??
        'Producto eliminado';
    final imageUrl =
        _nonEmptyString(json['product_image_url']) ??
        _nonEmptyString(product?['image_url']) ??
        '';
    final orderDate = _asDate(order?['created_at']);

    if (orderDate == null) return null;

    return ProfileHistoryItemModel(
      id: id,
      orderId: orderId,
      type: ProfileHistoryItemType.product,
      title: title,
      imageUrl: imageUrl,
      orderDate: orderDate,
      orderTotal: orderTotal,
      price: price,
      quantity: quantity,
    );
  }

  ProfileHistoryItemModel? _reservationHistoryItemFromJson(
    Map<String, dynamic> json,
  ) {
    final id = json['id'] as String?;
    final experienceDate = _asMap(json['experience_dates']);
    final experience = _asMap(experienceDate?['experiences']);
    final title =
        _nonEmptyString(json['experience_name']) ??
        _nonEmptyString(experience?['name']) ??
        'Experiencia eliminada';
    final imageUrl =
        _nonEmptyString(json['experience_image_url']) ??
        _nonEmptyString(experience?['image_url']) ??
        '';
    final orderDate = _asDate(json['created_at']);
    final reservedDate =
        _asExperienceDate(json['reserved_date_time']) ??
        _asExperienceDate(experienceDate?['date_time']);
    if (id == null || orderDate == null || reservedDate == null) return null;

    final quantity = _asInt(json['people_count'], fallback: 1);
    final finalPrice = _asDouble(json['final_price']);

    return ProfileHistoryItemModel(
      id: id,
      orderId: id,
      type: ProfileHistoryItemType.experience,
      title: title,
      imageUrl: imageUrl,
      orderDate: orderDate,
      orderTotal: finalPrice,
      price: finalPrice,
      quantity: quantity,
      reservedDate: reservedDate,
    );
  }

  ProfileOrderDetailModel _orderDetailFromJson(Map<String, dynamic> json) {
    final items = _parseOrderDetailItems(json['order_items']);

    return ProfileOrderDetailModel(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      status: json['status'] as String? ?? 'completed',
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
      items: items,
    );
  }

  ProfileOrderDetailModel _reservationDetailFromJson(
    Map<String, dynamic> json,
  ) {
    final experienceDate = _asMap(json['experience_dates']);
    final experience = _asMap(experienceDate?['experiences']);
    final reservedDate =
        _asExperienceDate(json['reserved_date_time']) ??
        _asExperienceDate(experienceDate?['date_time']);
    final item = ProfileOrderDetailItemModel(
      id: json['id'] as String? ?? '',
      title:
          _nonEmptyString(json['experience_name']) ??
          _nonEmptyString(experience?['name']) ??
          'Experiencia eliminada',
      imageUrl:
          _nonEmptyString(json['experience_image_url']) ??
          _nonEmptyString(experience?['image_url']) ??
          '',
      quantity: _asInt(json['people_count'], fallback: 1),
      unitPrice: _asDouble(
        json['price_per_person'] ?? json['experience_price'],
      ),
      type: ProfileOrderDetailItemType.experience,
      options: const [],
      reservedDate: reservedDate,
    );

    return ProfileOrderDetailModel(
      id: json['id'] as String? ?? '',
      createdAt:
          DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: json['status'] as String? ?? 'completed',
      subtotal: _asDouble(json['subtotal']),
      shippingCost: 0,
      discountAmount: _asDouble(json['discount_amount']),
      finalPrice: _asDouble(json['final_price']),
      pointsGiven: _asInt(json['points_given']),
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      address: '',
      city: '',
      postalCode: '',
      province: '',
      country: '',
      phoneNumber: json['phone_number'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      items: [item],
    );
  }

  List<ProfileOrderDetailItemModel> _parseOrderDetailItems(Object? value) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map(_orderDetailItemFromJson)
        .whereType<ProfileOrderDetailItemModel>()
        .toList(growable: false);
  }

  ProfileOrderDetailItemModel? _orderDetailItemFromJson(
    Map<String, dynamic> json,
  ) {
    final id = json['id'] as String?;
    final quantity = _asInt(json['quantity'], fallback: 1);
    final unitPrice = _asDouble(json['price']);
    final product = _asMap(json['products']);
    final options = _parseOrderDetailOptions(json['order_item_options']);

    if (id == null) return null;

    final title =
        _nonEmptyString(json['product_name']) ??
        _nonEmptyString(product?['name']) ??
        'Producto eliminado';
    final imageUrl =
        _nonEmptyString(json['product_image_url']) ??
        _nonEmptyString(product?['image_url']) ??
        '';

    return ProfileOrderDetailItemModel(
      id: id,
      title: title,
      imageUrl: imageUrl,
      quantity: quantity,
      unitPrice: unitPrice,
      type: ProfileOrderDetailItemType.product,
      options: options,
    );
  }

  List<ProfileOrderDetailItemOptionModel> _parseOrderDetailOptions(
    Object? value,
  ) {
    if (value is! List) return const [];

    return value
        .whereType<Map<String, dynamic>>()
        .map((json) {
          return ProfileOrderDetailItemOptionModel(
            varietyName: json['variety_name'] as String? ?? '',
            quantity: _asInt(json['quantity'], fallback: 1),
          );
        })
        .toList(growable: false);
  }

  Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    return null;
  }

  String? _nonEmptyString(Object? value) {
    if (value is! String) return null;

    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  DateTime? _asDate(Object? value) {
    if (value is! String) return null;
    return DateTime.tryParse(value);
  }

  DateTime? _asExperienceDate(Object? value) {
    return ExperienceDateTime.parse(value);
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
}
