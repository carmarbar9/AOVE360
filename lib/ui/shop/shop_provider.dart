import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:aove360/data/models/entities/experience_cart_item_model.dart';
import 'package:aove360/data/models/entities/experience_date_model.dart';
import 'package:aove360/data/models/entities/experience_image_upload_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/models/entities/experience_reservation_request_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/models/entities/shop_payment_session_model.dart';
import 'package:aove360/data/models/entities/shop_order_request_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/shop_repository.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/utils/experience_schedule.dart';
import 'package:aove360/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum ShopTab { products, experiences }

class ShopProvider extends ChangeNotifier {
  ShopProvider({ShopRepository? repository}) : _repository = repository;

  static const List<String> productTypeOptions = [
    'Botellas',
    'Latas',
    'Estuches de botellas',
    'Estuches de latas',
  ];
  static const List<String> configurableVarietyOptions = [
    'Manzanilla',
    'Picual',
    'Blend',
    'Coupage',
    'Cobrançosa',
    'Arbequina',
  ];
  static const double freeShippingThreshold = 180;
  static const double shippingCost = 12;
  static const int discountBonusPercent = 10;
  static const double discountBonusRate = 0.10;
  static const String defaultOrderCountry = 'España';
  static const Duration _realtimeRefreshDebounce = Duration(milliseconds: 350);

  ShopRepository? _repository;

  ShopRepository get _shop => _repository ??= ShopRepository();

  bool isLoading = false;
  bool isLoadingProducts = false;
  bool isLoadingCart = false;
  bool isAddingToCart = false;
  bool isUpdatingCart = false;
  bool isCreatingOrder = false;
  bool isCreatingExperienceReservation = false;
  bool isSavingProduct = false;
  bool isDeletingProduct = false;
  bool isLoadingExperiences = false;
  bool isSavingExperience = false;
  bool isDeletingExperience = false;
  String? error;
  String? productsError;
  String? cartError;
  String? experiencesError;

  String? role;
  String? userEmail;
  List<ProductModel> products = const [];
  List<ExperienceModel> experiences = const [];
  List<ProductCartItemModel> productCartItems = const [];
  List<ExperienceCartItemModel> experienceCartItems = const [];
  Map<String, int> reservedPeopleByExperienceDate = const {};
  int availableDiscountBonuses = 0;
  bool isEnglish = false;
  bool useDiscountBonus = false;
  ShopTab selectedShopTab = ShopTab.products;
  String? selectedProductType;
  String? selectedExperienceId;

  bool _isInitialized = false;
  bool _hasLoadedProducts = false;
  bool _hasLoadedExperiences = false;
  bool _hasLoadedCart = false;
  bool _hasLoadedExperienceCart = false;
  bool _isDisposed = false;
  RealtimeChannel? _shopRealtimeChannel;
  Timer? _productsRealtimeDebounce;
  Timer? _experiencesRealtimeDebounce;
  Timer? _experienceAvailabilityRealtimeDebounce;
  Timer? _productCartRealtimeDebounce;
  Timer? _experienceCartRealtimeDebounce;

  bool get isInitialized => _isInitialized;

  bool get isAdmin => role?.toLowerCase() == 'admin';

  void setLanguage({required bool isEnglish}) {
    if (this.isEnglish == isEnglish) return;

    this.isEnglish = isEnglish;
    products = products.toList(growable: false)..sort(_compareProducts);
    experiences = experiences.toList(growable: false)
      ..sort(_compareExperiences);
    _notifyIfAlive();
  }

  List<String> get productTypes {
    final extraTypes =
        _visibleProducts
            .map((product) => product.type.trim())
            .where((type) => type.isNotEmpty)
            .where((type) => !productTypeOptions.contains(type))
            .toSet()
            .toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    return [...productTypeOptions, ...extraTypes];
  }

  List<ProductModel> get filteredProducts {
    final selectedType = selectedProductType;
    final sourceProducts = _visibleProducts;
    if (selectedType == null) return sourceProducts;

    return sourceProducts
        .where((product) => product.type == selectedType)
        .toList(growable: false);
  }

  List<String> get experienceNames {
    return _visibleExperiences
        .map((experience) => experience.name)
        .toList(growable: false);
  }

  String localizedProductType(String type, bool isEnglish) {
    for (final product in _visibleProducts) {
      if (product.type == type) return product.localizedType(isEnglish);
    }

    return type;
  }

  ExperienceModel? get selectedExperience {
    final selectedId = selectedExperienceId;
    final sourceExperiences = _visibleExperiences;
    if (selectedId == null || sourceExperiences.isEmpty) return null;

    for (final experience in sourceExperiences) {
      if (experience.id == selectedId) return experience;
    }

    return null;
  }

  List<ExperienceModel> get filteredExperiences {
    final selected = selectedExperience;
    if (selected == null) return const [];

    return [selected];
  }

  List<ProductModel> get _visibleProducts {
    if (isAdmin) return products;

    return products
        .where((product) => product.available)
        .toList(growable: false);
  }

  List<ExperienceModel> get _visibleExperiences {
    return experiences;
  }

  int get productCartItemCount {
    return productCartItems.fold(0, (total, item) => total + item.quantity);
  }

  int get experienceCartItemCount => experienceCartItems.length;

  bool get canCheckout {
    return productCartItems.isNotEmpty && cartAvailabilityError == null;
  }

