import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/models/aggregates/chat_message_model.dart';
import 'package:aove360/data/models/aggregates/profile_history_item_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/models/aggregates/profile_overview_model.dart';
import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/data/models/entities/experience_cart_item_model.dart';
import 'package:aove360/data/models/entities/experience_date_model.dart';
import 'package:aove360/data/models/entities/experience_media_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_option_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/models/entities/product_variety_model.dart';
import 'package:aove360/data/models/entities/profile_model.dart';
import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/data/models/entities/shop_payment_session_model.dart';
import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/data/models/entities/story_model.dart';
import 'package:aove360/data/models/entities/user_settings_model.dart';

DateTime dt(
  int year, [
  int month = 1,
  int day = 1,
  int hour = 0,
  int minute = 0,
]) {
  return DateTime(year, month, day, hour, minute);
}

ProfileModel profile({
  String id = 'user-id',
  String email = 'cliente@example.com',
  String role = 'cliente',
}) {
  return ProfileModel(id: id, email: email, role: role, createdAt: dt(2026));
}

UserSettingsModel userSettings({
  String language = 'es',
  String theme = 'light',
}) {
  return UserSettingsModel(userId: 'user-id', language: language, theme: theme);
}

ProductVarietyModel variety({
  String id = 'variety-id',
  String productId = 'product-id',
  String name = 'Picual',
  bool available = true,
  int sortOrder = 0,
}) {
  return ProductVarietyModel(
    id: id,
    productId: productId,
    createdAt: dt(2026, 5, 1),
    name: name,
    available: available,
    sortOrder: sortOrder,
  );
}

ProductModel product({
  String id = 'product-id',
  DateTime? createdAt,
  String name = 'AOVE Premium',
  String description = 'Aceite de oliva virgen extra',
  String? descriptionEn = 'Extra virgin olive oil',
  double price = 24,
  String imageUrl = 'https://example.com/product.jpg',
  String type = 'Botellas',
  String? typeEn = 'Bottles',
  bool available = true,
  bool isConfigurable = false,
  int? configurationSlots,
  List<ProductVarietyModel> varieties = const [],
}) {
  return ProductModel(
    id: id,
    createdAt: createdAt ?? dt(2026, 5, 1),
    name: name,
    description: description,
    descriptionEn: descriptionEn,
    price: price,
    imageUrl: imageUrl,
    type: type,
    typeEn: typeEn,
    available: available,
    isConfigurable: isConfigurable,
    configurationSlots: configurationSlots,
    varieties: varieties,
  );
}

ProductCartItemOptionModel cartOption({
  String id = 'option-id',
  String cartItemId = 'cart-item-id',
  String varietyId = 'variety-id',
  String varietyName = 'Picual',
  int quantity = 1,
}) {
  return ProductCartItemOptionModel(
    id: id,
    productCartItemId: cartItemId,
    varietyId: varietyId,
    varietyName: varietyName,
    quantity: quantity,
  );
}

ProductCartItemModel productCartItem({
  String id = 'cart-item-id',
  ProductModel? productModel,
  int quantity = 1,
  List<ProductCartItemOptionModel> options = const [],
}) {
  return ProductCartItemModel(
    id: id,
    createdAt: dt(2026, 5, 2),
    userId: 'user-id',
    product: productModel ?? product(),
    quantity: quantity,
    options: options,
  );
}

ExperienceDateModel experienceDate({
  String id = 'experience-date-id',
  String experienceId = 'experience-id',
  DateTime? dateTime,
}) {
  return ExperienceDateModel(
    id: id,
    experienceId: experienceId,
    dateTime: dateTime ?? dt(2026, 6, 1, 10),
  );
}

ExperienceMediaModel experienceMedia({
  String id = 'experience-media-id',
  String experienceId = 'experience-id',
  String url = 'https://example.com/experience.jpg',
  int sortOrder = 0,
}) {
  return ExperienceMediaModel(
    id: id,
    experienceId: experienceId,
    createdAt: dt(2026, 5, 1),
    url: url,
    sortOrder: sortOrder,
  );
}

