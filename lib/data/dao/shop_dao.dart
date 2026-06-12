import 'dart:typed_data';

import 'package:aove360/data/models/entities/experience_cart_item_model.dart';
import 'package:aove360/data/models/entities/experience_image_upload_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/models/entities/experience_reservation_request_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/models/entities/shop_order_request_model.dart';
import 'package:aove360/data/models/entities/shop_payment_session_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/dynamic_content_translation_service.dart';
import 'package:aove360/utils/experience_date_time.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ShopDao {
  ShopDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  DynamicContentTranslationService get _translator =>
      DynamicContentTranslationService(client: _client);

  static const String _productMediaBucket = 'product-media';
  static const String _experienceMediaBucket = 'experience-media';
  static const String _pendingPaymentStatus = 'pending_payment';
  static const String _productCartItemsTable = 'product_cart_items';
  static const String _experienceCartItemsTable = 'experience_cart_items';
  static const String _productCartItemOptionsTable =
      'product_cart_item_options';
  static const String _productSelect = '''
    id,
    created_at,
    name,
    description,
    description_en,
    price,
    image_url,
    type,
    type_en,
    available,
    is_configurable,
    configuration_slots,
    product_varieties(
      id,
      product_id,
      created_at,
      name,
      available,
      sort_order
    )
  ''';
  static const String _productCartItemSelect =
      '''
    id,
    created_at,
    user_id,
    quantity,
    products($_productSelect),
    product_cart_item_options(
      id,
      product_cart_item_id,
      variety_id,
      variety_name,
      quantity,
      product_varieties(
        name
      )
    )
  ''';
  static const String _experienceSelect = '''
    id,
    created_at,
    name,
    description,
    description_en,
    price,
    image_url,
    location,
    min_people,
    max_people,
    duration_minutes,
    experience_media(
      id,
      experience_id,
      created_at,
      url,
      sort_order
    ),
    experience_dates(
      id,
      experience_id,
      date_time
    )
  ''';
  static const String _experienceCartItemSelect =
      '''
    id,
    user_id,
    experience_date_id,
    people_count,
    created_at,
    updated_at,
    experience_dates(
      id,
      experience_id,
      date_time,
      experiences($_experienceSelect)
    )
  ''';

  Future<BaseResult<List<ProductModel>>> getProducts({
    required bool includeUnavailable,
  }) async {
    try {
      var query = _client.from('products').select(_productSelect);

      if (!includeUnavailable) {
        query = query.eq('available', true);
      }

      final data = await query
          .order('type', ascending: true)
          .order('price', ascending: false)
          .order('created_at', ascending: false);

      final products = data
          .whereType<Map<String, dynamic>>()
          .map(ProductModel.fromJson)
          .toList(growable: false);

      return BaseResultSuccess(products);
    } catch (_) {
      return const BaseResultError('No se pudieron cargar los productos');
    }
  }

  Future<BaseResult<List<ExperienceModel>>> getExperiences() async {
    try {
      final data = await _client
          .from('experiences')
          .select(_experienceSelect)
          .order('name', ascending: true);

      final experiences = data
          .whereType<Map<String, dynamic>>()
          .map(ExperienceModel.fromJson)
          .toList(growable: false);

      return BaseResultSuccess(experiences);
    } catch (_) {
      return const BaseResultError('No se pudieron cargar las experiencias');
    }
  }

  Future<BaseResult<List<ProductCartItemModel>>> getProductCartItems() async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }

    try {
      final data = await _client
          .from(_productCartItemsTable)
          .select(_productCartItemSelect)
          .eq('user_id', userId)
          .order('created_at', ascending: true);

      final items = data
          .whereType<Map<String, dynamic>>()
          .map(ProductCartItemModel.fromJson)
          .toList(growable: false);

      return BaseResultSuccess(items);
    } catch (_) {
      return const BaseResultError('No se pudo cargar el carrito');
    }
  }

  Future<BaseResult<List<ExperienceCartItemModel>>>
  getExperienceCartItems() async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }

    try {
      final data = await _client
          .from(_experienceCartItemsTable)
          .select(_experienceCartItemSelect)
          .eq('user_id', userId)
          .order('created_at', ascending: true);

      final items = <ExperienceCartItemModel>[];
      for (final row in data.whereType<Map<String, dynamic>>()) {
        try {
          items.add(ExperienceCartItemModel.fromJson(row));
        } catch (_) {
          continue;
        }
      }

      return BaseResultSuccess(items);
    } catch (_) {
      return const BaseResultError(
        'No se pudo cargar el carrito de experiencias',
      );
    }
  }

  Future<BaseResult<Map<String, int>>> getExperienceReservedPeople() async {
    try {
      final data = await _client
          .from('experience_date_availability')
          .select('experience_date_id, reserved_people');

      final result = <String, int>{};
      for (final row in data.whereType<Map<String, dynamic>>()) {
        final dateId = row['experience_date_id'] as String?;
        if (dateId == null) continue;
        result[dateId] = _asInt(row['reserved_people'], fallback: 0);
      }

      return BaseResultSuccess(result);
    } catch (_) {
      return const BaseResultError(
        'No se pudo cargar la disponibilidad de experiencias',
      );
    }
  }

  Future<BaseResult<int>> getAvailableDiscountBonuses() async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }

    try {
      final data = await _client
          .from('user_discount_bonuses')
          .select('id')
          .eq('user_id', userId)
          .eq('status', 'available');

      return BaseResultSuccess(data.length);
    } catch (_) {
      return const BaseResultError('No se pudieron cargar los bonos');
    }
  }

  Future<BaseResult<ProductCartItemModel>> addProductToCart(
    ProductModel product,
    Map<String, int> selectedVarietyQuantities,
  ) async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }

    try {
      final normalizedOptions = _normalizedOptions(
        product,
        selectedVarietyQuantities,
      );

      final existing = await _findMatchingProductCartItem(
        userId: userId,
        productId: product.id,
        selectedVarietyQuantities: normalizedOptions,
      );

      if (existing != null) {
        return updateProductCartItemQuantity(
          productCartItemId: existing.id,
          quantity: existing.quantity + 1,
        );
      }

      final data = await _client
          .from(_productCartItemsTable)
          .insert({'user_id': userId, 'product_id': product.id, 'quantity': 1})
          .select(_productCartItemSelect)
          .single();

      var item = ProductCartItemModel.fromJson(data);

      if (normalizedOptions.isNotEmpty) {
        await _client
            .from(_productCartItemOptionsTable)
            .insert(
              normalizedOptions.entries
                  .map((entry) {
                    final variety = product.varieties.firstWhere(
                      (item) => item.id == entry.key,
                    );

                    return {
                      'product_cart_item_id': item.id,
                      'variety_id': variety.id,
                      'variety_name': variety.name,
                      'quantity': entry.value,
                    };
                  })
                  .toList(growable: false),
            );

        final refreshed = await _getProductCartItem(item.id);
        if (refreshed != null) item = refreshed;
      }

      return BaseResultSuccess(item);
    } catch (_) {
      return const BaseResultError('No se pudo añadir el producto al carrito');
    }
  }

  Future<BaseResult<ExperienceCartItemModel>> addExperienceToCart({
    required String experienceDateId,
    required int peopleCount,
  }) async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }
    if (peopleCount <= 0) {
      return const BaseResultError('El número de personas no es válido');
    }

    try {
      final existing = await _client
          .from(_experienceCartItemsTable)
          .select('id')
          .eq('user_id', userId)
          .eq('experience_date_id', experienceDateId)
          .maybeSingle();

      if (existing != null) {
        return updateExperienceCartItemPeopleCount(
          experienceCartItemId: existing['id'] as String,
          peopleCount: peopleCount,
        );
      }

      final data = await _client
          .from(_experienceCartItemsTable)
          .insert({
            'user_id': userId,
            'experience_date_id': experienceDateId,
            'people_count': peopleCount,
          })
          .select(_experienceCartItemSelect)
          .single();

      return BaseResultSuccess(ExperienceCartItemModel.fromJson(data));
    } catch (_) {
      return const BaseResultError(
        'No se pudo añadir la experiencia al carrito',
      );
    }
  }

  Future<BaseResult<ExperienceCartItemModel>>
  updateExperienceCartItemPeopleCount({
    required String experienceCartItemId,
    required int peopleCount,
  }) async {
    if (peopleCount <= 0) {
      return const BaseResultError('El número de personas no es válido');
    }

    try {
      final data = await _client
          .from(_experienceCartItemsTable)
          .update({'people_count': peopleCount})
          .eq('id', experienceCartItemId)
          .select(_experienceCartItemSelect)
          .single();

      return BaseResultSuccess(ExperienceCartItemModel.fromJson(data));
    } catch (_) {
      return const BaseResultError(
        'No se pudo actualizar el carrito de experiencias',
      );
    }
  }

  Future<BaseResult<void>> removeExperienceCartItem(
    String experienceCartItemId,
  ) async {
    try {
      await _client
          .from(_experienceCartItemsTable)
          .delete()
          .eq('id', experienceCartItemId);
      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError('No se pudo eliminar la experiencia');
    }
  }

  Future<BaseResult<ProductCartItemModel>> updateProductCartItemQuantity({
    required String productCartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      return const BaseResultError('La cantidad no es válida');
    }

    try {
      final data = await _client
          .from(_productCartItemsTable)
          .update({'quantity': quantity})
          .eq('id', productCartItemId)
          .select(_productCartItemSelect)
          .single();

      return BaseResultSuccess(ProductCartItemModel.fromJson(data));
    } catch (_) {
      return const BaseResultError('No se pudo actualizar el carrito');
    }
  }

  Future<BaseResult<void>> removeProductCartItem(
    String productCartItemId,
  ) async {
    try {
      await _client
          .from(_productCartItemsTable)
          .delete()
          .eq('id', productCartItemId);
      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError('No se pudo eliminar el producto');
    }
  }

  Future<BaseResult<ShopPaymentSessionModel>> createOrder(
    ShopOrderRequestModel request, {
    required bool isEnglish,
  }) async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }
    if (request.productCartItems.isEmpty) {
      return const BaseResultError('El carrito está vacío');
    }

    _PendingPaymentOrder? pendingOrder;
    try {
      pendingOrder = await _createPendingPaymentOrder(
        request: request,
        userId: userId,
        isEnglish: isEnglish,
      );
      final paymentSession = await _createStripeCheckoutSession(
        pendingOrder.id,
      );

      return BaseResultSuccess(paymentSession);
    } on _ShopDaoException catch (error) {
      await _deletePendingOrderCascade(pendingOrder?.id);
      return BaseResultError(error.message);
    } on FunctionException catch (error) {
      await _deletePendingOrderCascade(pendingOrder?.id);
      return BaseResultError(_functionErrorMessage(error));
    } on PostgrestException catch (error) {
      await _deletePendingOrderCascade(pendingOrder?.id);
      return BaseResultError(error.message);
    } catch (_) {
      await _deletePendingOrderCascade(pendingOrder?.id);
      return const BaseResultError('No se pudo finalizar el pedido');
    }
  }

  Future<BaseResult<ShopPaymentSessionModel>> createExperienceReservation(
    ExperienceReservationRequestModel request, {
    required bool isEnglish,
  }) async {
    final userId = _currentUserId();
    if (userId == null) {
      return const BaseResultError('No hay usuario autenticado');
    }
    if (request.cartItems.isEmpty) {
      return const BaseResultError('El carrito de experiencias está vacío');
    }

    try {
      final response = await _client.functions.invoke(
        'create-stripe-experience-checkout-session',
        body: {
          'fullName': request.fullName,
          'email': request.email,
          'phoneNumber': request.phoneNumber,
          'notes': request.notes,
          'useDiscountBonus': request.useDiscountBonus,
          'language': isEnglish ? 'en' : 'es',
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return const BaseResultError('No se pudo iniciar el pago');
      }

      final paymentSession = ShopPaymentSessionModel.fromJson(data);
      if (paymentSession.checkoutUrl.isEmpty) {
        return const BaseResultError('No se pudo iniciar el pago');
      }

      return BaseResultSuccess(paymentSession);
    } on FunctionException catch (error) {
      return BaseResultError(_functionErrorMessage(error));
    } catch (_) {
      return const BaseResultError('No se pudo finalizar la reserva');
    }
  }

  Future<BaseResult<ProductModel>> createProduct({
    required String name,
    required String description,
    required double price,
    required Uint8List imageBytes,
    required String imageFileName,
    required String type,
    required bool available,
    required bool isConfigurable,
    required int? configurationSlots,
    required List<String> varietyNames,
  }) async {
    _UploadedProductImage? uploadedImage;

    try {
      uploadedImage = await _uploadProductImage(
        bytes: imageBytes,
        fileName: imageFileName,
      );

      final data = await _client
          .from('products')
          .insert({
            'name': name.trim(),
            'description': description.trim(),
            'price': price,
            'image_url': uploadedImage.url,
            'type': type.trim(),
            'available': available,
            'is_configurable': isConfigurable,
            'configuration_slots': isConfigurable ? configurationSlots : null,
          })
          .select(_productSelect)
          .single();

      var product = ProductModel.fromJson(data);

      if (isConfigurable && varietyNames.isNotEmpty) {
        await _replaceProductVarieties(product.id, varietyNames);
        product = await _getProduct(product.id) ?? product;
      }

      await _translator.translateRecord(table: 'products', id: product.id);
      product = await _getProduct(product.id) ?? product;

      return BaseResultSuccess(product);
    } catch (_) {
      if (uploadedImage != null) {
        await _removeStoragePaths([uploadedImage.path]);
      }
      return const BaseResultError('No se pudo crear el producto');
    }
  }

  Future<BaseResult<ProductModel>> updateProduct({
    required ProductModel product,
    required String name,
    required String description,
    required double price,
    Uint8List? imageBytes,
    String? imageFileName,
    required String type,
    required bool available,
    required bool isConfigurable,
    required int? configurationSlots,
    required List<String> varietyNames,
  }) async {
    _UploadedProductImage? uploadedImage;

    try {
      var imageUrl = product.imageUrl;

      if (imageBytes != null && imageFileName != null) {
        uploadedImage = await _uploadProductImage(
          bytes: imageBytes,
          fileName: imageFileName,
        );
        imageUrl = uploadedImage.url;
      }

      final data = await _client
          .from('products')
          .update({
            'name': name.trim(),
            'description': description.trim(),
            'price': price,
            'image_url': imageUrl,
            'type': type.trim(),
            'available': available,
            'is_configurable': isConfigurable,
            'configuration_slots': isConfigurable ? configurationSlots : null,
          })
          .eq('id', product.id)
          .select(_productSelect)
          .single();

      await _replaceProductVarieties(
        product.id,
        isConfigurable ? varietyNames : const [],
      );

      if (uploadedImage != null) {
        final oldPath = _storagePathFromPublicUrl(product.imageUrl);
        if (oldPath != null) {
          await _removeStoragePaths([oldPath]);
        }
      }

      await _translator.translateRecord(table: 'products', id: product.id);
      final refreshedProduct = await _getProduct(product.id);

      return BaseResultSuccess(refreshedProduct ?? ProductModel.fromJson(data));
    } catch (_) {
      if (uploadedImage != null) {
        await _removeStoragePaths([uploadedImage.path]);
      }
      return const BaseResultError('No se pudo actualizar el producto');
    }
  }

  Future<BaseResult<void>> deleteProduct(ProductModel product) async {
    try {
      await _client
          .from('product_varieties')
          .delete()
          .eq('product_id', product.id);
      await _client.from('products').delete().eq('id', product.id);

      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError('No se pudo eliminar el producto');
    }
  }

  Future<BaseResult<ExperienceModel>> createExperience({
    required String name,
    required String description,
    required String location,
    required int durationMinutes,
    required double price,
    required int minPeople,
    required int maxPeople,
    required List<ExperienceImageUploadModel> images,
    required List<DateTime> dates,
  }) async {
    if (images.isEmpty) {
      return const BaseResultError('Selecciona al menos una imagen');
    }

    final uploadedImages = <_UploadedExperienceImage>[];
    String? experienceId;

    try {
      final overlapMessage = _experienceDateOverlapMessage(
        dates: dates,
        durationMinutes: durationMinutes,
      );
      if (overlapMessage != null) {
        return BaseResultError(overlapMessage);
      }

      for (final image in images) {
        uploadedImages.add(
          await _uploadExperienceImage(
            bytes: image.bytes,
            fileName: image.fileName,
          ),
        );
      }

      final data = await _client
          .from('experiences')
          .insert({
            'name': name.trim(),
            'description': description.trim(),
            'location': location.trim(),
            'duration_minutes': durationMinutes,
            'price': price,
            'image_url': uploadedImages.first.url,
            'min_people': minPeople,
            'max_people': maxPeople,
          })
          .select('id')
          .single();

      experienceId = data['id'] as String;

      await _insertExperienceMedia(
        experienceId: experienceId,
        images: uploadedImages,
        startingOrder: 0,
      );
      await _replaceExperienceDates(experienceId, dates);
      await _translator.translateRecord(table: 'experiences', id: experienceId);

      final created = await _getExperience(experienceId);
      if (created == null) {
        return const BaseResultError('No se pudo cargar la experiencia creada');
      }

      return BaseResultSuccess(created);
    } catch (_) {
      await _deleteExperienceCascade(experienceId);
      await _removeExperienceStoragePaths(
        uploadedImages.map((image) => image.path).toList(growable: false),
      );
      return const BaseResultError('No se pudo crear la experiencia');
    }
  }

  Future<BaseResult<ExperienceModel>> updateExperience({
    required ExperienceModel experience,
    required String name,
    required String description,
    required String location,
    required int durationMinutes,
    required double price,
    required int minPeople,
    required int maxPeople,
    required List<String> retainedMediaIds,
    required List<ExperienceImageUploadModel> newImages,
    required List<DateTime> dates,
  }) async {
    final uploadedImages = <_UploadedExperienceImage>[];

    try {
      final retainedMedia = experience.media
          .where((media) => retainedMediaIds.contains(media.id))
          .toList(growable: false);

      if (retainedMedia.isEmpty && newImages.isEmpty) {
        return const BaseResultError('Selecciona al menos una imagen');
      }

      final overlapMessage = _experienceDateOverlapMessage(
        dates: dates,
        durationMinutes: durationMinutes,
      );
      if (overlapMessage != null) {
        return BaseResultError(overlapMessage);
      }

      for (final image in newImages) {
        uploadedImages.add(
          await _uploadExperienceImage(
            bytes: image.bytes,
            fileName: image.fileName,
          ),
        );
      }

      final coverUrl = retainedMedia.isNotEmpty
          ? retainedMedia.first.url
          : uploadedImages.first.url;

      await _client
          .from('experiences')
          .update({
            'name': name.trim(),
            'description': description.trim(),
            'location': location.trim(),
            'duration_minutes': durationMinutes,
            'price': price,
            'image_url': coverUrl,
            'min_people': minPeople,
            'max_people': maxPeople,
          })
          .eq('id', experience.id);

      await _replaceExperienceMedia(
        experience: experience,
        retainedMediaIds: retainedMediaIds,
        newImages: uploadedImages,
      );
      await _replaceExperienceDates(experience.id, dates);
      await _translator.translateRecord(
        table: 'experiences',
        id: experience.id,
      );

      final updated = await _getExperience(experience.id);
      if (updated == null) {
        return const BaseResultError('No se pudo cargar la experiencia');
      }

      return BaseResultSuccess(updated);
    } catch (_) {
      await _removeExperienceStoragePaths(
        uploadedImages.map((image) => image.path).toList(growable: false),
      );
      return const BaseResultError('No se pudo actualizar la experiencia');
    }
  }

  Future<BaseResult<void>> deleteExperience(ExperienceModel experience) async {
    try {
      try {
        await _detachExperienceReservationsBeforeDelete(experience);
      } catch (_) {
        // If RLS blocks the explicit detach, the FK ON DELETE SET NULL can
        // still preserve reservations when the schema is configured correctly.
      }
      await _client
          .from('experience_dates')
          .delete()
          .eq('experience_id', experience.id);
      await _client
          .from('experience_media')
          .delete()
          .eq('experience_id', experience.id);
      await _client.from('experiences').delete().eq('id', experience.id);

      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError('No se pudo eliminar la experiencia');
    }
  }

  Future<void> _detachExperienceReservationsBeforeDelete(
    ExperienceModel experience,
  ) async {
    final dateRows = await _client
        .from('experience_dates')
        .select('id,date_time')
        .eq('experience_id', experience.id);

    for (final dateRow in dateRows.whereType<Map<String, dynamic>>()) {
      final dateId = dateRow['id'] as String?;
      if (dateId == null || dateId.isEmpty) continue;

      final storedDateTime = dateRow['date_time'];
      final fallbackDateTime =
          ExperienceDateTime.parse(storedDateTime) ??
          _experienceDateTimeForId(experience, dateId);
      final storedBusinessDateTime = fallbackDateTime == null
          ? storedDateTime
          : ExperienceDateTime.toStorageValue(fallbackDateTime);

      final reservationRows = await _client
          .from('experience_reservations')
          .select('''
            id,
            reserved_date_time,
            experience_name,
            experience_location,
            experience_image_url,
            experience_price
          ''')
          .eq('experience_date_id', dateId);

      for (final reservation
          in reservationRows.whereType<Map<String, dynamic>>()) {
        final reservationId = reservation['id'] as String?;
        if (reservationId == null || reservationId.isEmpty) continue;

        final payload = <String, dynamic>{
          'experience_date_id': null,
          'experience_id_snapshot': experience.id,
        };

        if (_isBlank(reservation['reserved_date_time']) &&
            storedBusinessDateTime != null) {
          payload['reserved_date_time'] = storedBusinessDateTime;
        }
        if (_isBlank(reservation['experience_name'])) {
          payload['experience_name'] = experience.name;
        }
        if (_isBlank(reservation['experience_location'])) {
          payload['experience_location'] = experience.location;
        }
        if (_isBlank(reservation['experience_image_url'])) {
          payload['experience_image_url'] = experience.imageUrl;
        }
        if (reservation['experience_price'] == null) {
          payload['experience_price'] = experience.price;
        }

        await _updateExperienceReservationForDelete(reservationId, payload);
      }
    }
  }

  DateTime? _experienceDateTimeForId(
    ExperienceModel experience,
    String dateId,
  ) {
    for (final date in experience.dates) {
      if (date.id == dateId) return date.dateTime;
    }

    return null;
  }

  bool _isBlank(Object? value) {
    return value == null || (value is String && value.trim().isEmpty);
  }

  Future<void> _updateExperienceReservationForDelete(
    String reservationId,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _client
          .from('experience_reservations')
          .update(payload)
          .eq('id', reservationId);
    } on PostgrestException catch (error) {
      final mentionsSnapshotColumn =
          error.message.contains('experience_id_snapshot') ||
          (error.details?.toString().contains('experience_id_snapshot') ??
              false);
      if (!mentionsSnapshotColumn) rethrow;

      final compatiblePayload = Map<String, dynamic>.from(payload)
        ..remove('experience_id_snapshot');
      await _client
          .from('experience_reservations')
          .update(compatiblePayload)
          .eq('id', reservationId);
    }
  }

  Future<_PendingPaymentOrder> _createPendingPaymentOrder({
    required ShopOrderRequestModel request,
    required String userId,
    required bool isEnglish,
  }) async {
    String? bonusIdToUse;
    if (request.useDiscountBonus) {
      bonusIdToUse = await _availableDiscountBonusId(userId);
      if (bonusIdToUse == null) {
        throw const _ShopDaoException('No tienes bonos disponibles');
      }
    }

    String? orderId;
    try {
      final orderData = await _client
          .from('orders')
          .insert({
            'user_id': userId,
            'subtotal': request.subtotal,
            'shipping_cost': request.shippingCost,
            'discount_amount': request.discountAmount,
            'discount_bonus_id': bonusIdToUse,
            'full_name': request.fullName.trim(),
            'email': request.email.trim(),
            'address': request.address.trim(),
            'city': request.city.trim(),
            'postal_code': request.postalCode.trim(),
            'province': request.province.trim(),
            'country': request.country.trim(),
            'phone_number': request.phoneNumber.trim(),
            'final_price': request.finalPrice,
            'points_given': request.pointsGiven,
            'status': _pendingPaymentStatus,
          })
          .select('id')
          .single();
      orderId = orderData['id'] as String;

      for (final item in request.productCartItems) {
        final orderItemData = await _client
            .from('order_items')
            .insert({
              'order_id': orderId,
              'product_id': item.product.id,
              'product_name': item.product.localizedName(isEnglish),
              'product_image_url': item.product.imageUrl,
              'product_type': item.product.localizedType(isEnglish),
              'quantity': item.quantity,
              'price': item.product.price,
            })
            .select('id')
            .single();
        final orderItemId = orderItemData['id'] as String;

        if (item.options.isNotEmpty) {
          await _client
              .from('order_item_options')
              .insert(
                item.options
                    .map((option) {
                      return {
                        'order_item_id': orderItemId,
                        'variety_id': option.varietyId,
                        'variety_name': option.localizedVarietyName(isEnglish),
                        'quantity': option.quantity,
                      };
                    })
                    .toList(growable: false),
              );
        }
      }

      return _PendingPaymentOrder(id: orderId);
    } catch (_) {
      await _deletePendingOrderCascade(orderId);
      rethrow;
    }
  }

  Future<void> _deletePendingOrderCascade(String? orderId) async {
    if (orderId == null || orderId.isEmpty) return;

    try {
      final orderItems = await _client
          .from('order_items')
          .select('id')
          .eq('order_id', orderId);
      final orderItemIds = orderItems
          .whereType<Map<String, dynamic>>()
          .map((item) => item['id'])
          .whereType<String>()
          .toList(growable: false);

      if (orderItemIds.isNotEmpty) {
        await _client
            .from('order_item_options')
            .delete()
            .inFilter('order_item_id', orderItemIds);
      }

      await _client.from('order_items').delete().eq('order_id', orderId);
      await _client
          .from('orders')
          .delete()
          .eq('id', orderId)
          .eq('status', _pendingPaymentStatus);
    } catch (_) {
      return;
    }
  }

  Future<ShopPaymentSessionModel> _createStripeCheckoutSession(
    String orderId,
  ) async {
    final response = await _client.functions.invoke(
      'create-stripe-product-checkout-session',
      body: {'orderId': orderId},
    );

    final data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const _ShopDaoException('No se pudo iniciar el pago');
    }

    final paymentSession = ShopPaymentSessionModel.fromJson(data);
    if (paymentSession.orderId.isEmpty || paymentSession.checkoutUrl.isEmpty) {
      throw const _ShopDaoException('No se pudo iniciar el pago');
    }

    return paymentSession;
  }

  String _functionErrorMessage(FunctionException error) {
    final details = error.details;
    if (details is Map<String, dynamic>) {
      final message = details['error'];
      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }
    if (details is String && details.trim().isNotEmpty) {
      return details;
    }
    if (error.reasonPhrase != null && error.reasonPhrase!.trim().isNotEmpty) {
      return error.reasonPhrase!;
    }

    return 'No se pudo iniciar la pasarela de pago (${error.status})';
  }

  Future<String?> _availableDiscountBonusId(String userId) async {
    final bonuses = await _client
        .from('user_discount_bonuses')
        .select('id')
        .eq('user_id', userId)
        .eq('status', 'available')
        .order('created_at', ascending: true)
        .limit(1);

    if (bonuses.isEmpty) return null;

    return bonuses.first['id'] as String;
  }

  Map<String, int> _normalizedOptions(
    ProductModel product,
    Map<String, int> selectedVarietyQuantities,
  ) {
    if (!product.isConfigurable) return const {};

    final availableVarietyIds = product.availableVarieties
        .map((variety) => variety.id)
        .toSet();

    final normalized = <String, int>{};
    for (final entry in selectedVarietyQuantities.entries) {
      if (entry.value <= 0 || !availableVarietyIds.contains(entry.key)) {
        continue;
      }

      normalized[entry.key] = entry.value;
    }

    return normalized;
  }

  Future<ProductCartItemModel?> _findMatchingProductCartItem({
    required String userId,
    required String productId,
    required Map<String, int> selectedVarietyQuantities,
  }) async {
    final data = await _client
        .from(_productCartItemsTable)
        .select(_productCartItemSelect)
        .eq('user_id', userId)
        .eq('product_id', productId)
        .order('created_at', ascending: true);

    final items = data
        .whereType<Map<String, dynamic>>()
        .map(ProductCartItemModel.fromJson)
        .toList(growable: false);

    for (final item in items) {
      if (_sameOptions(item, selectedVarietyQuantities)) return item;
    }

    return null;
  }

  bool _sameOptions(
    ProductCartItemModel item,
    Map<String, int> selectedVarietyQuantities,
  ) {
    if (item.options.length != selectedVarietyQuantities.length) return false;

    for (final option in item.options) {
      final varietyId = option.varietyId;
      if (varietyId == null) return false;
      if (selectedVarietyQuantities[varietyId] != option.quantity) {
        return false;
      }
    }

    return true;
  }

  Future<ProductCartItemModel?> _getProductCartItem(
    String productCartItemId,
  ) async {
    final data = await _client
        .from(_productCartItemsTable)
        .select(_productCartItemSelect)
        .eq('id', productCartItemId)
        .maybeSingle();

    if (data == null) return null;

    return ProductCartItemModel.fromJson(data);
  }

  Future<ProductModel?> _getProduct(String productId) async {
    final data = await _client
        .from('products')
        .select(_productSelect)
        .eq('id', productId)
        .maybeSingle();

    if (data == null) return null;

    return ProductModel.fromJson(data);
  }

  Future<ExperienceModel?> _getExperience(String experienceId) async {
    final data = await _client
        .from('experiences')
        .select(_experienceSelect)
        .eq('id', experienceId)
        .maybeSingle();

    if (data == null) return null;

    return ExperienceModel.fromJson(data);
  }

  Future<void> _insertExperienceMedia({
    required String experienceId,
    required List<_UploadedExperienceImage> images,
    required int startingOrder,
  }) async {
    if (images.isEmpty) return;

    await _client.from('experience_media').insert([
      for (var index = 0; index < images.length; index++)
        {
          'experience_id': experienceId,
          'url': images[index].url,
          'sort_order': startingOrder + index,
        },
    ]);
  }

  Future<void> _replaceExperienceMedia({
    required ExperienceModel experience,
    required List<String> retainedMediaIds,
    required List<_UploadedExperienceImage> newImages,
  }) async {
    final retainedIdSet = retainedMediaIds.toSet();
    final removedMedia = experience.media
        .where((media) => !retainedIdSet.contains(media.id))
        .toList(growable: false);

    if (removedMedia.isNotEmpty) {
      await _client
          .from('experience_media')
          .delete()
          .inFilter(
            'id',
            removedMedia.map((media) => media.id).toList(growable: false),
          );
    }

    final retainedMedia = experience.media
        .where((media) => retainedIdSet.contains(media.id))
        .toList(growable: false);

    for (var index = 0; index < retainedMedia.length; index++) {
      final media = retainedMedia[index];
      if (media.id.startsWith('legacy-image:')) {
        await _client.from('experience_media').insert({
          'experience_id': experience.id,
          'url': media.url,
          'sort_order': index,
        });
      } else {
        await _client
            .from('experience_media')
            .update({'sort_order': index})
            .eq('id', media.id);
      }
    }

    await _insertExperienceMedia(
      experienceId: experience.id,
      images: newImages,
      startingOrder: retainedMedia.length,
    );

    await _removeExperienceStoragePaths(
      removedMedia
          .map((media) => _experienceStoragePathFromPublicUrl(media.url))
          .whereType<String>()
          .toList(growable: false),
    );
  }

  Future<void> _replaceExperienceDates(
    String experienceId,
    List<DateTime> dates,
  ) async {
    await _client
        .from('experience_dates')
        .delete()
        .eq('experience_id', experienceId);

    if (dates.isEmpty) return;

    await _client
        .from('experience_dates')
        .insert(
          dates
              .map(
                (date) => {
                  'experience_id': experienceId,
                  'date_time': ExperienceDateTime.toStorageValue(date),
                },
              )
              .toList(growable: false),
        );
  }

  Future<void> _deleteExperienceCascade(String? experienceId) async {
    if (experienceId == null || experienceId.isEmpty) return;

    try {
      await _client
          .from('experience_dates')
          .delete()
          .eq('experience_id', experienceId);
      await _client
          .from('experience_media')
          .delete()
          .eq('experience_id', experienceId);
      await _client.from('experiences').delete().eq('id', experienceId);
    } catch (_) {
      return;
    }
  }

  String? _experienceDateOverlapMessage({
    required List<DateTime> dates,
    required int durationMinutes,
  }) {
    final normalizedDates =
        dates.map((date) => date.toLocal()).toList(growable: false)..sort();
    for (var index = 0; index < normalizedDates.length; index++) {
      final currentStart = normalizedDates[index];
      final currentEnd = currentStart.add(Duration(minutes: durationMinutes));

      for (
        var nextIndex = index + 1;
        nextIndex < normalizedDates.length;
        nextIndex++
      ) {
        final nextStart = normalizedDates[nextIndex];
        final nextEnd = nextStart.add(Duration(minutes: durationMinutes));
        if (_dateRangesOverlap(currentStart, currentEnd, nextStart, nextEnd)) {
          return 'Hay fechas de esta experiencia que se solapan entre sí';
        }
      }
    }

    return null;
  }

  bool _dateRangesOverlap(
    DateTime firstStart,
    DateTime firstEnd,
    DateTime secondStart,
    DateTime secondEnd,
  ) {
    return firstStart.isBefore(secondEnd) && secondStart.isBefore(firstEnd);
  }

  Future<void> _replaceProductVarieties(
    String productId,
    List<String> varietyNames,
  ) async {
    final normalizedNames = varietyNames
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toList(growable: false);
    final deduplicatedNames = <String>[];
    final seenNames = <String>{};
    for (final name in normalizedNames) {
      final key = name.toLowerCase();
      if (seenNames.add(key)) deduplicatedNames.add(name);
    }

    final existingVarieties = await _productVarietyRows(productId);
    final existingByName = {
      for (final variety in existingVarieties)
        variety.name.toLowerCase(): variety,
    };
    final referencedIds = await _referencedVarietyIds(
      existingVarieties.map((variety) => variety.id),
    );

    for (var index = 0; index < deduplicatedNames.length; index++) {
      final name = deduplicatedNames[index];
      final existing = existingByName[name.toLowerCase()];

      if (existing != null) {
        await _client
            .from('product_varieties')
            .update({'name': name, 'available': true, 'sort_order': index})
            .eq('id', existing.id);
        continue;
      }

      await _client.from('product_varieties').insert({
        'product_id': productId,
        'name': name,
        'available': true,
        'sort_order': index,
      });
    }

    final desiredKeys = deduplicatedNames
        .map((name) => name.toLowerCase())
        .toSet();
    for (final variety in existingVarieties) {
      if (desiredKeys.contains(variety.name.toLowerCase())) continue;

      if (referencedIds.contains(variety.id)) {
        await _client
            .from('product_varieties')
            .update({'available': false})
            .eq('id', variety.id);
      } else {
        await _client.from('product_varieties').delete().eq('id', variety.id);
      }
    }
  }

  Future<List<_ProductVarietyRow>> _productVarietyRows(String productId) async {
    final data = await _client
        .from('product_varieties')
        .select('id, name')
        .eq('product_id', productId);

    return data
        .whereType<Map<String, dynamic>>()
        .map(
          (item) => _ProductVarietyRow(
            id: item['id'] as String,
            name: item['name'] as String,
          ),
        )
        .toList(growable: false);
  }

  Future<Set<String>> _referencedVarietyIds(Iterable<String> varietyIds) async {
    final ids = varietyIds.toList(growable: false);
    if (ids.isEmpty) return const {};

    final cartOptions = await _client
        .from(_productCartItemOptionsTable)
        .select('variety_id')
        .inFilter('variety_id', ids);
    final orderOptions = await _client
        .from('order_item_options')
        .select('variety_id')
        .inFilter('variety_id', ids);

    return {
      ..._varietyIdsFromRows(cartOptions),
      ..._varietyIdsFromRows(orderOptions),
    };
  }

  Iterable<String> _varietyIdsFromRows(List<dynamic> rows) {
    return rows
        .whereType<Map<String, dynamic>>()
        .map((item) => item['variety_id'])
        .whereType<String>();
  }

  String? _currentUserId() => _client.auth.currentUser?.id;

  int _asInt(Object? value, {required int fallback}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? fallback;
    return fallback;
  }

  Future<_UploadedExperienceImage> _uploadExperienceImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final storagePath = _experienceStoragePath(fileName);

    await _client.storage
        .from(_experienceMediaBucket)
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentType(fileName),
            upsert: false,
          ),
        );

    final publicUrl = _client.storage
        .from(_experienceMediaBucket)
        .getPublicUrl(storagePath);

    return _UploadedExperienceImage(url: publicUrl, path: storagePath);
  }

  Future<_UploadedProductImage> _uploadProductImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final storagePath = _storagePath(fileName);

    await _client.storage
        .from(_productMediaBucket)
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentType(fileName),
            upsert: false,
          ),
        );

    final publicUrl = _client.storage
        .from(_productMediaBucket)
        .getPublicUrl(storagePath);

    return _UploadedProductImage(url: publicUrl, path: storagePath);
  }

  String _experienceStoragePath(String fileName) {
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final safeName = fileName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    final extension = _extension(fileName);

    return 'experiences/$timestamp-$safeName$extension';
  }

  String _storagePath(String fileName) {
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final safeName = fileName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    final extension = _extension(fileName);

    return 'products/$timestamp-$safeName$extension';
  }

  String _extension(String fileName) {
    final hasExtension = RegExp(r'\.[a-zA-Z0-9]+$').hasMatch(fileName);
    if (hasExtension) return '';

    return '.jpg';
  }

  String _contentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }

  String? _storagePathFromPublicUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    final marker = '/object/public/$_productMediaBucket/';
    final markerIndex = uri.path.indexOf(marker);
    if (markerIndex == -1) return null;

    final path = uri.path.substring(markerIndex + marker.length);
    if (path.isEmpty) return null;

    return Uri.decodeComponent(path);
  }

  String? _experienceStoragePathFromPublicUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    final marker = '/object/public/$_experienceMediaBucket/';
    final markerIndex = uri.path.indexOf(marker);
    if (markerIndex == -1) return null;

    final path = uri.path.substring(markerIndex + marker.length);
    if (path.isEmpty) return null;

    return Uri.decodeComponent(path);
  }

  Future<void> _removeStoragePaths(List<String> paths) async {
    if (paths.isEmpty) return;

    try {
      await _client.storage.from(_productMediaBucket).remove(paths);
    } catch (_) {
      return;
    }
  }

  Future<void> _removeExperienceStoragePaths(List<String> paths) async {
    if (paths.isEmpty) return;

    try {
      await _client.storage.from(_experienceMediaBucket).remove(paths);
    } catch (_) {
      return;
    }
  }
}

class _UploadedProductImage {
  const _UploadedProductImage({required this.url, required this.path});

  final String url;
  final String path;
}

class _UploadedExperienceImage {
  const _UploadedExperienceImage({required this.url, required this.path});

  final String url;
  final String path;
}

class _PendingPaymentOrder {
  const _PendingPaymentOrder({required this.id});

  final String id;
}

class _ProductVarietyRow {
  const _ProductVarietyRow({required this.id, required this.name});

  final String id;
  final String name;
}

class _ShopDaoException implements Exception {
  const _ShopDaoException(this.message);

  final String message;
}