  String? get cartAvailabilityError {
    for (final item in productCartItems) {
      final message = productCartItemAvailabilityMessage(item);
      if (message != null) return message;
    }

    return null;
  }

  double get subtotal {
    return productCartItems.fold(0, (total, item) => total + item.totalPrice);
  }

  bool get hasShippingCost {
    return productCartItems.isNotEmpty && subtotal < freeShippingThreshold;
  }

  double get currentShippingCost {
    return hasShippingCost ? shippingCost : 0;
  }

  bool get canUseDiscountBonus {
    return availableDiscountBonuses > 0 && canCheckout;
  }

  double get discountAmount {
    if (!useDiscountBonus || !canUseDiscountBonus) return 0;

    return subtotal * discountBonusRate;
  }

  double get finalPrice {
    final discountedSubtotal = subtotal - discountAmount;

    return discountedSubtotal + currentShippingCost;
  }

  int get pointsToEarn {
    return finalPrice.floor();
  }

  bool get canCheckoutExperiences {
    return experienceCartItems.isNotEmpty &&
        experienceCartAvailabilityError == null;
  }

  String? get experienceCartAvailabilityError {
    for (final item in experienceCartItems) {
      final message = experienceCartItemAvailabilityMessage(item);
      if (message != null) return message;
    }

    return null;
  }

  double get experienceSubtotal {
    return experienceCartItems.fold(0, (total, item) => total + item.subtotal);
  }

  bool get canUseExperienceDiscountBonus {
    return availableDiscountBonuses > 0 && canCheckoutExperiences;
  }

  double get experienceDiscountAmount {
    if (!useDiscountBonus || !canUseExperienceDiscountBonus) return 0;

    return experienceSubtotal * discountBonusRate;
  }

  double get experienceFinalPrice {
    return experienceSubtotal - experienceDiscountAmount;
  }

  int get experiencePointsToEarn {
    return experienceFinalPrice.floor();
  }

  void initialize(SessionProvider session) {
    if (_isInitialized) return;

    _isInitialized = true;
    _loadFromSession(session);
    if (error != null) return;

    _startRealtimeSubscriptions(session.profile?.id);
    unawaited(loadProducts());
    unawaited(loadExperiences());
    if (!isAdmin) {
      unawaited(loadCart());
      unawaited(loadExperienceCart());
      unawaited(loadAvailableDiscountBonuses());
    }
  }

  void setProductType(String? type) {
    if (selectedProductType == type) return;

    selectedProductType = type;
    notifyListeners();
  }

  void setShopTab(ShopTab tab) {
    if (selectedShopTab == tab) return;

    selectedShopTab = tab;
    notifyListeners();
  }

  void setExperience(String? experienceId) {
    if (selectedExperienceId == experienceId) return;

    selectedExperienceId = experienceId;
    notifyListeners();
  }

  Future<void> refresh() async {
    await loadProducts(forceRefresh: true);
    await loadExperiences(forceRefresh: true);
    if (!isAdmin) {
      await loadCart(forceRefresh: true);
      await loadExperienceCart(forceRefresh: true);
      await loadAvailableDiscountBonuses();
    }
  }