ExperienceModel experience({
  String id = 'experience-id',
  DateTime? createdAt,
  String name = 'Almazara',
  String description = 'Visita guiada',
  String? descriptionEn = 'Guided tour',
  double price = 18,
  String imageUrl = 'https://example.com/experience.jpg',
  String location = 'https://maps.app.goo.gl/test',
  int minPeople = 5,
  int maxPeople = 15,
  int durationMinutes = 60,
  List<ExperienceMediaModel> media = const [],
  List<ExperienceDateModel>? dates,
}) {
  return ExperienceModel(
    id: id,
    createdAt: createdAt ?? dt(2026, 5, 1),
    name: name,
    description: description,
    descriptionEn: descriptionEn,
    price: price,
    imageUrl: imageUrl,
    location: location,
    minPeople: minPeople,
    maxPeople: maxPeople,
    durationMinutes: durationMinutes,
    media: media,
    dates: dates ?? [experienceDate(experienceId: id)],
  );
}

ExperienceCartItemModel experienceCartItem({
  String id = 'experience-cart-id',
  String experienceDateId = 'experience-date-id',
  int peopleCount = 5,
  ExperienceModel? experienceModel,
  ExperienceDateModel? dateModel,
}) {
  final exp = experienceModel ?? experience();
  final date =
      dateModel ?? experienceDate(id: experienceDateId, experienceId: exp.id);
  return ExperienceCartItemModel(
    id: id,
    userId: 'user-id',
    experienceDateId: experienceDateId,
    peopleCount: peopleCount,
    createdAt: dt(2026, 5, 2),
    updatedAt: dt(2026, 5, 2),
    experienceDate: date,
    experience: exp,
  );
}

ShopPaymentSessionModel paymentSession({
  String orderId = 'order-id',
  String? reservationId,
  String url = 'https://checkout.stripe.test/session',
}) {
  return ShopPaymentSessionModel(
    orderId: orderId,
    reservationId: reservationId,
    checkoutUrl: url,
  );
}

StoryMediaModel storyMedia({
  String id = 'story-media-id',
  int order = 0,
  StoryMediaType type = StoryMediaType.image,
}) {
  return StoryMediaModel(
    id: id,
    storyId: 'story-id',
    url: 'https://example.com/story.jpg',
    type: type,
    order: order,
    createdAt: dt(2026),
  );
}

StoryModel story({List<StoryMediaModel> media = const []}) {
  return StoryModel(
    id: 'story-id',
    content: 'Historia',
    contentEn: 'Story',
    createdAt: dt(2026),
    updatedAt: dt(2026),
    media: media,
  );
}

AwardModel award({
  String id = 'award-id',
  int year = 2024,
  DateTime? createdAt,
}) {
  return AwardModel(
    id: id,
    createdAt: createdAt ?? dt(2026),
    title: 'Premio',
    description: 'Reconocimiento',
    descriptionEn: 'Award',
    awardImage: 'https://example.com/award.jpg',
    productImage: 'https://example.com/award-product.jpg',
    year: year,
  );
}

RecipeModel recipe({String id = 'recipe-id', DateTime? createdAt}) {
  return RecipeModel(
    id: id,
    createdAt: createdAt ?? dt(2026),
    title: 'Tostada',
    titleEn: 'Toast',
    description: 'Receta con AOVE',
    descriptionEn: 'EVOO recipe',
    oilRecommendation: 'Picual',
    ingredients: 'Pan, tomate y AOVE',
    ingredientsEn: 'Bread, tomato and EVOO',
    preparation: 'Preparar y servir',
    preparationEn: 'Prepare and serve',
    imageUrl: 'https://example.com/recipe.jpg',
  );
}

ProfileHistoryItemModel historyItem({
  String id = 'history-id',
  ProfileHistoryItemType type = ProfileHistoryItemType.product,
}) {
  return ProfileHistoryItemModel(
    id: id,
    orderId: 'order-id',
    type: type,
    title: type == ProfileHistoryItemType.product ? 'AOVE' : 'Experiencia',
    imageUrl: 'https://example.com/history.jpg',
    orderDate: dt(2026, 5, 3),
    orderTotal: 42,
    price: 21,
    quantity: 2,
    reservedDate: type == ProfileHistoryItemType.experience
        ? dt(2026, 6, 1, 10)
        : null,
  );
}

ProfileOverviewModel profileOverview({
  int points = 120,
  int availableDiscountBonuses = 1,
}) {
  return ProfileOverviewModel(
    points: points,
    availableDiscountBonuses: availableDiscountBonuses,
    purchasedProducts: [historyItem()],
    reservedExperiences: [
      historyItem(
        id: 'experience-history-id',
        type: ProfileHistoryItemType.experience,
      ),
    ],
  );
}

