import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'AOVE360'**
  String get appTitle;

  /// No description provided for @email.
  ///
  /// In es, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In es, this message translates to:
  /// **'Contraseña'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In es, this message translates to:
  /// **'Confirmar contraseña'**
  String get confirmPassword;

  /// No description provided for @newPassword.
  ///
  /// In es, this message translates to:
  /// **'Nueva contraseña'**
  String get newPassword;

  /// No description provided for @forgotPasswordQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Has olvidado tu contraseña? '**
  String get forgotPasswordQuestion;

  /// No description provided for @tapHere.
  ///
  /// In es, this message translates to:
  /// **'Pulsa aquí'**
  String get tapHere;

  /// No description provided for @continueWithGoogle.
  ///
  /// In es, this message translates to:
  /// **'Continúa con Google'**
  String get continueWithGoogle;

  /// No description provided for @login.
  ///
  /// In es, this message translates to:
  /// **'Iniciar sesión'**
  String get login;

  /// No description provided for @noAccountQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿No tienes cuenta? '**
  String get noAccountQuestion;

  /// No description provided for @registerCta.
  ///
  /// In es, this message translates to:
  /// **'¡Regístrate!'**
  String get registerCta;

  /// No description provided for @register.
  ///
  /// In es, this message translates to:
  /// **'Regístrate'**
  String get register;

  /// No description provided for @alreadyHaveAccountQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Ya tienes cuenta? '**
  String get alreadyHaveAccountQuestion;

  /// No description provided for @loginCta.
  ///
  /// In es, this message translates to:
  /// **'¡Inicia sesión!'**
  String get loginCta;

  /// No description provided for @changePassword.
  ///
  /// In es, this message translates to:
  /// **'Cambia tu contraseña'**
  String get changePassword;

  /// No description provided for @backToLogin.
  ///
  /// In es, this message translates to:
  /// **'Volver al login'**
  String get backToLogin;

  /// No description provided for @update.
  ///
  /// In es, this message translates to:
  /// **'Actualizar'**
  String get update;

  /// No description provided for @verificationEmailSent.
  ///
  /// In es, this message translates to:
  /// **'Te hemos enviado un correo de verificación.'**
  String get verificationEmailSent;

  /// No description provided for @verificationInstructions.
  ///
  /// In es, this message translates to:
  /// **'Revisa tu email y confirma tu cuenta antes de iniciar sesión.'**
  String get verificationInstructions;

  /// No description provided for @verificationResendHelp.
  ///
  /// In es, this message translates to:
  /// **'Si no lo has recibido, puedes solicitar un nuevo correo.'**
  String get verificationResendHelp;

  /// No description provided for @resendIn.
  ///
  /// In es, this message translates to:
  /// **'Reenviar en {seconds}s'**
  String resendIn(int seconds);

  /// No description provided for @resendEmail.
  ///
  /// In es, this message translates to:
  /// **'Reenviar email'**
  String get resendEmail;

  /// No description provided for @navHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get navHome;

  /// No description provided for @navShop.
  ///
  /// In es, this message translates to:
  /// **'Tienda'**
  String get navShop;

  /// No description provided for @navChatbot.
  ///
  /// In es, this message translates to:
  /// **'Chatbot'**
  String get navChatbot;

  /// No description provided for @navAcademy.
  ///
  /// In es, this message translates to:
  /// **'Academia'**
  String get navAcademy;

  /// No description provided for @navProfile.
  ///
  /// In es, this message translates to:
  /// **'Perfil'**
  String get navProfile;

  /// No description provided for @profileOf.
  ///
  /// In es, this message translates to:
  /// **'Perfil de'**
  String get profileOf;

  /// No description provided for @navDashboard.
  ///
  /// In es, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @map.
  ///
  /// In es, this message translates to:
  /// **'Mapa'**
  String get map;

  /// No description provided for @recipes.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get recipes;

  /// No description provided for @story.
  ///
  /// In es, this message translates to:
  /// **'Historia'**
  String get story;

  /// No description provided for @awards.
  ///
  /// In es, this message translates to:
  /// **'Premios'**
  String get awards;

  /// No description provided for @loading.
  ///
  /// In es, this message translates to:
  /// **'Cargando'**
  String get loading;

  /// No description provided for @image.
  ///
  /// In es, this message translates to:
  /// **'Imagen'**
  String get image;

  /// No description provided for @video.
  ///
  /// In es, this message translates to:
  /// **'Vídeo'**
  String get video;

  /// No description provided for @cancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get confirm;

  /// No description provided for @delete.
  ///
  /// In es, this message translates to:
  /// **'Eliminar'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get retry;

  /// No description provided for @add.
  ///
  /// In es, this message translates to:
  /// **'Añadir'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get edit;

  /// No description provided for @select.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar'**
  String get select;

  /// No description provided for @settings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get darkTheme;

  /// No description provided for @spanish.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @logout.
  ///
  /// In es, this message translates to:
  /// **'Cerrar sesión'**
  String get logout;

  /// No description provided for @logoutSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Salir de la cuenta'**
  String get logoutSubtitle;

  /// No description provided for @changeLanguage.
  ///
  /// In es, this message translates to:
  /// **'Cambiar idioma'**
  String get changeLanguage;

  /// No description provided for @changeTheme.
  ///
  /// In es, this message translates to:
  /// **'Cambiar tema'**
  String get changeTheme;

  /// No description provided for @openSettings.
  ///
  /// In es, this message translates to:
  /// **'Abrir ajustes'**
  String get openSettings;

  /// No description provided for @currentPoints.
  ///
  /// In es, this message translates to:
  /// **'Puntos actuales'**
  String get currentPoints;

  /// No description provided for @discountBonuses.
  ///
  /// In es, this message translates to:
  /// **'Bonos 10%'**
  String get discountBonuses;

  /// No description provided for @availableBonusMessage.
  ///
  /// In es, this message translates to:
  /// **'Tienes {count} bono(s) del 10% disponibles para tu próxima compra.'**
  String availableBonusMessage(int count);

  /// No description provided for @missingPointsBonusMessage.
  ///
  /// In es, this message translates to:
  /// **'Faltan {count} puntos para conseguir un bono del 10%.'**
  String missingPointsBonusMessage(int count);

  /// No description provided for @fullName.
  ///
  /// In es, this message translates to:
  /// **'Nombre completo'**
  String get fullName;

  /// No description provided for @address.
  ///
  /// In es, this message translates to:
  /// **'Dirección'**
  String get address;

  /// No description provided for @city.
  ///
  /// In es, this message translates to:
  /// **'Ciudad'**
  String get city;

  /// No description provided for @postalCodeShort.
  ///
  /// In es, this message translates to:
  /// **'CP'**
  String get postalCodeShort;

  /// No description provided for @province.
  ///
  /// In es, this message translates to:
  /// **'Provincia'**
  String get province;

  /// No description provided for @country.
  ///
  /// In es, this message translates to:
  /// **'País'**
  String get country;

  /// No description provided for @phone.
  ///
  /// In es, this message translates to:
  /// **'Teléfono'**
  String get phone;

  /// No description provided for @notes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get notes;

  /// No description provided for @subtotal.
  ///
  /// In es, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// No description provided for @shipping.
  ///
  /// In es, this message translates to:
  /// **'Envío'**
  String get shipping;

  /// No description provided for @free.
  ///
  /// In es, this message translates to:
  /// **'Gratis'**
  String get free;

  /// No description provided for @points.
  ///
  /// In es, this message translates to:
  /// **'Puntos'**
  String get points;

  /// No description provided for @pointsValue.
  ///
  /// In es, this message translates to:
  /// **'{points} pts'**
  String pointsValue(int points);

  /// No description provided for @total.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @bonusPercent.
  ///
  /// In es, this message translates to:
  /// **'Bono {percent}%'**
  String bonusPercent(int percent);

  /// No description provided for @useBonusPercent.
  ///
  /// In es, this message translates to:
  /// **'Usar bono {percent}%'**
  String useBonusPercent(int percent);

  /// No description provided for @notApplicable.
  ///
  /// In es, this message translates to:
  /// **'No aplica'**
  String get notApplicable;

  /// No description provided for @products.
  ///
  /// In es, this message translates to:
  /// **'Productos'**
  String get products;

  /// No description provided for @experiences.
  ///
  /// In es, this message translates to:
  /// **'Experiencias'**
  String get experiences;

  /// No description provided for @selectExperience.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar experiencia'**
  String get selectExperience;

  /// No description provided for @available.
  ///
  /// In es, this message translates to:
  /// **'Disponible'**
  String get available;

  /// No description provided for @soldOut.
  ///
  /// In es, this message translates to:
  /// **'Agotado'**
  String get soldOut;

  /// No description provided for @simple.
  ///
  /// In es, this message translates to:
  /// **'Simple'**
  String get simple;

  /// No description provided for @configurable.
  ///
  /// In es, this message translates to:
  /// **'Configurable'**
  String get configurable;

  /// No description provided for @name.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get name;

  /// No description provided for @description.
  ///
  /// In es, this message translates to:
  /// **'Descripción'**
  String get description;

  /// No description provided for @price.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get price;

  /// No description provided for @title.
  ///
  /// In es, this message translates to:
  /// **'Título'**
  String get title;

  /// No description provided for @year.
  ///
  /// In es, this message translates to:
  /// **'Año'**
  String get year;

  /// No description provided for @selectProductImage.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar imagen de producto'**
  String get selectProductImage;

  /// No description provided for @selectRecipeImage.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar imagen de receta'**
  String get selectRecipeImage;

  /// No description provided for @recipeImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen receta'**
  String get recipeImage;

  /// No description provided for @currentImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen actual'**
  String get currentImage;

  /// No description provided for @noImage.
  ///
  /// In es, this message translates to:
  /// **'Sin imagen'**
  String get noImage;

  /// No description provided for @readSelectedImageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer la imagen seleccionada'**
  String get readSelectedImageError;

  /// No description provided for @selectImageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo seleccionar la imagen'**
  String get selectImageError;

  /// No description provided for @recipeImageRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una imagen para la receta'**
  String get recipeImageRequired;

  /// No description provided for @requiredTitle.
  ///
  /// In es, this message translates to:
  /// **'Introduce el título'**
  String get requiredTitle;

  /// No description provided for @requiredDescription.
  ///
  /// In es, this message translates to:
  /// **'Introduce la descripción'**
  String get requiredDescription;

  /// No description provided for @requiredContent.
  ///
  /// In es, this message translates to:
  /// **'Introduce el contenido'**
  String get requiredContent;

  /// No description provided for @requiredOilRecommendation.
  ///
  /// In es, this message translates to:
  /// **'Introduce la recomendación'**
  String get requiredOilRecommendation;

  /// No description provided for @requiredIngredients.
  ///
  /// In es, this message translates to:
  /// **'Introduce ingredientes'**
  String get requiredIngredients;

  /// No description provided for @requiredPreparation.
  ///
  /// In es, this message translates to:
  /// **'Introduce la preparación'**
  String get requiredPreparation;

  /// No description provided for @awardImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen premio'**
  String get awardImage;

  /// No description provided for @award.
  ///
  /// In es, this message translates to:
  /// **'Premio'**
  String get award;

  /// No description provided for @awardedProduct.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get awardedProduct;

  /// No description provided for @productImage.
  ///
  /// In es, this message translates to:
  /// **'Imagen producto'**
  String get productImage;

  /// No description provided for @galleryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Galería sin contenido'**
  String get galleryEmpty;

  /// No description provided for @galleryAdminMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade imágenes o vídeos para mostrar la historia de la marca.'**
  String get galleryAdminMessage;

  /// No description provided for @galleryClientMessage.
  ///
  /// In es, this message translates to:
  /// **'Las imágenes y vídeos de la marca aparecerán aquí.'**
  String get galleryClientMessage;

  /// No description provided for @emptyRecipesTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin recetas publicadas'**
  String get emptyRecipesTitle;

  /// No description provided for @emptyRecipesAdminMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade la primera receta para mostrarla en la academia.'**
  String get emptyRecipesAdminMessage;

  /// No description provided for @emptyRecipesClientMessage.
  ///
  /// In es, this message translates to:
  /// **'Las recetas con AOVE aparecerán aquí.'**
  String get emptyRecipesClientMessage;

  /// No description provided for @newRecipe.
  ///
  /// In es, this message translates to:
  /// **'Nueva receta'**
  String get newRecipe;

  /// No description provided for @editRecipe.
  ///
  /// In es, this message translates to:
  /// **'Editar receta'**
  String get editRecipe;

  /// No description provided for @deleteRecipe.
  ///
  /// In es, this message translates to:
  /// **'Eliminar receta'**
  String get deleteRecipe;

  /// No description provided for @deleteRecipeMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción eliminará la receta seleccionada.'**
  String get deleteRecipeMessage;

  /// No description provided for @recipeCreated.
  ///
  /// In es, this message translates to:
  /// **'Receta creada'**
  String get recipeCreated;

  /// No description provided for @recipeUpdated.
  ///
  /// In es, this message translates to:
  /// **'Receta actualizada'**
  String get recipeUpdated;

  /// No description provided for @recipeDeleted.
  ///
  /// In es, this message translates to:
  /// **'Receta eliminada'**
  String get recipeDeleted;

  /// No description provided for @oilRecommendation.
  ///
  /// In es, this message translates to:
  /// **'Recomendación de aceite'**
  String get oilRecommendation;

  /// No description provided for @ingredients.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get ingredients;

  /// No description provided for @ingredientsHint.
  ///
  /// In es, this message translates to:
  /// **'Un ingrediente por línea o separado por comas'**
  String get ingredientsHint;

  /// No description provided for @preparation.
  ///
  /// In es, this message translates to:
  /// **'Preparación'**
  String get preparation;

  /// No description provided for @preparationHint.
  ///
  /// In es, this message translates to:
  /// **'Un paso por línea'**
  String get preparationHint;

  /// No description provided for @oilPairing.
  ///
  /// In es, this message translates to:
  /// **'Maridaje AOVE'**
  String get oilPairing;

  /// No description provided for @ingredientStepCount.
  ///
  /// In es, this message translates to:
  /// **'{ingredientCount} ingredientes - {stepCount} pasos'**
  String ingredientStepCount(int ingredientCount, int stepCount);

  /// No description provided for @previous.
  ///
  /// In es, this message translates to:
  /// **'Anterior'**
  String get previous;

  /// No description provided for @next.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get next;

  /// No description provided for @academyMapStepCount.
  ///
  /// In es, this message translates to:
  /// **'Fase {current} de {total}'**
  String academyMapStepCount(int current, int total);

  /// No description provided for @academyMapTruckTitle.
  ///
  /// In es, this message translates to:
  /// **'Báscula'**
  String get academyMapTruckTitle;

  /// No description provided for @academyMapTruckDescription.
  ///
  /// In es, this message translates to:
  /// **'El camión se pesa al llegar para registrar los kilos de aceituna de cada lote. Este dato inicia la trazabilidad y permite calcular rendimientos al comparar el fruto recibido con el aceite obtenido.'**
  String get academyMapTruckDescription;

  /// No description provided for @academyMapReceptionTitle.
  ///
  /// In es, this message translates to:
  /// **'Toma de recepción'**
  String get academyMapReceptionTitle;

  /// No description provided for @academyMapReceptionDescription.
  ///
  /// In es, this message translates to:
  /// **'Tras el pesaje, la aceituna se descarga en la toma de recepción. Conviene procesarla cuanto antes para evitar fermentaciones, calentamientos y defectos sensoriales en el aceite.'**
  String get academyMapReceptionDescription;

  /// No description provided for @academyMapCleaningTitle.
  ///
  /// In es, this message translates to:
  /// **'Lavadora'**
  String get academyMapCleaningTitle;

  /// No description provided for @academyMapCleaningDescription.
  ///
  /// In es, this message translates to:
  /// **'La lavadora y el sistema de limpieza retiran hojas, ramas, tierra, piedras y otros materiales. Esto protege la maquinaria y evita que impurezas alteren el sabor o la limpieza del AOVE.'**
  String get academyMapCleaningDescription;

  /// No description provided for @academyMapHopperTitle.
  ///
  /// In es, this message translates to:
  /// **'Tolvas'**
  String get academyMapHopperTitle;

  /// No description provided for @academyMapHopperDescription.
  ///
  /// In es, this message translates to:
  /// **'La cinta transporta la aceituna limpia hasta las tolvas, que regulan la entrada al molino. Un flujo continuo evita paradas, acumulaciones y tiempos de espera innecesarios.'**
  String get academyMapHopperDescription;

  /// No description provided for @academyMapMillingTitle.
  ///
  /// In es, this message translates to:
  /// **'Molino'**
  String get academyMapMillingTitle;

  /// No description provided for @academyMapMillingDescription.
  ///
  /// In es, this message translates to:
  /// **'El molino rompe pulpa, piel y hueso para liberar el aceite contenido en las células de la aceituna. El objetivo es obtener una pasta homogénea sin calentarla en exceso.'**
  String get academyMapMillingDescription;

  /// No description provided for @academyMapBeatingTitle.
  ///
  /// In es, this message translates to:
  /// **'Batidoras'**
  String get academyMapBeatingTitle;

  /// No description provided for @academyMapBeatingDescription.
  ///
  /// In es, this message translates to:
  /// **'En las batidoras, la pasta se mueve lentamente para que las pequeñas gotas de aceite se unan en gotas mayores. Tiempo, temperatura y contacto con oxígeno influyen mucho en aromas, rendimiento y calidad.'**
  String get academyMapBeatingDescription;

  /// No description provided for @academyMapExtractionTitle.
  ///
  /// In es, this message translates to:
  /// **'Decanter'**
  String get academyMapExtractionTitle;

  /// No description provided for @academyMapExtractionDescription.
  ///
  /// In es, this message translates to:
  /// **'El decanter usa centrifugación horizontal para separar fases por densidad: aceite, agua de vegetación y orujo formado por hueso y pulpa. Es el corazón de la extracción mecánica.'**
  String get academyMapExtractionDescription;

  /// No description provided for @academyMapCentrifugeTitle.
  ///
  /// In es, this message translates to:
  /// **'Centrifugadora vertical'**
  String get academyMapCentrifugeTitle;

  /// No description provided for @academyMapCentrifugeDescription.
  ///
  /// In es, this message translates to:
  /// **'La centrifugadora vertical afina el aceite que sale del decanter, retirando agua y pequeñas partículas sólidas. Así se mejora su estabilidad antes de pasar a bodega.'**
  String get academyMapCentrifugeDescription;

  /// No description provided for @academyMapCellarTitle.
  ///
  /// In es, this message translates to:
  /// **'Bodega'**
  String get academyMapCellarTitle;

  /// No description provided for @academyMapCellarDescription.
  ///
  /// In es, this message translates to:
  /// **'En bodega, el aceite se guarda en depósitos cerrados y protegidos de luz, oxígeno y cambios bruscos de temperatura. Una buena conservación ayuda a mantener aromas, color y vida útil.'**
  String get academyMapCellarDescription;

  /// No description provided for @academyMapLaboratoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Laboratorio'**
  String get academyMapLaboratoryTitle;

  /// No description provided for @academyMapLaboratoryDescription.
  ///
  /// In es, this message translates to:
  /// **'El laboratorio analiza muestras para comprobar parámetros básicos de calidad y detectar posibles desviaciones. Estos controles ayudan a decidir clasificación, conservación y destino del aceite.'**
  String get academyMapLaboratoryDescription;

  /// No description provided for @academyMapBottlingTitle.
  ///
  /// In es, this message translates to:
  /// **'Sala de envasado'**
  String get academyMapBottlingTitle;

  /// No description provided for @academyMapBottlingDescription.
  ///
  /// In es, this message translates to:
  /// **'En la sala de envasado, el aceite pasa a botellas, latas o estuches. El envase lo protege de luz y oxígeno, dos factores que aceleran la pérdida de calidad.'**
  String get academyMapBottlingDescription;

  /// No description provided for @academyMapDispatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Almacén'**
  String get academyMapDispatchTitle;

  /// No description provided for @academyMapDispatchDescription.
  ///
  /// In es, this message translates to:
  /// **'El producto terminado se almacena ordenado por formato y lote hasta preparar pedidos. Esta fase mantiene la trazabilidad y facilita que el AOVE llegue al cliente en buen estado.'**
  String get academyMapDispatchDescription;

  /// No description provided for @newAward.
  ///
  /// In es, this message translates to:
  /// **'Nuevo premio'**
  String get newAward;

  /// No description provided for @editAward.
  ///
  /// In es, this message translates to:
  /// **'Editar premio'**
  String get editAward;

  /// No description provided for @deleteAward.
  ///
  /// In es, this message translates to:
  /// **'Eliminar premio'**
  String get deleteAward;

  /// No description provided for @deleteAwardMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción eliminará el premio seleccionado.'**
  String get deleteAwardMessage;

  /// No description provided for @emptyAwardsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin premios publicados'**
  String get emptyAwardsTitle;

  /// No description provided for @emptyAwardsAdminMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade el primer reconocimiento para que aparezca en Home.'**
  String get emptyAwardsAdminMessage;

  /// No description provided for @viewAwardImage.
  ///
  /// In es, this message translates to:
  /// **'Ver imagen del premio'**
  String get viewAwardImage;

  /// No description provided for @viewAwardProductImage.
  ///
  /// In es, this message translates to:
  /// **'Ver imagen del producto premiado'**
  String get viewAwardProductImage;

  /// No description provided for @newProduct.
  ///
  /// In es, this message translates to:
  /// **'Nuevo producto'**
  String get newProduct;

  /// No description provided for @editProduct.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get editProduct;

  /// No description provided for @deleteProduct.
  ///
  /// In es, this message translates to:
  /// **'Eliminar producto'**
  String get deleteProduct;

  /// No description provided for @productCreated.
  ///
  /// In es, this message translates to:
  /// **'Producto creado'**
  String get productCreated;

  /// No description provided for @productType.
  ///
  /// In es, this message translates to:
  /// **'Tipo de producto'**
  String get productType;

  /// No description provided for @type.
  ///
  /// In es, this message translates to:
  /// **'Tipo'**
  String get type;

  /// No description provided for @productStatus.
  ///
  /// In es, this message translates to:
  /// **'Estado del producto'**
  String get productStatus;

  /// No description provided for @status.
  ///
  /// In es, this message translates to:
  /// **'Estado'**
  String get status;

  /// No description provided for @customization.
  ///
  /// In es, this message translates to:
  /// **'Personalización'**
  String get customization;

  /// No description provided for @unitsToChoose.
  ///
  /// In es, this message translates to:
  /// **'Unidades a elegir'**
  String get unitsToChoose;

  /// No description provided for @unitsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} unidades'**
  String unitsCount(int count);

  /// No description provided for @emptyCartTitle.
  ///
  /// In es, this message translates to:
  /// **'Carrito vacío'**
  String get emptyCartTitle;

  /// No description provided for @cartTitle.
  ///
  /// In es, this message translates to:
  /// **'Carrito ({count})'**
  String cartTitle(int count);

  /// No description provided for @emptyCartMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade productos para preparar el pedido.'**
  String get emptyCartMessage;

  /// No description provided for @openCart.
  ///
  /// In es, this message translates to:
  /// **'Abrir carrito'**
  String get openCart;

  /// No description provided for @finishOrder.
  ///
  /// In es, this message translates to:
  /// **'Finalizar pedido'**
  String get finishOrder;

  /// No description provided for @confirmOrder.
  ///
  /// In es, this message translates to:
  /// **'Confirmar pedido'**
  String get confirmOrder;

  /// No description provided for @shippingData.
  ///
  /// In es, this message translates to:
  /// **'Datos de envío'**
  String get shippingData;

  /// No description provided for @totalToPay.
  ///
  /// In es, this message translates to:
  /// **'Total a pagar'**
  String get totalToPay;

  /// No description provided for @paymentGatewayError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la pasarela de pago'**
  String get paymentGatewayError;

  /// No description provided for @unavailable.
  ///
  /// In es, this message translates to:
  /// **'No disponible'**
  String get unavailable;

  /// No description provided for @newExperience.
  ///
  /// In es, this message translates to:
  /// **'Nueva experiencia'**
  String get newExperience;

  /// No description provided for @editExperience.
  ///
  /// In es, this message translates to:
  /// **'Editar experiencia'**
  String get editExperience;

  /// No description provided for @deleteExperience.
  ///
  /// In es, this message translates to:
  /// **'Eliminar experiencia'**
  String get deleteExperience;

  /// No description provided for @experienceCreated.
  ///
  /// In es, this message translates to:
  /// **'Experiencia creada'**
  String get experienceCreated;

  /// No description provided for @experienceUpdated.
  ///
  /// In es, this message translates to:
  /// **'Experiencia actualizada'**
  String get experienceUpdated;

  /// No description provided for @experienceDeleted.
  ///
  /// In es, this message translates to:
  /// **'Experiencia eliminada'**
  String get experienceDeleted;

  /// No description provided for @deleteExperienceMessage.
  ///
  /// In es, this message translates to:
  /// **'Se eliminarán la experiencia, sus imágenes y sus fechas. Las reservas ya realizadas se conservarán en el historial.'**
  String get deleteExperienceMessage;

  /// No description provided for @book.
  ///
  /// In es, this message translates to:
  /// **'Reservar'**
  String get book;

  /// No description provided for @emptyExperiencesTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin experiencias'**
  String get emptyExperiencesTitle;

  /// No description provided for @emptyExperiencesAdminMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade la primera visita guiada para mostrarla aquí.'**
  String get emptyExperiencesAdminMessage;

  /// No description provided for @experiencesComingSoonTitle.
  ///
  /// In es, this message translates to:
  /// **'Experiencias próximamente'**
  String get experiencesComingSoonTitle;

  /// No description provided for @experiencesComingSoonMessage.
  ///
  /// In es, this message translates to:
  /// **'Las reservas de catas y visitas aparecerán aquí.'**
  String get experiencesComingSoonMessage;

  /// No description provided for @addProduct.
  ///
  /// In es, this message translates to:
  /// **'Añadir producto'**
  String get addProduct;

  /// No description provided for @productAdded.
  ///
  /// In es, this message translates to:
  /// **'Producto añadido'**
  String get productAdded;

  /// No description provided for @productUpdated.
  ///
  /// In es, this message translates to:
  /// **'Producto actualizado'**
  String get productUpdated;

  /// No description provided for @productDeletedOrDisabled.
  ///
  /// In es, this message translates to:
  /// **'Producto eliminado o desactivado'**
  String get productDeletedOrDisabled;

  /// No description provided for @deleteProductMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción eliminará el producto seleccionado.'**
  String get deleteProductMessage;

  /// No description provided for @emptyProductsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin productos'**
  String get emptyProductsTitle;

  /// No description provided for @emptyProductsAdminMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade el primer producto para mostrarlo en tienda.'**
  String get emptyProductsAdminMessage;

  /// No description provided for @emptyProductsClientMessage.
  ///
  /// In es, this message translates to:
  /// **'Los productos disponibles aparecerán aquí.'**
  String get emptyProductsClientMessage;

  /// No description provided for @requiredName.
  ///
  /// In es, this message translates to:
  /// **'Introduce el nombre'**
  String get requiredName;

  /// No description provided for @validPriceRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce un precio válido'**
  String get validPriceRequired;

  /// No description provided for @priceCannotBeNegative.
  ///
  /// In es, this message translates to:
  /// **'El precio no puede ser negativo'**
  String get priceCannotBeNegative;

  /// No description provided for @selectAtLeastOneVariety.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos una variedad'**
  String get selectAtLeastOneVariety;

  /// No description provided for @selectAtLeastOneImage.
  ///
  /// In es, this message translates to:
  /// **'Selecciona al menos una imagen'**
  String get selectAtLeastOneImage;

  /// No description provided for @productImageRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una imagen para el producto'**
  String get productImageRequired;

  /// No description provided for @varieties.
  ///
  /// In es, this message translates to:
  /// **'Variedades'**
  String get varieties;

  /// No description provided for @selectionComplete.
  ///
  /// In es, this message translates to:
  /// **'Selección completa'**
  String get selectionComplete;

  /// No description provided for @chooseRemainingUnits.
  ///
  /// In es, this message translates to:
  /// **'Elige {count}'**
  String chooseRemainingUnits(int count);

  /// No description provided for @couldNotAddProduct.
  ///
  /// In es, this message translates to:
  /// **'No se pudo añadir el producto'**
  String get couldNotAddProduct;

  /// No description provided for @allProducts.
  ///
  /// In es, this message translates to:
  /// **'Todos'**
  String get allProducts;

  /// No description provided for @filterProducts.
  ///
  /// In es, this message translates to:
  /// **'Filtrar productos'**
  String get filterProducts;

  /// No description provided for @openExperienceCart.
  ///
  /// In es, this message translates to:
  /// **'Abrir carrito de experiencias'**
  String get openExperienceCart;

  /// No description provided for @reservationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Reservas ({count})'**
  String reservationsTitle(int count);

  /// No description provided for @emptyReservationsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin reservas'**
  String get emptyReservationsTitle;

  /// No description provided for @emptyReservationsMessage.
  ///
  /// In es, this message translates to:
  /// **'Añade una experiencia para preparar la reserva.'**
  String get emptyReservationsMessage;

  /// No description provided for @finishReservation.
  ///
  /// In es, this message translates to:
  /// **'Finalizar reserva'**
  String get finishReservation;

  /// No description provided for @addReservation.
  ///
  /// In es, this message translates to:
  /// **'Añadir reserva'**
  String get addReservation;

  /// No description provided for @reservationAdded.
  ///
  /// In es, this message translates to:
  /// **'Reserva añadida'**
  String get reservationAdded;

  /// No description provided for @noExperienceSlotsAvailable.
  ///
  /// In es, this message translates to:
  /// **'No hay fechas con plazas suficientes'**
  String get noExperienceSlotsAvailable;

  /// No description provided for @confirmReservation.
  ///
  /// In es, this message translates to:
  /// **'Confirmar reserva'**
  String get confirmReservation;

  /// No description provided for @reservationData.
  ///
  /// In es, this message translates to:
  /// **'Datos de reserva'**
  String get reservationData;

  /// No description provided for @contactData.
  ///
  /// In es, this message translates to:
  /// **'Datos de contacto'**
  String get contactData;

  /// No description provided for @selectSchedule.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar horario'**
  String get selectSchedule;

  /// No description provided for @selectPeople.
  ///
  /// In es, this message translates to:
  /// **'Seleccionar personas'**
  String get selectPeople;

  /// No description provided for @people.
  ///
  /// In es, this message translates to:
  /// **'Personas'**
  String get people;

  /// No description provided for @peopleCount.
  ///
  /// In es, this message translates to:
  /// **'{count} personas'**
  String peopleCount(int count);

  /// No description provided for @date.
  ///
  /// In es, this message translates to:
  /// **'Fecha'**
  String get date;

  /// No description provided for @pricePerPerson.
  ///
  /// In es, this message translates to:
  /// **'Precio por persona'**
  String get pricePerPerson;

  /// No description provided for @googleMapsLink.
  ///
  /// In es, this message translates to:
  /// **'Enlace de Google Maps'**
  String get googleMapsLink;

  /// No description provided for @googleMapsLocation.
  ///
  /// In es, this message translates to:
  /// **'Ubicación en Google Maps'**
  String get googleMapsLocation;

  /// No description provided for @openLocationError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir la ubicación'**
  String get openLocationError;

  /// No description provided for @scheduledDates.
  ///
  /// In es, this message translates to:
  /// **'Fechas programadas'**
  String get scheduledDates;

  /// No description provided for @noDates.
  ///
  /// In es, this message translates to:
  /// **'Sin fechas'**
  String get noDates;

  /// No description provided for @durationMinutes.
  ///
  /// In es, this message translates to:
  /// **'Duración en minutos'**
  String get durationMinutes;

  /// No description provided for @minPeople.
  ///
  /// In es, this message translates to:
  /// **'Min. personas'**
  String get minPeople;

  /// No description provided for @maxPeople.
  ///
  /// In es, this message translates to:
  /// **'Max. personas'**
  String get maxPeople;

  /// No description provided for @addImages.
  ///
  /// In es, this message translates to:
  /// **'Añadir imágenes'**
  String get addImages;

  /// No description provided for @addDate.
  ///
  /// In es, this message translates to:
  /// **'Añadir fecha'**
  String get addDate;

  /// No description provided for @availableSlots.
  ///
  /// In es, this message translates to:
  /// **'Disponibles'**
  String get availableSlots;

  /// No description provided for @freeSlot.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get freeSlot;

  /// No description provided for @occupiedSlot.
  ///
  /// In es, this message translates to:
  /// **'Ocupado'**
  String get occupiedSlot;

  /// No description provided for @maxPeopleMustBeAtLeastMin.
  ///
  /// In es, this message translates to:
  /// **'El máximo de personas debe ser igual o mayor que el mínimo'**
  String get maxPeopleMustBeAtLeastMin;

  /// No description provided for @imageCarousel.
  ///
  /// In es, this message translates to:
  /// **'Carrusel de imágenes'**
  String get imageCarousel;

  /// No description provided for @noImages.
  ///
  /// In es, this message translates to:
  /// **'Sin imágenes'**
  String get noImages;

  /// No description provided for @visitDates.
  ///
  /// In es, this message translates to:
  /// **'Fechas de visita'**
  String get visitDates;

  /// No description provided for @selectShift.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un turno'**
  String get selectShift;

  /// No description provided for @shiftCount.
  ///
  /// In es, this message translates to:
  /// **'{count} turnos'**
  String shiftCount(int count);

  /// No description provided for @invalidDurationRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce una duración válida'**
  String get invalidDurationRequired;

  /// No description provided for @durationMustBePositive.
  ///
  /// In es, this message translates to:
  /// **'La duración debe ser mayor que 0'**
  String get durationMustBePositive;

  /// No description provided for @invalidValue.
  ///
  /// In es, this message translates to:
  /// **'Valor no válido'**
  String get invalidValue;

  /// No description provided for @valueMustBePositive.
  ///
  /// In es, this message translates to:
  /// **'Debe ser mayor que 0'**
  String get valueMustBePositive;

  /// No description provided for @googleMapsLinkRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce el enlace de Google Maps'**
  String get googleMapsLinkRequired;

  /// No description provided for @validGoogleMapsLinkRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce un enlace válido de Google Maps'**
  String get validGoogleMapsLinkRequired;

  /// No description provided for @readOneImageError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer una de las imágenes'**
  String get readOneImageError;

  /// No description provided for @selectImagesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron seleccionar las imágenes'**
  String get selectImagesError;

  /// No description provided for @validDurationBeforeDates.
  ///
  /// In es, this message translates to:
  /// **'Indica una duración válida antes de añadir fechas'**
  String get validDurationBeforeDates;

  /// No description provided for @noAvailableDates.
  ///
  /// In es, this message translates to:
  /// **'No hay fechas disponibles'**
  String get noAvailableDates;

  /// No description provided for @noAvailableTimesForDay.
  ///
  /// In es, this message translates to:
  /// **'No hay horarios disponibles para ese día'**
  String get noAvailableTimesForDay;

  /// No description provided for @awardCreated.
  ///
  /// In es, this message translates to:
  /// **'Premio creado'**
  String get awardCreated;

  /// No description provided for @awardUpdated.
  ///
  /// In es, this message translates to:
  /// **'Premio actualizado'**
  String get awardUpdated;

  /// No description provided for @awardDeleted.
  ///
  /// In es, this message translates to:
  /// **'Premio eliminado'**
  String get awardDeleted;

  /// No description provided for @enterYear.
  ///
  /// In es, this message translates to:
  /// **'Introduce el año'**
  String get enterYear;

  /// No description provided for @validYearRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce un año válido'**
  String get validYearRequired;

  /// No description provided for @awardImagesRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona las dos imágenes del premio'**
  String get awardImagesRequired;

  /// No description provided for @emptyAwardsClientMessage.
  ///
  /// In es, this message translates to:
  /// **'Los premios aparecerán aquí.'**
  String get emptyAwardsClientMessage;

  /// No description provided for @storyContent.
  ///
  /// In es, this message translates to:
  /// **'Contenido'**
  String get storyContent;

  /// No description provided for @addContent.
  ///
  /// In es, this message translates to:
  /// **'Añadir contenido'**
  String get addContent;

  /// No description provided for @deleteContent.
  ///
  /// In es, this message translates to:
  /// **'Eliminar contenido'**
  String get deleteContent;

  /// No description provided for @deleteContentMessage.
  ///
  /// In es, this message translates to:
  /// **'Esta acción eliminará este elemento de la galería.'**
  String get deleteContentMessage;

  /// No description provided for @contentUpdated.
  ///
  /// In es, this message translates to:
  /// **'Contenido actualizado'**
  String get contentUpdated;

  /// No description provided for @contentAdded.
  ///
  /// In es, this message translates to:
  /// **'Contenido añadido'**
  String get contentAdded;

  /// No description provided for @contentDeleted.
  ///
  /// In es, this message translates to:
  /// **'Contenido eliminado'**
  String get contentDeleted;

  /// No description provided for @noStoryConfigured.
  ///
  /// In es, this message translates to:
  /// **'No hay historia configurada'**
  String get noStoryConfigured;

  /// No description provided for @gallerySorted.
  ///
  /// In es, this message translates to:
  /// **'Galería ordenada'**
  String get gallerySorted;

  /// No description provided for @needTwoMediaToOrder.
  ///
  /// In es, this message translates to:
  /// **'Necesitas al menos dos elementos para ordenar'**
  String get needTwoMediaToOrder;

  /// No description provided for @corporateGallery.
  ///
  /// In es, this message translates to:
  /// **'GALERÍA CORPORATIVA'**
  String get corporateGallery;

  /// No description provided for @orderGallery.
  ///
  /// In es, this message translates to:
  /// **'Ordenar galería'**
  String get orderGallery;

  /// No description provided for @positionWithNumber.
  ///
  /// In es, this message translates to:
  /// **'Posición {position}'**
  String positionWithNumber(int position);

  /// No description provided for @order.
  ///
  /// In es, this message translates to:
  /// **'Ordenar'**
  String get order;

  /// No description provided for @selectedFileReadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo leer el archivo seleccionado'**
  String get selectedFileReadError;

  /// No description provided for @selectedFileError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo seleccionar el archivo'**
  String get selectedFileError;

  /// No description provided for @orderDetailOrderTitle.
  ///
  /// In es, this message translates to:
  /// **'Pedido'**
  String get orderDetailOrderTitle;

  /// No description provided for @orderDetailReservationTitle.
  ///
  /// In es, this message translates to:
  /// **'Reserva'**
  String get orderDetailReservationTitle;

  /// No description provided for @shippingDetails.
  ///
  /// In es, this message translates to:
  /// **'Datos de envío'**
  String get shippingDetails;

  /// No description provided for @customers.
  ///
  /// In es, this message translates to:
  /// **'Clientes'**
  String get customers;

  /// No description provided for @unnamedCustomer.
  ///
  /// In es, this message translates to:
  /// **'Cliente sin nombre'**
  String get unnamedCustomer;

  /// No description provided for @notesWithValue.
  ///
  /// In es, this message translates to:
  /// **'Notas: {notes}'**
  String notesWithValue(String notes);

  /// No description provided for @chatbotInputHint.
  ///
  /// In es, this message translates to:
  /// **'¿Qué te gustaría saber?'**
  String get chatbotInputHint;

  /// No description provided for @sendMessage.
  ///
  /// In es, this message translates to:
  /// **'Enviar mensaje'**
  String get sendMessage;

  /// No description provided for @clear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar'**
  String get clear;

  /// No description provided for @openDocumentError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el documento'**
  String get openDocumentError;

  /// No description provided for @chatbotWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Bienvenido al asistente\nde AOVE360'**
  String get chatbotWelcomeTitle;

  /// No description provided for @chatbotWelcomeMessage.
  ///
  /// In es, this message translates to:
  /// **'Puedes pedirme fichas de variedades,\ninformación de visitas y puntos,\no recomendaciones para elegir\nel AOVE adecuado.'**
  String get chatbotWelcomeMessage;

  /// No description provided for @tryThis.
  ///
  /// In es, this message translates to:
  /// **'Prueba con esto'**
  String get tryThis;

  /// No description provided for @sheets.
  ///
  /// In es, this message translates to:
  /// **'Fichas'**
  String get sheets;

  /// No description provided for @recommendations.
  ///
  /// In es, this message translates to:
  /// **'Recomendaciones'**
  String get recommendations;

  /// No description provided for @visits.
  ///
  /// In es, this message translates to:
  /// **'Visitas'**
  String get visits;

  /// No description provided for @orderShortId.
  ///
  /// In es, this message translates to:
  /// **'Pedido {id}'**
  String orderShortId(String id);

  /// No description provided for @itemSingular.
  ///
  /// In es, this message translates to:
  /// **'artículo'**
  String get itemSingular;

  /// No description provided for @itemPlural.
  ///
  /// In es, this message translates to:
  /// **'artículos'**
  String get itemPlural;

  /// No description provided for @send.
  ///
  /// In es, this message translates to:
  /// **'Enviar'**
  String get send;

  /// No description provided for @shipped.
  ///
  /// In es, this message translates to:
  /// **'Enviado'**
  String get shipped;

  /// No description provided for @orderMarkedShipped.
  ///
  /// In es, this message translates to:
  /// **'Pedido marcado como enviado'**
  String get orderMarkedShipped;

  /// No description provided for @paymentCanceled.
  ///
  /// In es, this message translates to:
  /// **'Pago cancelado'**
  String get paymentCanceled;

  /// No description provided for @paymentConfirmedUpdatingOrder.
  ///
  /// In es, this message translates to:
  /// **'Pago confirmado. Actualizando tu pedido...'**
  String get paymentConfirmedUpdatingOrder;

  /// No description provided for @orderCompletedSuccessfully.
  ///
  /// In es, this message translates to:
  /// **'Pedido completado correctamente'**
  String get orderCompletedSuccessfully;

  /// No description provided for @ordersCompletedTitle.
  ///
  /// In es, this message translates to:
  /// **'PEDIDOS REALIZADOS'**
  String get ordersCompletedTitle;

  /// No description provided for @reservedExperiencesTitle.
  ///
  /// In es, this message translates to:
  /// **'EXPERIENCIAS RESERVADAS'**
  String get reservedExperiencesTitle;

  /// No description provided for @emptyOrdersTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin pedidos'**
  String get emptyOrdersTitle;

  /// No description provided for @emptyCompletedOrdersText.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay pedidos completados.'**
  String get emptyCompletedOrdersText;

  /// No description provided for @emptyPurchasedProductsText.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay productos comprados'**
  String get emptyPurchasedProductsText;

  /// No description provided for @emptyReservedExperiencesText.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay experiencias reservadas'**
  String get emptyReservedExperiencesText;

  /// No description provided for @historyProductSingular.
  ///
  /// In es, this message translates to:
  /// **'producto'**
  String get historyProductSingular;

  /// No description provided for @historyProductPlural.
  ///
  /// In es, this message translates to:
  /// **'productos'**
  String get historyProductPlural;

  /// No description provided for @historyReservationSingular.
  ///
  /// In es, this message translates to:
  /// **'reserva'**
  String get historyReservationSingular;

  /// No description provided for @historyReservationPlural.
  ///
  /// In es, this message translates to:
  /// **'reservas'**
  String get historyReservationPlural;

  /// No description provided for @historyOrderDate.
  ///
  /// In es, this message translates to:
  /// **'Pedido {date}'**
  String historyOrderDate(String date);

  /// No description provided for @historyReservationDate.
  ///
  /// In es, this message translates to:
  /// **'Reserva {date}'**
  String historyReservationDate(String date);

  /// No description provided for @deletedProductFallback.
  ///
  /// In es, this message translates to:
  /// **'Producto eliminado'**
  String get deletedProductFallback;

  /// No description provided for @deletedExperienceFallback.
  ///
  /// In es, this message translates to:
  /// **'Experiencia eliminada'**
  String get deletedExperienceFallback;

  /// No description provided for @emptyDashboardExperiencesTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin experiencias'**
  String get emptyDashboardExperiencesTitle;

  /// No description provided for @emptyCompletedExperiencesText.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay reservas de experiencias completadas.'**
  String get emptyCompletedExperiencesText;

  /// No description provided for @reservationShortId.
  ///
  /// In es, this message translates to:
  /// **'Reserva {id}'**
  String reservationShortId(String id);

  /// No description provided for @shiftTime.
  ///
  /// In es, this message translates to:
  /// **'Turno {time}'**
  String shiftTime(String time);

  /// No description provided for @personSingular.
  ///
  /// In es, this message translates to:
  /// **'persona'**
  String get personSingular;

  /// No description provided for @personPlural.
  ///
  /// In es, this message translates to:
  /// **'personas'**
  String get personPlural;

  /// No description provided for @clientSingular.
  ///
  /// In es, this message translates to:
  /// **'cliente'**
  String get clientSingular;

  /// No description provided for @clientPlural.
  ///
  /// In es, this message translates to:
  /// **'clientes'**
  String get clientPlural;

  /// No description provided for @operationNotAllowed.
  ///
  /// In es, this message translates to:
  /// **'Acción no permitida'**
  String get operationNotAllowed;

  /// No description provided for @profileUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Perfil no disponible'**
  String get profileUnavailable;

  /// No description provided for @loadingDataError.
  ///
  /// In es, this message translates to:
  /// **'Error cargando datos'**
  String get loadingDataError;

  /// No description provided for @shopLoadingError.
  ///
  /// In es, this message translates to:
  /// **'Error cargando tienda'**
  String get shopLoadingError;

  /// No description provided for @appBootstrapError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar la aplicación'**
  String get appBootstrapError;

  /// No description provided for @notAuthenticated.
  ///
  /// In es, this message translates to:
  /// **'No hay usuario autenticado'**
  String get notAuthenticated;

  /// No description provided for @noPendingVerificationEmail.
  ///
  /// In es, this message translates to:
  /// **'No hay email pendiente de verificación'**
  String get noPendingVerificationEmail;

  /// No description provided for @emailAlreadyRegistered.
  ///
  /// In es, this message translates to:
  /// **'Este email ya está registrado'**
  String get emailAlreadyRegistered;

  /// No description provided for @createUserError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear el usuario'**
  String get createUserError;

  /// No description provided for @registrationError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar el registro'**
  String get registrationError;

  /// No description provided for @invalidCredentials.
  ///
  /// In es, this message translates to:
  /// **'Credenciales incorrectas'**
  String get invalidCredentials;

  /// No description provided for @loginError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar sesión'**
  String get loginError;

  /// No description provided for @googleLoginError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar sesión con Google'**
  String get googleLoginError;

  /// No description provided for @resendEmailError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo reenviar el correo'**
  String get resendEmailError;

  /// No description provided for @passwordResetEmailError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo enviar el correo de recuperación'**
  String get passwordResetEmailError;

  /// No description provided for @passwordResetEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce tu email para enviarte el enlace de recuperación'**
  String get passwordResetEmailRequired;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In es, this message translates to:
  /// **'Te hemos enviado un correo para cambiar tu contraseña'**
  String get passwordResetEmailSent;

  /// No description provided for @updatePasswordError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar la contraseña'**
  String get updatePasswordError;

  /// No description provided for @logoutError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cerrar sesión'**
  String get logoutError;

  /// No description provided for @emailNotConfirmed.
  ///
  /// In es, this message translates to:
  /// **'Debes confirmar tu email antes de iniciar sesión'**
  String get emailNotConfirmed;

  /// No description provided for @verificationLinkExpired.
  ///
  /// In es, this message translates to:
  /// **'El enlace de verificación ha caducado. Verifica tu cuenta desde el último email recibido.'**
  String get verificationLinkExpired;

  /// No description provided for @recoveryLinkInvalid.
  ///
  /// In es, this message translates to:
  /// **'El enlace de recuperación no es válido o ha caducado'**
  String get recoveryLinkInvalid;

  /// No description provided for @passwordMustBeDifferent.
  ///
  /// In es, this message translates to:
  /// **'La nueva contraseña debe ser diferente a la anterior'**
  String get passwordMustBeDifferent;

  /// No description provided for @waitBeforeRequestingEmail.
  ///
  /// In es, this message translates to:
  /// **'Espera un minuto antes de solicitar otro correo'**
  String get waitBeforeRequestingEmail;

  /// No description provided for @validEmailRequired.
  ///
  /// In es, this message translates to:
  /// **'Introduce un email válido'**
  String get validEmailRequired;

  /// No description provided for @weakPasswordError.
  ///
  /// In es, this message translates to:
  /// **'La contraseña no cumple los requisitos de seguridad'**
  String get weakPasswordError;

  /// No description provided for @connectionError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo conectar. Revisa tu conexión'**
  String get connectionError;

  /// No description provided for @operationFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación'**
  String get operationFailed;

  /// No description provided for @operationFailedWithStatus.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la operación ({status})'**
  String operationFailedWithStatus(String status);

  /// No description provided for @profileLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el perfil'**
  String get profileLoadError;

  /// No description provided for @settingsLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la configuración'**
  String get settingsLoadError;

  /// No description provided for @settingsSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la configuración'**
  String get settingsSaveError;

  /// No description provided for @loadOrdersError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los pedidos'**
  String get loadOrdersError;

  /// No description provided for @markOrderShippedError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo marcar el pedido como enviado'**
  String get markOrderShippedError;

  /// No description provided for @loadOrderError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el pedido'**
  String get loadOrderError;

  /// No description provided for @loadRecipesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las recetas'**
  String get loadRecipesError;

  /// No description provided for @createRecipeError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la receta'**
  String get createRecipeError;

  /// No description provided for @updateRecipeError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar la receta'**
  String get updateRecipeError;

  /// No description provided for @deleteRecipeError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar la receta'**
  String get deleteRecipeError;

  /// No description provided for @loadAwardsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los premios'**
  String get loadAwardsError;

  /// No description provided for @createAwardError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear el premio'**
  String get createAwardError;

  /// No description provided for @updateAwardError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el premio'**
  String get updateAwardError;

  /// No description provided for @deleteAwardError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar el premio'**
  String get deleteAwardError;

  /// No description provided for @loadStoryError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la historia'**
  String get loadStoryError;

  /// No description provided for @updateContentError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el contenido'**
  String get updateContentError;

  /// No description provided for @addContentError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo añadir el contenido'**
  String get addContentError;

  /// No description provided for @uploadFileError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo subir el archivo'**
  String get uploadFileError;

  /// No description provided for @deleteContentError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar el contenido'**
  String get deleteContentError;

  /// No description provided for @sortGalleryError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo ordenar la galería'**
  String get sortGalleryError;

  /// No description provided for @loadProductsError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los productos'**
  String get loadProductsError;

  /// No description provided for @loadExperiencesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las experiencias'**
  String get loadExperiencesError;

  /// No description provided for @loadCartError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el carrito'**
  String get loadCartError;

  /// No description provided for @loadExperienceCartError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el carrito de experiencias'**
  String get loadExperienceCartError;

  /// No description provided for @loadExperienceAvailabilityError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la disponibilidad de experiencias'**
  String get loadExperienceAvailabilityError;

  /// No description provided for @loadBonusesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar los bonos'**
  String get loadBonusesError;

  /// No description provided for @addProductToCartError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo añadir el producto al carrito'**
  String get addProductToCartError;

  /// No description provided for @addExperienceToCartError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo añadir la experiencia al carrito'**
  String get addExperienceToCartError;

  /// No description provided for @invalidPeopleCount.
  ///
  /// In es, this message translates to:
  /// **'El número de personas no es válido'**
  String get invalidPeopleCount;

  /// No description provided for @invalidQuantity.
  ///
  /// In es, this message translates to:
  /// **'La cantidad no es válida'**
  String get invalidQuantity;

  /// No description provided for @updateCartError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el carrito'**
  String get updateCartError;

  /// No description provided for @updateExperienceCartError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el carrito de experiencias'**
  String get updateExperienceCartError;

  /// No description provided for @emptyCartError.
  ///
  /// In es, this message translates to:
  /// **'El carrito está vacío'**
  String get emptyCartError;

  /// No description provided for @finishOrderError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo finalizar el pedido'**
  String get finishOrderError;

  /// No description provided for @emptyExperienceCartError.
  ///
  /// In es, this message translates to:
  /// **'El carrito de experiencias está vacío'**
  String get emptyExperienceCartError;

  /// No description provided for @startPaymentError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar el pago'**
  String get startPaymentError;

  /// No description provided for @finishReservationError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo finalizar la reserva'**
  String get finishReservationError;

  /// No description provided for @noDiscountBonusesAvailable.
  ///
  /// In es, this message translates to:
  /// **'No tienes bonos disponibles'**
  String get noDiscountBonusesAvailable;

  /// No description provided for @createProductError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear el producto'**
  String get createProductError;

  /// No description provided for @updateProductError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar el producto'**
  String get updateProductError;

  /// No description provided for @deleteProductError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar el producto'**
  String get deleteProductError;

  /// No description provided for @loadCreatedExperienceError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la experiencia creada'**
  String get loadCreatedExperienceError;

  /// No description provided for @createExperienceError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo crear la experiencia'**
  String get createExperienceError;

  /// No description provided for @loadExperienceError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar la experiencia'**
  String get loadExperienceError;

  /// No description provided for @updateExperienceError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo actualizar la experiencia'**
  String get updateExperienceError;

  /// No description provided for @deleteExperienceError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo eliminar la experiencia'**
  String get deleteExperienceError;

  /// No description provided for @productUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Producto no disponible'**
  String get productUnavailable;

  /// No description provided for @selectValidDate.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una fecha válida'**
  String get selectValidDate;

  /// No description provided for @slotNoLongerReservable.
  ///
  /// In es, this message translates to:
  /// **'Ese turno ya no se puede reservar'**
  String get slotNoLongerReservable;

  /// No description provided for @notEnoughSeatsForDate.
  ///
  /// In es, this message translates to:
  /// **'No quedan plazas suficientes para esa fecha'**
  String get notEnoughSeatsForDate;

  /// No description provided for @validateCartAvailabilityError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo validar la disponibilidad del carrito'**
  String get validateCartAvailabilityError;

  /// No description provided for @selectImageRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona una imagen'**
  String get selectImageRequired;

  /// No description provided for @emptyNameError.
  ///
  /// In es, this message translates to:
  /// **'El nombre no puede estar vacío'**
  String get emptyNameError;

  /// No description provided for @emptyDescriptionError.
  ///
  /// In es, this message translates to:
  /// **'La descripción no puede estar vacía'**
  String get emptyDescriptionError;

  /// No description provided for @emptyTypeError.
  ///
  /// In es, this message translates to:
  /// **'El tipo no puede estar vacío'**
  String get emptyTypeError;

  /// No description provided for @validProductTypeRequired.
  ///
  /// In es, this message translates to:
  /// **'Selecciona un tipo de producto válido'**
  String get validProductTypeRequired;

  /// No description provided for @invalidPriceError.
  ///
  /// In es, this message translates to:
  /// **'El precio no es válido'**
  String get invalidPriceError;

  /// No description provided for @configurationSlotsRequired.
  ///
  /// In es, this message translates to:
  /// **'Indica cuántas unidades se configuran'**
  String get configurationSlotsRequired;

  /// No description provided for @addAtLeastOneVariety.
  ///
  /// In es, this message translates to:
  /// **'Añade al menos una variedad'**
  String get addAtLeastOneVariety;

  /// No description provided for @availableVarietiesOnly.
  ///
  /// In es, this message translates to:
  /// **'Selecciona solo variedades disponibles'**
  String get availableVarietiesOnly;

  /// No description provided for @emptyGoogleMapsLinkError.
  ///
  /// In es, this message translates to:
  /// **'El enlace de Google Maps no puede estar vacío'**
  String get emptyGoogleMapsLinkError;

  /// No description provided for @invalidDurationError.
  ///
  /// In es, this message translates to:
  /// **'La duración no es válida'**
  String get invalidDurationError;

  /// No description provided for @invalidMinPeopleError.
  ///
  /// In es, this message translates to:
  /// **'El mínimo de personas no es válido'**
  String get invalidMinPeopleError;

  /// No description provided for @duplicateDatesError.
  ///
  /// In es, this message translates to:
  /// **'Hay fechas duplicadas'**
  String get duplicateDatesError;

  /// No description provided for @overlappingDatesError.
  ///
  /// In es, this message translates to:
  /// **'Hay fechas que se solapan entre sí'**
  String get overlappingDatesError;

  /// No description provided for @misconfiguredProductError.
  ///
  /// In es, this message translates to:
  /// **'El producto no está bien configurado'**
  String get misconfiguredProductError;

  /// No description provided for @selectExactUnits.
  ///
  /// In es, this message translates to:
  /// **'Selecciona exactamente {count} unidades'**
  String selectExactUnits(int count);

  /// No description provided for @minimumReservationPeople.
  ///
  /// In es, this message translates to:
  /// **'La reserva mínima es de {count} personas'**
  String minimumReservationPeople(int count);

  /// No description provided for @onlyRemainingSeats.
  ///
  /// In es, this message translates to:
  /// **'Solo quedan {count} plazas para esa fecha'**
  String onlyRemainingSeats(int count);

  /// No description provided for @emptyTitleError.
  ///
  /// In es, this message translates to:
  /// **'El título no puede estar vacío'**
  String get emptyTitleError;

  /// No description provided for @emptyOilRecommendationError.
  ///
  /// In es, this message translates to:
  /// **'La recomendación de aceite no puede estar vacía'**
  String get emptyOilRecommendationError;

  /// No description provided for @emptyIngredientsError.
  ///
  /// In es, this message translates to:
  /// **'Los ingredientes no pueden estar vacíos'**
  String get emptyIngredientsError;

  /// No description provided for @emptyPreparationError.
  ///
  /// In es, this message translates to:
  /// **'La preparación no puede estar vacía'**
  String get emptyPreparationError;

  /// No description provided for @loadChatbotResponsesError.
  ///
  /// In es, this message translates to:
  /// **'No se pudieron cargar las respuestas del asistente'**
  String get loadChatbotResponsesError;

  /// No description provided for @chatbotResponseError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo obtener una respuesta del asistente'**
  String get chatbotResponseError;

  /// No description provided for @emptyContentError.
  ///
  /// In es, this message translates to:
  /// **'El contenido no puede estar vacío'**
  String get emptyContentError;

  /// No description provided for @emptyUrlError.
  ///
  /// In es, this message translates to:
  /// **'La URL no puede estar vacía'**
  String get emptyUrlError;

  /// No description provided for @emptyFileError.
  ///
  /// In es, this message translates to:
  /// **'El archivo está vacío'**
  String get emptyFileError;

  /// No description provided for @galleryChangedRetry.
  ///
  /// In es, this message translates to:
  /// **'La galería ha cambiado. Vuelve a intentarlo'**
  String get galleryChangedRetry;

  /// No description provided for @paymentGatewayWithStatusError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo iniciar la pasarela de pago ({status})'**
  String paymentGatewayWithStatusError(String status);

  /// No description provided for @oneVariety.
  ///
  /// In es, this message translates to:
  /// **'Una variedad'**
  String get oneVariety;

  /// No description provided for @cartProductUnavailable.
  ///
  /// In es, this message translates to:
  /// **'\"{productName}\" ya no está disponible. Quítalo del carrito para continuar.'**
  String cartProductUnavailable(String productName);

  /// No description provided for @cartVarietyUnavailable.
  ///
  /// In es, this message translates to:
  /// **'\"{varietyName}\" ya no está disponible en \"{productName}\". Quita ese producto del carrito para continuar.'**
  String cartVarietyUnavailable(String varietyName, String productName);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