  Future<void> loadProducts({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (!forceRefresh && _hasLoadedProducts) return;

    _hasLoadedProducts = true;
    productsError = null;
    if (showLoading) {
      isLoadingProducts = true;
      _notifyIfAlive();
    }

    try {
      final result = await _shop.getProducts(includeUnavailable: true);

      switch (result) {
        case BaseResultSuccess(data: final productData):
          products = productData.toList(growable: false)
            ..sort(_compareProducts);
          if (selectedProductType != null &&
              !productTypes.contains(selectedProductType)) {
            selectedProductType = null;
          }
          productsError = null;
        case BaseResultError(:final message):
          productsError = message;
      }
    } catch (_) {
      productsError = 'No se pudieron cargar los productos';
    } finally {
      if (showLoading) {
        isLoadingProducts = false;
      }
      _notifyIfAlive();
    }
  }

  Future<void> loadExperiences({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (!forceRefresh && _hasLoadedExperiences) return;

    _hasLoadedExperiences = true;
    experiencesError = null;
    if (showLoading) {
      isLoadingExperiences = true;
      _notifyIfAlive();
    }

    try {
      final result = await _shop.getExperiences();

      switch (result) {
        case BaseResultSuccess(data: final experienceData):
          experiences = experienceData.toList(growable: false)
            ..sort(_compareExperiences);
          _syncSelectedExperience();
          experiencesError = null;
          if (!isAdmin) {
            await loadExperienceAvailability(showLoading: false);
          }
        case BaseResultError(:final message):
          experiencesError = message;
      }
    } catch (_) {
      experiencesError = 'No se pudieron cargar las experiencias';
    } finally {
      if (showLoading) {
        isLoadingExperiences = false;
      }
      _notifyIfAlive();
    }
  }

  Future<void> loadCart({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (isAdmin || (!forceRefresh && _hasLoadedCart)) return;

    _hasLoadedCart = true;
    cartError = null;
    if (showLoading) {
      isLoadingCart = true;
      _notifyIfAlive();
    }

    try {
      final result = await _shop.getProductCartItems();

      switch (result) {
        case BaseResultSuccess(data: final itemData):
          productCartItems = itemData;
          cartError = null;
        case BaseResultError(:final message):
          cartError = message;
      }
    } catch (_) {
      cartError = 'No se pudo cargar el carrito';
    } finally {
      if (showLoading) {
        isLoadingCart = false;
      }
      _notifyIfAlive();
    }
  }

  Future<void> loadExperienceCart({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (isAdmin || (!forceRefresh && _hasLoadedExperienceCart)) return;

    _hasLoadedExperienceCart = true;
    cartError = null;
    if (showLoading) {
      isLoadingCart = true;
      _notifyIfAlive();
    }

    try {
      final result = await _shop.getExperienceCartItems();

      switch (result) {
        case BaseResultSuccess(data: final itemData):
          experienceCartItems = itemData;
          cartError = null;
        case BaseResultError(:final message):
          cartError = message;
      }
    } catch (_) {
      cartError = 'No se pudo cargar el carrito';
    } finally {
      if (showLoading) {
        isLoadingCart = false;
      }
      _notifyIfAlive();
    }
  }

  Future<void> loadExperienceAvailability({bool showLoading = true}) async {
    if (isAdmin) return;

    try {
      final result = await _shop.getExperienceReservedPeople();

      switch (result) {
        case BaseResultSuccess(data: final reservedPeople):
          reservedPeopleByExperienceDate = reservedPeople;
        case BaseResultError(:final message):
          experiencesError = message;
      }
    } catch (_) {
      experiencesError = 'No se pudo cargar la disponibilidad';
    }

    _notifyIfAlive();
  }

  Future<void> loadAvailableDiscountBonuses() async {
    if (isAdmin) return;

    try {
      final result = await _shop.getAvailableDiscountBonuses();

      switch (result) {
        case BaseResultSuccess(data: final count):
          availableDiscountBonuses = count;
          if (count <= 0) useDiscountBonus = false;
        case BaseResultError():
          availableDiscountBonuses = 0;
          useDiscountBonus = false;
      }
    } catch (_) {
      availableDiscountBonuses = 0;
      useDiscountBonus = false;
    }

    _notifyIfAlive();
  }

  void setUseDiscountBonus(bool value) {
    final nextValue =
        value && (canUseDiscountBonus || canUseExperienceDiscountBonus);
    if (useDiscountBonus == nextValue) return;

    useDiscountBonus = nextValue;
    notifyListeners();
  }

  Future<BaseResult<void>> addProductToCart(
    ProductModel product, {
    Map<String, int> selectedVarietyQuantities = const {},
  }) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');
    if (!product.available) {
      return const BaseResultError('Producto no disponible');
    }
    final configurationError = _validateProductConfiguration(
      product,
      selectedVarietyQuantities,
    );
    if (configurationError != null) return BaseResultError(configurationError);

    isAddingToCart = true;
    cartError = null;
    _notifyIfAlive();

    final result = await _shop.addProductToCart(
      product,
      selectedVarietyQuantities,
    );

    switch (result) {
      case BaseResultSuccess(data: final item):
        _upsertProductCartItem(item);
        isAddingToCart = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        cartError = message;
        isAddingToCart = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> updateProductCartItemQuantity(
    ProductCartItemModel item,
    int quantity,
  ) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');
    if (quantity <= 0) return removeProductCartItem(item);
    if (quantity > item.quantity) {
      final availabilityError = productCartItemAvailabilityMessage(item);
      if (availabilityError != null) return BaseResultError(availabilityError);
    }

    isUpdatingCart = true;
    cartError = null;
    _notifyIfAlive();

    final result = await _shop.updateProductCartItemQuantity(
      productCartItemId: item.id,
      quantity: quantity,
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedItem):
        _upsertProductCartItem(updatedItem);
        isUpdatingCart = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        cartError = message;
        isUpdatingCart = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> removeProductCartItem(
    ProductCartItemModel item,
  ) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');

    isUpdatingCart = true;
    cartError = null;
    _notifyIfAlive();

    final result = await _shop.removeProductCartItem(item.id);

    switch (result) {
      case BaseResultSuccess():
        productCartItems = productCartItems
            .where((cartItem) => cartItem.id != item.id)
            .toList(growable: false);
        if (productCartItems.isEmpty && experienceCartItems.isEmpty) {
          useDiscountBonus = false;
        }
        isUpdatingCart = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        cartError = message;
        isUpdatingCart = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> addExperienceToCart({
    required ExperienceModel experience,
    required String experienceDateId,
    required int peopleCount,
  }) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = validateExperienceSelection(
      experience: experience,
      experienceDateId: experienceDateId,
      peopleCount: peopleCount,
    );
    if (validationError != null) return BaseResultError(validationError);

    isAddingToCart = true;
    cartError = null;
    _notifyIfAlive();

    final result = await _shop.addExperienceToCart(
      experienceDateId: experienceDateId,
      peopleCount: peopleCount,
    );

    switch (result) {
      case BaseResultSuccess(data: final item):
        _upsertExperienceCartItem(item);
        isAddingToCart = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        cartError = message;
        isAddingToCart = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> updateExperienceCartItemPeopleCount(
    ExperienceCartItemModel item,
    int peopleCount,
  ) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');
    if (peopleCount <= 0) return removeExperienceCartItem(item);

    final validationError = validateExperienceSelection(
      experience: item.experience,
      experienceDateId: item.experienceDateId,
      peopleCount: peopleCount,
      excludeCartItemId: item.id,
    );
    if (validationError != null) return BaseResultError(validationError);

    isUpdatingCart = true;
    cartError = null;
    _notifyIfAlive();

    final result = await _shop.updateExperienceCartItemPeopleCount(
      experienceCartItemId: item.id,
      peopleCount: peopleCount,
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedItem):
        _upsertExperienceCartItem(updatedItem);
        isUpdatingCart = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        cartError = message;
        isUpdatingCart = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> removeExperienceCartItem(
    ExperienceCartItemModel item,
  ) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');

    isUpdatingCart = true;
    cartError = null;
    _notifyIfAlive();

    final result = await _shop.removeExperienceCartItem(item.id);

    switch (result) {
      case BaseResultSuccess():
        experienceCartItems = experienceCartItems
            .where((cartItem) => cartItem.id != item.id)
            .toList(growable: false);
        if (productCartItems.isEmpty && experienceCartItems.isEmpty) {
          useDiscountBonus = false;
        }
        isUpdatingCart = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        cartError = message;
        isUpdatingCart = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<ShopPaymentSessionModel>> createOrder(
    ShopCheckoutFormData formData,
  ) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');
    if (productCartItems.isEmpty) {
      return const BaseResultError('El carrito está vacío');
    }

    final availabilityError = await _refreshAndValidateCartAvailability();
    if (availabilityError != null) {
      cartError = availabilityError;
      _notifyIfAlive();
      return BaseResultError(availabilityError);
    }

    final validationError = _validateCheckoutForm(formData);
    if (validationError != null) return BaseResultError(validationError);

    isCreatingOrder = true;
    cartError = null;
    _notifyIfAlive();

    final request = ShopOrderRequestModel(
      productCartItems: productCartItems,
      subtotal: subtotal,
      shippingCost: currentShippingCost,
      discountAmount: discountAmount,
      finalPrice: finalPrice,
      pointsGiven: pointsToEarn,
      useDiscountBonus: useDiscountBonus,
      fullName: formData.fullName,
      email: formData.email,
      address: formData.address,
      city: formData.city,
      postalCode: formData.postalCode,
      province: formData.province,
      country: formData.country,
      phoneNumber: formData.phoneNumber,
    );

    final result = await _shop.createOrder(request, isEnglish: isEnglish);

    switch (result) {
      case BaseResultSuccess(data: final paymentSession):
        isCreatingOrder = false;
        _notifyIfAlive();
        return BaseResultSuccess(paymentSession);
      case BaseResultError(:final message):
        cartError = message;
        isCreatingOrder = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<ShopPaymentSessionModel>> createExperienceReservation(
    ShopExperienceCheckoutFormData formData,
  ) async {
    if (isAdmin) return const BaseResultError('Acción no permitida');
    if (experienceCartItems.isEmpty) {
      return const BaseResultError('El carrito de experiencias está vacío');
    }

    await loadExperienceAvailability(showLoading: false);
    final availabilityError = experienceCartAvailabilityError;
    if (availabilityError != null) {
      cartError = availabilityError;
      _notifyIfAlive();
      return BaseResultError(availabilityError);
    }

    final validationError = _validateExperienceCheckoutForm(formData);
    if (validationError != null) return BaseResultError(validationError);

    isCreatingExperienceReservation = true;
    cartError = null;
    _notifyIfAlive();

    final request = ExperienceReservationRequestModel(
      cartItems: experienceCartItems,
      subtotal: experienceSubtotal,
      discountAmount: experienceDiscountAmount,
      finalPrice: experienceFinalPrice,
      pointsGiven: experiencePointsToEarn,
      useDiscountBonus: useDiscountBonus,
      fullName: formData.fullName,
      email: formData.email,
      phoneNumber: formData.phoneNumber,
      notes: formData.notes,
    );

    final result = await _shop.createExperienceReservation(
      request,
      isEnglish: isEnglish,
    );

    switch (result) {
      case BaseResultSuccess(data: final paymentSession):
        isCreatingExperienceReservation = false;
        _notifyIfAlive();
        return BaseResultSuccess(paymentSession);
      case BaseResultError(:final message):
        cartError = message;
        isCreatingExperienceReservation = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  String? productCartItemAvailabilityMessage(ProductCartItemModel item) {
    if (!item.product.available) {
      return '"${item.product.name}" ya no está disponible. Quítalo del carrito para continuar.';
    }

    if (!item.product.isConfigurable || item.options.isEmpty) return null;

    final availableVarietyIds = item.product.availableVarieties
        .map((variety) => variety.id)
        .toSet();
    for (final option in item.options) {
      final varietyId = option.varietyId;
      if (varietyId == null || !availableVarietyIds.contains(varietyId)) {
        final varietyName = option.varietyName.trim().isEmpty
            ? 'Una variedad'
            : '"${option.varietyName}"';
        return '$varietyName ya no está disponible en "${item.product.name}". Quita ese producto del carrito para continuar.';
      }
    }

    return null;
  }

  String? experienceCartItemAvailabilityMessage(ExperienceCartItemModel item) {
    return validateExperienceSelection(
      experience: item.experience,
      experienceDateId: item.experienceDateId,
      peopleCount: item.peopleCount,
      excludeCartItemId: item.id,
    );
  }

  String? validateExperienceSelection({
    required ExperienceModel experience,
    required String experienceDateId,
    required int peopleCount,
    String? excludeCartItemId,
  }) {
    final selectedDate = _experienceDateForId(experience, experienceDateId);
    final minPeople = effectiveExperienceMinPeople(experience);
    final maxPeople = maxSelectablePeopleForDate(
      experience: experience,
      experienceDateId: experienceDateId,
      excludeCartItemId: excludeCartItemId,
    );

    if (selectedDate == null) {
      return 'Selecciona una fecha valida';
    }
    if (!isExperienceDateReservable(selectedDate.dateTime)) {
      return 'Ese turno ya no se puede reservar';
    }
    if (maxPeople < minPeople) {
      return 'No quedan plazas suficientes para esa fecha';
    }
    if (peopleCount < minPeople) {
      return 'La reserva mínima es de $minPeople personas';
    }
    if (peopleCount > maxPeople) {
      return 'Solo quedan $maxPeople plazas para esa fecha';
    }

    return null;
  }

  int effectiveExperienceMinPeople(ExperienceModel experience) {
    return experience.minPeople;
  }

  int effectiveExperienceMaxPeople(ExperienceModel experience) {
    return experience.maxPeople;
  }

  int reservedPeopleForDate(String experienceDateId) {
    return reservedPeopleByExperienceDate[experienceDateId] ?? 0;
  }

  int cartPeopleForDate(String experienceDateId, {String? excludeCartItemId}) {
    return experienceCartItems
        .where(
          (item) =>
              item.experienceDateId == experienceDateId &&
              item.id != excludeCartItemId,
        )
        .fold(0, (total, item) => total + item.peopleCount);
  }

  int maxSelectablePeopleForDate({
    required ExperienceModel experience,
    required String experienceDateId,
    String? excludeCartItemId,
  }) {
    final selectedDate = _experienceDateForId(experience, experienceDateId);
    if (selectedDate == null ||
        !isExperienceDateReservable(selectedDate.dateTime)) {
      return 0;
    }

    final capacity = effectiveExperienceMaxPeople(experience);
    final unavailable =
        reservedPeopleForDate(experienceDateId) +
        cartPeopleForDate(
          experienceDateId,
          excludeCartItemId: excludeCartItemId,
        );

    return math.max(0, capacity - unavailable);
  }

  List<int> selectablePeopleCounts({
    required ExperienceModel experience,
    required String experienceDateId,
    String? excludeCartItemId,
  }) {
    final minPeople = effectiveExperienceMinPeople(experience);
    final maxPeople = maxSelectablePeopleForDate(
      experience: experience,
      experienceDateId: experienceDateId,
      excludeCartItemId: excludeCartItemId,
    );
    if (maxPeople < minPeople) return const [];

    return [for (var people = minPeople; people <= maxPeople; people++) people];
  }

  bool hasReservableExperienceDates(ExperienceModel experience) {
    return experience.dates.any((date) {
      if (!isExperienceDateReservable(date.dateTime)) return false;
      final people = selectablePeopleCounts(
        experience: experience,
        experienceDateId: date.id,
      );
      return people.isNotEmpty;
    });
  }

  bool isExperienceDateReservable(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateDay = DateTime(dateTime.year, dateTime.month, dateTime.day);

    return dateDay.isAfter(today);
  }

  ExperienceDateModel? _experienceDateForId(
    ExperienceModel experience,
    String experienceDateId,
  ) {
    for (final date in experience.dates) {
      if (date.id == experienceDateId) return date;
    }

    return null;
  }

  Future<String?> _refreshAndValidateCartAvailability() async {
    final result = await _shop.getProductCartItems();

    switch (result) {
      case BaseResultSuccess(data: final itemData):
        productCartItems = itemData;
        if (productCartItems.isEmpty && experienceCartItems.isEmpty) {
          useDiscountBonus = false;
        }
        final availabilityError = cartAvailabilityError;
        if (availabilityError != null) useDiscountBonus = false;
        return availabilityError;
      case BaseResultError():
        return 'No se pudo validar la disponibilidad del carrito';
    }
  }

  Future<BaseResult<void>> createProduct({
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
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = _validateProductData(
      name: name,
      description: description,
      price: price,
      type: type,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
      varietyNames: varietyNames,
    );
    if (validationError != null) return BaseResultError(validationError);
    if (imageBytes.isEmpty) {
      return const BaseResultError('Selecciona una imagen');
    }

    isSavingProduct = true;
    productsError = null;
    _notifyIfAlive();

    final result = await _shop.createProduct(
      name: name.trim(),
      description: description.trim(),
      price: price,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
      type: type.trim(),
      available: available,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
      varietyNames: varietyNames,
    );

    switch (result) {
      case BaseResultSuccess(data: final product):
        products = [product, ...products]..sort(_compareProducts);
        isSavingProduct = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        productsError = message;
        isSavingProduct = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> updateProduct({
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
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = _validateProductData(
      name: name,
      description: description,
      price: price,
      type: type,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
      varietyNames: varietyNames,
    );
    if (validationError != null) return BaseResultError(validationError);
    if ((imageBytes == null) != (imageFileName == null)) {
      return const BaseResultError('No se pudo leer la imagen seleccionada');
    }

    isSavingProduct = true;
    productsError = null;
    _notifyIfAlive();

    final result = await _shop.updateProduct(
      product: product,
      name: name.trim(),
      description: description.trim(),
      price: price,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
      type: type.trim(),
      available: available,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
      varietyNames: varietyNames,
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedProduct):
        products =
            products
                .map(
                  (item) =>
                      item.id == updatedProduct.id ? updatedProduct : item,
                )
                .toList(growable: false)
              ..sort(_compareProducts);
        isSavingProduct = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        productsError = message;
        isSavingProduct = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> deleteProduct(ProductModel product) async {
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    isDeletingProduct = true;
    productsError = null;
    _notifyIfAlive();

    final result = await _shop.deleteProduct(product);

    switch (result) {
      case BaseResultSuccess():
        await loadProducts(forceRefresh: true, showLoading: false);
        isDeletingProduct = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        productsError = message;
        isDeletingProduct = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> createExperience({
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
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = _validateExperienceData(
      name: name,
      description: description,
      location: location,
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      imageCount: images.length,
      dates: dates,
    );
    if (validationError != null) return BaseResultError(validationError);

    isSavingExperience = true;
    experiencesError = null;
    _notifyIfAlive();

    final result = await _shop.createExperience(
      name: name.trim(),
      description: description.trim(),
      location: location.trim(),
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      images: images,
      dates: ExperienceSchedule.normalizeDates(dates),
    );

    switch (result) {
      case BaseResultSuccess(data: final experience):
        experiences = [experience, ...experiences]..sort(_compareExperiences);
        selectedExperienceId = experience.id;
        isSavingExperience = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        experiencesError = message;
        isSavingExperience = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> updateExperience({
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
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = _validateExperienceData(
      name: name,
      description: description,
      location: location,
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      imageCount: retainedMediaIds.length + newImages.length,
      dates: dates,
    );
    if (validationError != null) return BaseResultError(validationError);

    isSavingExperience = true;
    experiencesError = null;
    _notifyIfAlive();

    final result = await _shop.updateExperience(
      experience: experience,
      name: name.trim(),
      description: description.trim(),
      location: location.trim(),
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      retainedMediaIds: retainedMediaIds,
      newImages: newImages,
      dates: ExperienceSchedule.normalizeDates(dates),
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedExperience):
        experiences =
            experiences
                .map(
                  (item) => item.id == updatedExperience.id
                      ? updatedExperience
                      : item,
                )
                .toList(growable: false)
              ..sort(_compareExperiences);
        selectedExperienceId = updatedExperience.id;
        isSavingExperience = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        experiencesError = message;
        isSavingExperience = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> deleteExperience(ExperienceModel experience) async {
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    isDeletingExperience = true;
    experiencesError = null;
    _notifyIfAlive();

    final result = await _shop.deleteExperience(experience);

    switch (result) {
      case BaseResultSuccess():
        await loadExperiences(forceRefresh: true, showLoading: false);
        isDeletingExperience = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        experiencesError = message;
        isDeletingExperience = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _productsRealtimeDebounce?.cancel();
    _experiencesRealtimeDebounce?.cancel();
    _experienceAvailabilityRealtimeDebounce?.cancel();
    _productCartRealtimeDebounce?.cancel();
    _experienceCartRealtimeDebounce?.cancel();
    _removeRealtimeSubscriptions();
    super.dispose();
  }

  void _loadFromSession(SessionProvider session) {
    try {
      isLoading = true;
      error = null;

      if (session.profile == null) {
        error = 'Perfil no disponible';
        return;
      }

      role = session.profile!.role;
      userEmail = session.email ?? session.profile!.email;
    } catch (_) {
      error = 'Error cargando tienda';
    } finally {
      isLoading = false;
      _notifyIfAlive();
    }
  }

  void _upsertProductCartItem(ProductCartItemModel item) {
    final existingIndex = productCartItems.indexWhere(
      (cartItem) => cartItem.id == item.id,
    );

    if (existingIndex == -1) {
      productCartItems = [...productCartItems, item];
      return;
    }

    productCartItems = [
      for (var index = 0; index < productCartItems.length; index++)
        index == existingIndex ? item : productCartItems[index],
    ];
  }

  void _upsertExperienceCartItem(ExperienceCartItemModel item) {
    final existingIndex = experienceCartItems.indexWhere(
      (cartItem) => cartItem.id == item.id,
    );

    if (existingIndex == -1) {
      final matchingDateIndex = experienceCartItems.indexWhere(
        (cartItem) => cartItem.experienceDateId == item.experienceDateId,
      );
      if (matchingDateIndex == -1) {
        experienceCartItems = [...experienceCartItems, item];
        return;
      }

      experienceCartItems = [
        for (var index = 0; index < experienceCartItems.length; index++)
          index == matchingDateIndex ? item : experienceCartItems[index],
      ];
      return;
    }

    experienceCartItems = [
      for (var index = 0; index < experienceCartItems.length; index++)
        index == existingIndex ? item : experienceCartItems[index],
    ];
  }

  void _startRealtimeSubscriptions(String? userId) {
    if (_shopRealtimeChannel != null) return;

    var channel = Supabase.instance.client.channel('shop-products-realtime');

    channel = channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'products',
      callback: (_) => _scheduleProductsRealtimeRefresh(),
    );

    channel = channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'product_varieties',
      callback: (_) => _scheduleProductsRealtimeRefresh(),
    );

    channel = channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'experiences',
      callback: (_) => _scheduleExperiencesRealtimeRefresh(),
    );

    channel = channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'experience_dates',
      callback: (_) => _scheduleExperiencesRealtimeRefresh(),
    );

    channel = channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'experience_media',
      callback: (_) => _scheduleExperiencesRealtimeRefresh(),
    );

    if (!isAdmin && userId != null) {
      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'product_cart_items',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (_) => _scheduleCartRealtimeRefresh(),
      );

      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'product_cart_item_options',
        callback: (payload) {
          if (_productCartItemOptionBelongsToCurrentCart(payload)) {
            _scheduleCartRealtimeRefresh();
          }
        },
      );

      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'experience_cart_items',
        filter: PostgresChangeFilter(
          type: PostgresChangeFilterType.eq,
          column: 'user_id',
          value: userId,
        ),
        callback: (_) => _scheduleExperienceCartRealtimeRefresh(),
      );

      channel = channel.onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: 'experience_reservations',
        callback: (_) => _scheduleExperienceAvailabilityRealtimeRefresh(),
      );
    }

    _shopRealtimeChannel = channel.subscribe();
  }

  bool _productCartItemOptionBelongsToCurrentCart(
    PostgresChangePayload payload,
  ) {
    final productCartItemId =
        payload.newRecord['product_cart_item_id'] ??
        payload.oldRecord['product_cart_item_id'];
    if (productCartItemId is! String || productCartItemId.isEmpty) {
      return false;
    }

    return productCartItems.any((item) => item.id == productCartItemId);
  }

  void _removeRealtimeSubscriptions() {
    final channel = _shopRealtimeChannel;
    if (channel == null) return;

    _shopRealtimeChannel = null;
    unawaited(Supabase.instance.client.removeChannel(channel));
  }

  void _scheduleProductsRealtimeRefresh() {
    final shouldRefreshProducts = _hasLoadedProducts;
    final shouldRefreshCart = !isAdmin && _hasLoadedCart;
    if (_isDisposed || (!shouldRefreshProducts && !shouldRefreshCart)) return;

    _productsRealtimeDebounce?.cancel();
    _productsRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      if (shouldRefreshProducts) {
        unawaited(loadProducts(forceRefresh: true, showLoading: false));
      }
      if (shouldRefreshCart) {
        unawaited(loadCart(forceRefresh: true, showLoading: false));
      }
    });
  }

  void _scheduleExperiencesRealtimeRefresh() {
    final shouldRefreshExperiences = _hasLoadedExperiences;
    final shouldRefreshCart = !isAdmin && _hasLoadedExperienceCart;
    if (_isDisposed || (!shouldRefreshExperiences && !shouldRefreshCart)) {
      return;
    }

    _experiencesRealtimeDebounce?.cancel();
    _experiencesRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      if (shouldRefreshExperiences) {
        unawaited(loadExperiences(forceRefresh: true, showLoading: false));
      }
      if (shouldRefreshCart) {
        unawaited(loadExperienceCart(forceRefresh: true, showLoading: false));
      }
    });
  }

  void _scheduleExperienceCartRealtimeRefresh() {
    if (_isDisposed || !_hasLoadedExperienceCart || isAdmin) return;

    _experienceCartRealtimeDebounce?.cancel();
    _experienceCartRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      unawaited(loadExperienceCart(forceRefresh: true, showLoading: false));
    });
  }

  void _scheduleExperienceAvailabilityRealtimeRefresh() {
    if (_isDisposed || isAdmin) return;

    _experienceAvailabilityRealtimeDebounce?.cancel();
    _experienceAvailabilityRealtimeDebounce = Timer(
      _realtimeRefreshDebounce,
      () {
        if (_isDisposed) return;

        unawaited(loadExperienceAvailability(showLoading: false));
      },
    );
  }

  void _scheduleCartRealtimeRefresh() {
    if (_isDisposed || !_hasLoadedCart || isAdmin) return;

    _productCartRealtimeDebounce?.cancel();
    _productCartRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      unawaited(loadCart(forceRefresh: true, showLoading: false));
    });
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String? _validateProductData({
    required String name,
    required String description,
    required double price,
    required String type,
    required bool isConfigurable,
    required int? configurationSlots,
    required List<String> varietyNames,
  }) {
    if (name.trim().isEmpty) return 'El nombre no puede estar vacío';
    if (description.trim().isEmpty) {
      return 'La descripción no puede estar vacía';
    }
    if (type.trim().isEmpty) return 'El tipo no puede estar vacío';
    if (!productTypeOptions.contains(type.trim())) {
      return 'Selecciona un tipo de producto válido';
    }
    if (price < 0) return 'El precio no es válido';

    if (!isConfigurable) return null;

    if (configurationSlots == null || configurationSlots <= 0) {
      return 'Indica cuántas unidades se configuran';
    }

    final normalizedNames = varietyNames
        .map((name) => name.trim())
        .where((name) => name.isNotEmpty)
        .toSet();

    if (normalizedNames.isEmpty) {
      return 'Añade al menos una variedad';
    }
    if (normalizedNames.any(
      (name) => !configurableVarietyOptions.contains(name),
    )) {
      return 'Selecciona solo variedades disponibles';
    }

    return null;
  }

  String? _validateExperienceData({
    required String name,
    required String description,
    required String location,
    required int durationMinutes,
    required double price,
    required int minPeople,
    required int maxPeople,
    required int imageCount,
    required List<DateTime> dates,
  }) {
    if (name.trim().isEmpty) return 'El nombre no puede estar vacío';
    if (description.trim().isEmpty) {
      return 'La descripción no puede estar vacía';
    }
    if (location.trim().isEmpty) {
      return 'El enlace de Google Maps no puede estar vacío';
    }
    if (!_isGoogleMapsUrl(location)) {
      return 'Introduce un enlace válido de Google Maps';
    }
    if (price < 0) return 'El precio no es válido';
    if (durationMinutes <= 0) return 'La duración no es válida';
    if (minPeople <= 0) return 'El mínimo de personas no es válido';
    if (maxPeople < minPeople) {
      return 'El máximo de personas debe ser igual o mayor que el mínimo';
    }
    if (imageCount <= 0) return 'Selecciona al menos una imagen';

    final normalizedDates = ExperienceSchedule.normalizeDates(dates);
    if (normalizedDates.length != dates.length) {
      return 'Hay fechas duplicadas';
    }

    if (ExperienceSchedule.hasOverlappingDates(
      dates: normalizedDates,
      durationMinutes: durationMinutes,
    )) {
      return 'Hay fechas que se solapan entre sí';
    }

    return null;
  }

  String? _validateCheckoutForm(ShopCheckoutFormData formData) {
    return Validator.validateCheckoutFullName(formData.fullName) ??
        Validator.validateEmail(formData.email) ??
        Validator.validateCheckoutAddress(formData.address) ??
        Validator.validateCheckoutCity(formData.city) ??
        Validator.validateCheckoutPostalCode(formData.postalCode) ??
        Validator.validateCheckoutProvince(formData.province) ??
        Validator.validateCheckoutCountry(formData.country) ??
        Validator.validateCheckoutPhone(formData.phoneNumber);
  }

  String? _validateExperienceCheckoutForm(
    ShopExperienceCheckoutFormData formData,
  ) {
    return Validator.validateCheckoutFullName(formData.fullName) ??
        Validator.validateEmail(formData.email) ??
        Validator.validateCheckoutPhone(formData.phoneNumber);
  }

  String? _validateProductConfiguration(
    ProductModel product,
    Map<String, int> selectedVarietyQuantities,
  ) {
    if (!product.isConfigurable) return null;

    final slots = product.configurationSlots ?? 0;
    if (slots <= 0) return 'El producto no está bien configurado';

    final availableVarietyIds = product.availableVarieties
        .map((variety) => variety.id)
        .toSet();

    final total = selectedVarietyQuantities.entries.fold<int>(0, (sum, entry) {
      if (!availableVarietyIds.contains(entry.key) || entry.value <= 0) {
        return sum;
      }

      return sum + entry.value;
    });

    if (total != slots) {
      return 'Selecciona exactamente $slots unidades';
    }

    return null;
  }

  int _compareProducts(ProductModel a, ProductModel b) {
    final typeComparison = _compareProductTypes(a.type, b.type);
    if (typeComparison != 0) return typeComparison;

    final priceComparison = b.price.compareTo(a.price);
    if (priceComparison != 0) return priceComparison;

    return b.createdAt.compareTo(a.createdAt);
  }

  int _compareProductTypes(String a, String b) {
    final aIndex = productTypeOptions.indexOf(a);
    final bIndex = productTypeOptions.indexOf(b);

    if (aIndex != -1 && bIndex != -1) return aIndex.compareTo(bIndex);
    if (aIndex != -1) return -1;
    if (bIndex != -1) return 1;

    return a.toLowerCase().compareTo(b.toLowerCase());
  }

  int _compareExperiences(ExperienceModel a, ExperienceModel b) {
    final nameComparison = a
        .localizedName(isEnglish)
        .toLowerCase()
        .compareTo(b.localizedName(isEnglish).toLowerCase());
    if (nameComparison != 0) return nameComparison;

    return b.createdAt.compareTo(a.createdAt);
  }

  void _syncSelectedExperience() {
    final sourceExperiences = _visibleExperiences;
    if (sourceExperiences.isEmpty) {
      selectedExperienceId = null;
      return;
    }

    final selectedId = selectedExperienceId;
    if (selectedId != null &&
        sourceExperiences.any((experience) => experience.id == selectedId)) {
      return;
    }

    selectedExperienceId = sourceExperiences.first.id;
  }

  bool _isGoogleMapsUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null || !uri.hasScheme) return false;
    if (uri.scheme != 'https' && uri.scheme != 'http') return false;

    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();

    return host == 'maps.app.goo.gl' ||
        host == 'maps.google.com' ||
        (host == 'goo.gl' && path.startsWith('/maps')) ||
        (host.endsWith('google.com') && path.contains('/maps'));
  }
}

class ShopCheckoutFormData {
  const ShopCheckoutFormData({
    required this.fullName,
    required this.email,
    required this.address,
    required this.city,
    required this.postalCode,
    required this.province,
    required this.country,
    required this.phoneNumber,
  });

  final String fullName;
  final String email;
  final String address;
  final String city;
  final String postalCode;
  final String province;
  final String country;
  final String phoneNumber;
}

class ShopExperienceCheckoutFormData {
  const ShopExperienceCheckoutFormData({
    required this.fullName,
    required this.email,
    required this.phoneNumber,
    required this.notes,
  });

  final String fullName;
  final String email;
  final String phoneNumber;
  final String notes;
}
