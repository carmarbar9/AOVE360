import 'dart:async';
import 'dart:typed_data';

import 'package:aove360/data/dao/profile_dao.dart';
import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/models/aggregates/chat_message_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/models/aggregates/profile_overview_model.dart';
import 'package:aove360/data/models/aggregates/user_preferences_model.dart';
import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/data/models/entities/experience_cart_item_model.dart';
import 'package:aove360/data/models/entities/experience_image_upload_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/models/entities/experience_reservation_request_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/models/entities/profile_model.dart';
import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/data/models/entities/shop_order_request_model.dart';
import 'package:aove360/data/models/entities/shop_payment_session_model.dart';
import 'package:aove360/data/models/entities/story_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/auth_repository.dart';
import 'package:aove360/data/repositories/award_repository.dart';
import 'package:aove360/data/repositories/chatbot_repository.dart';
import 'package:aove360/data/repositories/dashboard_repository.dart';
import 'package:aove360/data/repositories/profile_repository.dart';
import 'package:aove360/data/repositories/recipe_repository.dart';
import 'package:aove360/data/repositories/session_repository.dart';
import 'package:aove360/data/repositories/shop_repository.dart';
import 'package:aove360/data/repositories/story_repository.dart';
import 'package:aove360/data/repositories/user_preferences_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'test_data.dart' as data;

class FakeShopRepository extends ShopRepository {
  FakeShopRepository({
    List<ProductModel>? products,
    List<ExperienceModel>? experiences,
    List<ProductCartItemModel>? productCartItems,
    List<ExperienceCartItemModel>? experienceCartItems,
    Map<String, int>? reservedPeopleByExperienceDate,
    this.availableDiscountBonuses = 0,
  }) : products = products ?? [],
       experiences = experiences ?? [],
       productCartItems = productCartItems ?? [],
       experienceCartItems = experienceCartItems ?? [],
       reservedPeopleByExperienceDate = reservedPeopleByExperienceDate ?? {};

  List<ProductModel> products;
  List<ExperienceModel> experiences;
  List<ProductCartItemModel> productCartItems;
  List<ExperienceCartItemModel> experienceCartItems;
  Map<String, int> reservedPeopleByExperienceDate;
  int availableDiscountBonuses;
  String? productsError;
  String? cartError;
  String? experiencesError;
  BaseResult<ShopPaymentSessionModel>? createOrderResult;
  BaseResult<ShopPaymentSessionModel>? createReservationResult;
  ShopOrderRequestModel? lastOrderRequest;
  ExperienceReservationRequestModel? lastReservationRequest;
  int addProductCalls = 0;
  int addExperienceCalls = 0;

  @override
  Future<BaseResult<List<ProductModel>>> getProducts({
    required bool includeUnavailable,
  }) async {
    final error = productsError;
    if (error != null) return BaseResultError(error);
    return BaseResultSuccess(products);
  }

  @override
  Future<BaseResult<List<ExperienceModel>>> getExperiences() async {
    final error = experiencesError;
    if (error != null) return BaseResultError(error);
    return BaseResultSuccess(experiences);
  }

  @override
  Future<BaseResult<List<ProductCartItemModel>>> getProductCartItems() async {
    final error = cartError;
    if (error != null) return BaseResultError(error);
    return BaseResultSuccess(productCartItems);
  }

  @override
  Future<BaseResult<List<ExperienceCartItemModel>>>
  getExperienceCartItems() async {
    final error = cartError;
    if (error != null) return BaseResultError(error);
    return BaseResultSuccess(experienceCartItems);
  }

  @override
  Future<BaseResult<Map<String, int>>> getExperienceReservedPeople() async {
    return BaseResultSuccess(reservedPeopleByExperienceDate);
  }

  @override
  Future<BaseResult<int>> getAvailableDiscountBonuses() async {
    return BaseResultSuccess(availableDiscountBonuses);
  }

  @override
  Future<BaseResult<ProductCartItemModel>> addProductToCart(
    ProductModel product,
    Map<String, int> selectedVarietyQuantities,
  ) async {
    addProductCalls++;
    final item = data.productCartItem(
      id: 'cart-${product.id}',
      productModel: product,
      quantity: 1,
    );
    productCartItems = [...productCartItems, item];
    return BaseResultSuccess(item);
  }

  @override
  Future<BaseResult<ProductCartItemModel>> updateProductCartItemQuantity({
    required String productCartItemId,
    required int quantity,
  }) async {
    final existing = productCartItems.firstWhere(
      (item) => item.id == productCartItemId,
    );
    final updated = existing.copyWith(quantity: quantity);
    productCartItems = [
      for (final item in productCartItems)
        item.id == productCartItemId ? updated : item,
    ];
    return BaseResultSuccess(updated);
  }