AdminDashboardOrderModel dashboardOrder({
  String id = 'dashboard-order-id',
  String status = AdminDashboardOrderModel.completedStatus,
}) {
  return AdminDashboardOrderModel(
    id: id,
    createdAt: dt(2026, 5, 4),
    status: status,
    finalPrice: 54,
    fullName: 'Cliente Demo',
    email: 'cliente@example.com',
    address: 'Calle Demo 1',
    city: 'Caceres',
    postalCode: '10200',
    province: 'Caceres',
    country: 'Espana',
    phoneNumber: '+34600000000',
    items: const [
      AdminDashboardOrderItemModel(
        id: 'item-id',
        title: 'AOVE Premium',
        quantity: 2,
        unitPrice: 21,
      ),
    ],
  );
}

AdminDashboardExperienceReservationModel dashboardReservation({
  String id = 'reservation-id',
  String experienceDateId = 'experience-date-id',
  String experienceName = 'Almazara',
}) {
  return AdminDashboardExperienceReservationModel(
    id: id,
    experienceDateId: experienceDateId,
    experienceName: experienceName,
    imageUrl: 'https://example.com/experience.jpg',
    dateTime: dt(2026, 6, 1, 10),
    peopleCount: 6,
    reservationCount: 1,
    finalPrice: 108,
  );
}

ProfileOrderDetailModel orderDetail({
  ProfileOrderDetailItemType type = ProfileOrderDetailItemType.product,
}) {
  return ProfileOrderDetailModel(
    id: 'order-id',
    createdAt: dt(2026, 5, 4),
    status: 'completed',
    subtotal: 42,
    shippingCost: 12,
    discountAmount: 0,
    finalPrice: 54,
    pointsGiven: 54,
    fullName: 'Cliente Demo',
    email: 'cliente@example.com',
    address: type == ProfileOrderDetailItemType.product ? 'Calle Demo 1' : '',
    city: type == ProfileOrderDetailItemType.product ? 'Caceres' : '',
    postalCode: type == ProfileOrderDetailItemType.product ? '10200' : '',
    province: type == ProfileOrderDetailItemType.product ? 'Caceres' : '',
    country: type == ProfileOrderDetailItemType.product ? 'Espana' : '',
    phoneNumber: '+34600000000',
    notes: '',
    items: [
      ProfileOrderDetailItemModel(
        id: 'detail-item-id',
        title: type == ProfileOrderDetailItemType.product
            ? 'AOVE Premium'
            : 'Almazara',
        imageUrl: 'https://example.com/detail.jpg',
        quantity: type == ProfileOrderDetailItemType.product ? 2 : 6,
        unitPrice: type == ProfileOrderDetailItemType.product ? 21 : 18,
        type: type,
        options: type == ProfileOrderDetailItemType.product
            ? const [
                ProfileOrderDetailItemOptionModel(
                  varietyName: 'Picual',
                  quantity: 1,
                ),
              ]
            : const [],
        reservedDate: type == ProfileOrderDetailItemType.experience
            ? dt(2026, 6, 1, 10)
            : null,
      ),
    ],
  );
}

ChatbotResponseModel chatbotResponse({
  String id = 'picual',
  String intent = 'picual_sheet',
  List<String> keywords = const ['picual'],
  String text = 'Te dejo la ficha de Picual',
  ChatbotAttachmentModel? attachment = const ChatbotAttachmentModel(
    bucket: 'chatbot',
    path: 'picual.pdf',
    title: 'Ficha Picual',
    type: ChatbotAttachmentType.pdf,
    url: 'https://example.com/picual.pdf',
  ),
}) {
  return ChatbotResponseModel(
    id: id,
    intent: intent,
    keywords: keywords,
    responseText: text,
    quickReplies: const ['Datos Arbequina'],
    priority: 10,
    isActive: true,
    createdAt: dt(2026),
    updatedAt: dt(2026),
    attachment: attachment,
  );
}

ChatMessageModel userChatMessage(String text) {
  return ChatMessageModel(
    id: 'message-id',
    sender: ChatMessageSender.user,
    text: text,
    createdAt: dt(2026),
  );
}
