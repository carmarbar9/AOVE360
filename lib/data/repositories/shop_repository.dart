import 'dart:typed_data';

import 'package:aove360/data/models/entities/experience_cart_item_model.dart';
import 'package:aove360/data/dao/shop_dao.dart';
import 'package:aove360/data/models/entities/experience_image_upload_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/models/entities/experience_reservation_request_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/models/entities/shop_order_request_model.dart';
import 'package:aove360/data/models/entities/shop_payment_session_model.dart';
import 'package:aove360/data/network/base_result.dart';

class ShopRepository {
  ShopRepository({ShopDao? shopDao}) : _shopDao = shopDao;

  ShopDao? _shopDao;

  ShopDao get _shop => _shopDao ??= ShopDao();

  Future<BaseResult<List<ProductModel>>> getProducts({
    required bool includeUnavailable,
  }) {
    return _shop.getProducts(includeUnavailable: includeUnavailable);
  }

  Future<BaseResult<List<ExperienceModel>>> getExperiences() {
    return _shop.getExperiences();
  }

  Future<BaseResult<List<ProductCartItemModel>>> getProductCartItems() {
    return _shop.getProductCartItems();
  }

  Future<BaseResult<List<ExperienceCartItemModel>>> getExperienceCartItems() {
    return _shop.getExperienceCartItems();
  }

  Future<BaseResult<Map<String, int>>> getExperienceReservedPeople() {
    return _shop.getExperienceReservedPeople();
  }

  Future<BaseResult<int>> getAvailableDiscountBonuses() {
    return _shop.getAvailableDiscountBonuses();
  }

  Future<BaseResult<ProductCartItemModel>> addProductToCart(
    ProductModel product,
    Map<String, int> selectedVarietyQuantities,
  ) {
    return _shop.addProductToCart(product, selectedVarietyQuantities);
  }

  Future<BaseResult<ExperienceCartItemModel>> addExperienceToCart({
    required String experienceDateId,
    required int peopleCount,
  }) {
    return _shop.addExperienceToCart(
      experienceDateId: experienceDateId,
      peopleCount: peopleCount,
    );
  }

  Future<BaseResult<ExperienceCartItemModel>>
  updateExperienceCartItemPeopleCount({
    required String experienceCartItemId,
    required int peopleCount,
  }) {
    return _shop.updateExperienceCartItemPeopleCount(
      experienceCartItemId: experienceCartItemId,
      peopleCount: peopleCount,
    );
  }

  Future<BaseResult<void>> removeExperienceCartItem(
    String experienceCartItemId,
  ) {
    return _shop.removeExperienceCartItem(experienceCartItemId);
  }

  Future<BaseResult<ProductCartItemModel>> updateProductCartItemQuantity({
    required String productCartItemId,
    required int quantity,
  }) {
    return _shop.updateProductCartItemQuantity(
      productCartItemId: productCartItemId,
      quantity: quantity,
    );
  }

  Future<BaseResult<void>> removeProductCartItem(String productCartItemId) {
    return _shop.removeProductCartItem(productCartItemId);
  }

  Future<BaseResult<ShopPaymentSessionModel>> createOrder(
    ShopOrderRequestModel request, {
    required bool isEnglish,
  }) {
    return _shop.createOrder(request, isEnglish: isEnglish);
  }

  Future<BaseResult<ShopPaymentSessionModel>> createExperienceReservation(
    ExperienceReservationRequestModel request, {
    required bool isEnglish,
  }) {
    return _shop.createExperienceReservation(request, isEnglish: isEnglish);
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
  }) {
    return _shop.createProduct(
      name: name,
      description: description,
      price: price,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
      type: type,
      available: available,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
      varietyNames: varietyNames,
    );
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
  }) {
    return _shop.updateProduct(
      product: product,
      name: name,
      description: description,
      price: price,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
      type: type,
      available: available,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
      varietyNames: varietyNames,
    );
  }

  Future<BaseResult<void>> deleteProduct(ProductModel product) {
    return _shop.deleteProduct(product);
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
  }) {
    return _shop.createExperience(
      name: name,
      description: description,
      location: location,
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      images: images,
      dates: dates,
    );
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
  }) {
    return _shop.updateExperience(
      experience: experience,
      name: name,
      description: description,
      location: location,
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      retainedMediaIds: retainedMediaIds,
      newImages: newImages,
      dates: dates,
    );
  }

  Future<BaseResult<void>> deleteExperience(ExperienceModel experience) {
    return _shop.deleteExperience(experience);
  }
}