  @override
  Future<BaseResult<void>> removeProductCartItem(
    String productCartItemId,
  ) async {
    productCartItems = productCartItems
        .where((item) => item.id != productCartItemId)
        .toList(growable: false);
    return const BaseResultSuccess(null);
  }

  @override
  Future<BaseResult<ExperienceCartItemModel>> addExperienceToCart({
    required String experienceDateId,
    required int peopleCount,
  }) async {
    addExperienceCalls++;
    final exp = experiences.firstWhere(
      (item) => item.dates.any((date) => date.id == experienceDateId),
    );
    final date = exp.dates.firstWhere((date) => date.id == experienceDateId);
    final item = data.experienceCartItem(
      id: 'experience-cart-$experienceDateId',
      experienceDateId: experienceDateId,
      peopleCount: peopleCount,
      experienceModel: exp,
      dateModel: date,
    );
    experienceCartItems = [...experienceCartItems, item];
    return BaseResultSuccess(item);
  }

  @override
  Future<BaseResult<ExperienceCartItemModel>>
  updateExperienceCartItemPeopleCount({
    required String experienceCartItemId,
    required int peopleCount,
  }) async {
    final existing = experienceCartItems.firstWhere(
      (item) => item.id == experienceCartItemId,
    );
    final updated = data.experienceCartItem(
      id: existing.id,
      experienceDateId: existing.experienceDateId,
      peopleCount: peopleCount,
      experienceModel: existing.experience,
      dateModel: existing.experienceDate,
    );
    experienceCartItems = [
      for (final item in experienceCartItems)
        item.id == experienceCartItemId ? updated : item,
    ];
    return BaseResultSuccess(updated);
  }

  @override
  Future<BaseResult<void>> removeExperienceCartItem(
    String experienceCartItemId,
  ) async {
    experienceCartItems = experienceCartItems
        .where((item) => item.id != experienceCartItemId)
        .toList(growable: false);
    return const BaseResultSuccess(null);
  }

  @override
  Future<BaseResult<ShopPaymentSessionModel>> createOrder(
    ShopOrderRequestModel request, {
    required bool isEnglish,
  }) async {
    lastOrderRequest = request;
    return createOrderResult ?? BaseResultSuccess(data.paymentSession());
  }

  @override
  Future<BaseResult<ShopPaymentSessionModel>> createExperienceReservation(
    ExperienceReservationRequestModel request, {
    required bool isEnglish,
  }) async {
    lastReservationRequest = request;
    return createReservationResult ??
        BaseResultSuccess(data.paymentSession(reservationId: 'reservation-id'));
  }

  @override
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
    final product = data.product(
      id: 'created-product-id',
      name: name,
      description: description,
      price: price,
      type: type,
      available: available,
      isConfigurable: isConfigurable,
      configurationSlots: configurationSlots,
    );
    products = [...products, product];
    return BaseResultSuccess(product);
  }

  @override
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
    final experience = data.experience(
      id: 'created-experience-id',
      name: name,
      description: description,
      location: location,
      durationMinutes: durationMinutes,
      price: price,
      minPeople: minPeople,
      maxPeople: maxPeople,
      dates: [
        for (var i = 0; i < dates.length; i++)
          data.experienceDate(
            id: 'created-experience-date-$i',
            experienceId: 'created-experience-id',
            dateTime: dates[i],
          ),
      ],
    );
    experiences = [...experiences, experience];
    return BaseResultSuccess(experience);
  }
}

class FakeAuthRepository extends AuthRepository {
  bool loggedIn;
  bool emailPasswordSession;
  bool oauthSession;
  String? email;
  bool consumePendingVerification = false;
  int signOutCalls = 0;
  int signInCalls = 0;
  int signUpCalls = 0;
  int passwordResetCalls = 0;
  BaseResult<User>? signInResult;
  BaseResult<User>? signUpResult;
  BaseResult<void> passwordResetResult = const BaseResultSuccess(null);
  final StreamController<AuthState> authController =
      StreamController<AuthState>.broadcast();

  FakeAuthRepository({
    this.loggedIn = true,
    this.emailPasswordSession = true,
    this.oauthSession = false,
    this.email = 'cliente@example.com',
    this.signInResult,
    this.signUpResult,
  });

  @override
  bool isLoggedIn() => loggedIn;

  @override
  String? getEmail() => email;

  @override
  bool isCurrentSessionEmailPassword() => emailPasswordSession;

  @override
  bool isCurrentSessionOAuth() => oauthSession;

  @override
  Future<bool> consumePendingVerificationForEmail(String? email) async {
    return consumePendingVerification;
  }

  @override
  Future<BaseResult<User>> signIn(String email, String password) async {
    signInCalls++;
    final result = signInResult;
    if (result != null) return result;
    return const BaseResultError('login no configurado');
  }

  @override
  Future<BaseResult<User>> signUp(String email, String password) async {
    signUpCalls++;
    final result = signUpResult;
    if (result != null) return result;
    return const BaseResultError('registro no configurado');
  }

  @override
  Future<BaseResult<void>> sendPasswordResetEmail(String email) async {
    passwordResetCalls++;
    return passwordResetResult;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    loggedIn = false;
  }

  @override
  Future<void> clearPendingVerification() async {}

  @override
  Future<void> clearExpiredVerificationLink() async {}

  @override
  Future<void> clearOAuthLoginInProgress() async {}

  @override
  Future<void> clearPasswordRecoveryInProgress() async {}

  @override
  Future<bool> isOAuthLoginInProgress() async => false;

  @override
  Future<bool> isPasswordRecoveryInProgress() async => false;

  @override
  Future<bool> consumeExpiredVerificationLink() async => false;

  @override
  Future<bool> isPendingVerification() async => false;

  @override
  Stream<AuthState> get authStateChanges => authController.stream;
}

class FakeProfileDao extends ProfileDao {
  FakeProfileDao(this.responses)
    : super(client: SupabaseClient('http://localhost', 'anon-key'));

  final List<BaseResult<ProfileModel?>> responses;
  int calls = 0;

  @override
  Future<BaseResult<ProfileModel?>> getCurrentProfile() async {
    final index = calls < responses.length ? calls : responses.length - 1;
    calls++;
    return responses[index];
  }

  @override
  Future<BaseResult<ProfileModel?>> getProfileById(String userId) async {
    return responses.last;
  }
}

class FakeSessionRepository extends SessionRepository {
  FakeSessionRepository({this.profileResult, this.logoutDelay});

  BaseResult<ProfileModel?>? profileResult;
  Duration? logoutDelay;
  int initCalls = 0;
  int logoutCalls = 0;

  @override
  Future<BaseResult<ProfileModel?>> getCurrentSessionProfile() async {
    initCalls++;
    return profileResult ?? BaseResultSuccess(data.profile());
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    final delay = logoutDelay;
    if (delay != null) await Future<void>.delayed(delay);
  }
}

class FakeUserPreferencesRepository extends UserPreferencesRepository {
  UserPreferencesModel localPreferences = const UserPreferencesModel(
    language: 'es',
    theme: 'light',
  );
  UserPreferencesLoadResult? loadResult;
  BaseResult<UserPreferencesModel>? updateLanguageResult;
  BaseResult<UserPreferencesModel>? updateThemeResult;
  Duration? loadDelay;
  Duration? updateLanguageDelay;
  Duration? updateThemeDelay;
  int updateLanguageCalls = 0;
  int updateThemeCalls = 0;
  String? restoredLanguage;

  @override
  Future<UserPreferencesModel> getLocalPreferences() async => localPreferences;

  @override
  Future<UserPreferencesLoadResult> getCurrentPreferences() async {
    final delay = loadDelay;
    if (delay != null) await Future<void>.delayed(delay);

    return loadResult ??
        UserPreferencesLoadResult(preferences: localPreferences);
  }

  @override
  Future<BaseResult<UserPreferencesModel>> updateLanguage(
    String language,
  ) async {
    updateLanguageCalls++;
    final delay = updateLanguageDelay;
    if (delay != null) await Future<void>.delayed(delay);

    return updateLanguageResult ??
        BaseResultSuccess(
          UserPreferencesModel(language: language, theme: 'light'),
        );
  }

  @override
  Future<BaseResult<UserPreferencesModel>> updateTheme(String theme) async {
    updateThemeCalls++;
    final delay = updateThemeDelay;
    if (delay != null) await Future<void>.delayed(delay);

    return updateThemeResult ??
        BaseResultSuccess(UserPreferencesModel(language: 'es', theme: theme));
  }

  @override
  Future<void> restoreLanguage(String language) async {
    restoredLanguage = language;
  }
}

class FakeStoryRepository extends StoryRepository {
  FakeStoryRepository({this.currentStory});

  StoryModel? currentStory;
  BaseResult<StoryModel?>? loadResult;

  @override
  Future<BaseResult<StoryModel?>> getCurrentStory() async {
    return loadResult ?? BaseResultSuccess(currentStory);
  }

  @override
  Future<BaseResult<StoryModel>> updateStoryContent({
    required StoryModel story,
    required String content,
  }) async {
    currentStory = story.copyWith(content: content);
    return BaseResultSuccess(currentStory!);
  }
}

class FakeAwardRepository extends AwardRepository {
  FakeAwardRepository({List<AwardModel>? awards}) : awards = awards ?? [];

  List<AwardModel> awards;

  @override
  Future<BaseResult<List<AwardModel>>> getAwards() async {
    return BaseResultSuccess(awards);
  }

  @override
  Future<BaseResult<AwardModel>> createAward({
    required String title,
    required String description,
    required int year,
    required Uint8List awardImageBytes,
    required String awardImageFileName,
    required Uint8List productImageBytes,
    required String productImageFileName,
  }) async {
    final award = data.award(id: 'created-award-id', year: year);
    awards = [...awards, award];
    return BaseResultSuccess(award);
  }
}

class FakeRecipeRepository extends RecipeRepository {
  FakeRecipeRepository({List<RecipeModel>? recipes}) : recipes = recipes ?? [];

  List<RecipeModel> recipes;

  @override
  Future<BaseResult<List<RecipeModel>>> getRecipes() async {
    return BaseResultSuccess(recipes);
  }

  @override
  Future<BaseResult<RecipeModel>> createRecipe({
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
    required Uint8List imageBytes,
    required String imageFileName,
  }) async {
    final recipe = data.recipe(id: 'created-recipe-id');
    recipes = [...recipes, recipe];
    return BaseResultSuccess(recipe);
  }
}

class FakeChatbotRepository extends ChatbotRepository {
  FakeChatbotRepository({
    List<ChatbotResponseModel>? responses,
    this.fallback = const ChatbotAiFallbackModel(text: 'Respuesta IA'),
  }) : responses = responses ?? [];

  List<ChatbotResponseModel> responses;
  ChatbotAiFallbackModel fallback;
  int fallbackCalls = 0;
  bool? lastFallbackIsEnglish;
  List<ChatMessageModel> lastHistory = const [];

  @override
  Future<BaseResult<List<ChatbotResponseModel>>> getActiveResponses() async {
    return BaseResultSuccess(responses);
  }

  @override
  Future<BaseResult<ChatbotAiFallbackModel>> generateAiFallback({
    required String message,
    required List<ChatMessageModel> history,
    required bool isEnglish,
  }) async {
    fallbackCalls++;
    lastFallbackIsEnglish = isEnglish;
    lastHistory = history;
    return BaseResultSuccess(fallback);
  }
}

class FakeProfileRepository extends ProfileRepository {
  FakeProfileRepository({ProfileOverviewModel? overview})
    : overview = overview ?? data.profileOverview();

  ProfileOverviewModel overview;
  BaseResult<ProfileOverviewModel>? overviewResult;
  int overviewCalls = 0;

  @override
  Future<BaseResult<ProfileOverviewModel>> getCurrentOverview() async {
    overviewCalls++;
    return overviewResult ?? BaseResultSuccess(overview);
  }

  @override
  Future<BaseResult<ProfileOrderDetailModel>> getOrderDetail(
    String orderId,
  ) async {
    return BaseResultSuccess(data.orderDetail());
  }
}

class FakeDashboardRepository extends DashboardRepository {
  FakeDashboardRepository({
    List<AdminDashboardOrderModel>? orders,
    List<AdminDashboardExperienceReservationModel>? reservations,
  }) : orders = orders ?? [data.dashboardOrder()],
       reservations = reservations ?? [data.dashboardReservation()];

  List<AdminDashboardOrderModel> orders;
  List<AdminDashboardExperienceReservationModel> reservations;
  BaseResult<List<AdminDashboardOrderModel>>? ordersResult;
  BaseResult<List<AdminDashboardExperienceReservationModel>>?
  reservationsResult;
  BaseResult<AdminDashboardOrderModel>? markShippedResult;
  int getOrdersCalls = 0;
  int getReservationsCalls = 0;

  @override
  Future<BaseResult<List<AdminDashboardOrderModel>>> getOrders() async {
    getOrdersCalls++;
    return ordersResult ?? BaseResultSuccess(orders);
  }

  @override
  Future<BaseResult<List<AdminDashboardExperienceReservationModel>>>
  getExperienceReservations() async {
    getReservationsCalls++;
    return reservationsResult ?? BaseResultSuccess(reservations);
  }

  @override
  Future<BaseResult<AdminDashboardOrderModel>> markOrderAsShipped(
    String orderId,
  ) async {
    final result =
        markShippedResult ??
        BaseResultSuccess(
          data.dashboardOrder(
            id: orderId,
            status: AdminDashboardOrderModel.shippedStatus,
          ),
        );
    if (result is BaseResultSuccess<AdminDashboardOrderModel>) {
      orders = [
        for (final order in orders) order.id == orderId ? result.data : order,
      ];
    }
    return result;
  }

  @override
  Future<BaseResult<ProfileOrderDetailModel>> getOrderDetail(
    String orderId,
  ) async {
    return BaseResultSuccess(data.orderDetail());
  }
}
