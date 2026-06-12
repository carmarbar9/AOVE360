import 'package:aove360/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

extension LocalizedErrorBuildContext on BuildContext {
  String localizedErrorText(String message) {
    return LocalizedErrorText.translate(AppLocalizations.of(this), message);
  }
}

class LocalizedErrorText {
  const LocalizedErrorText._();

  static String translate(AppLocalizations l10n, String message) {
    final normalized = _normalize(message);

    final exactUnits = RegExp(
      r'^selecciona exactamente (\d+) unidades$',
    ).firstMatch(normalized);
    if (exactUnits != null) {
      return l10n.selectExactUnits(int.parse(exactUnits.group(1)!));
    }

    final minimumPeople = RegExp(
      r'^la reserva minima es de (\d+) personas$',
    ).firstMatch(normalized);
    if (minimumPeople != null) {
      return l10n.minimumReservationPeople(int.parse(minimumPeople.group(1)!));
    }

    final remainingSeats = RegExp(
      r'^solo quedan (\d+) plazas para esa fecha$',
    ).firstMatch(normalized);
    if (remainingSeats != null) {
      return l10n.onlyRemainingSeats(int.parse(remainingSeats.group(1)!));
    }

    if (normalized.startsWith('no se pudo completar la operacion (')) {
      return l10n.operationFailedWithStatus(_parenthesizedValue(message));
    }

    if (normalized.startsWith('no se pudo iniciar la pasarela de pago (')) {
      return l10n.paymentGatewayWithStatusError(_parenthesizedValue(message));
    }

    final unavailableProduct = RegExp(
      r'^"(.+)" ya no esta disponible\. quitalo del carrito para continuar\.$',
    ).firstMatch(normalized);
    if (unavailableProduct != null) {
      return l10n.cartProductUnavailable(
        _quotedValue(message) ?? unavailableProduct.group(1)!,
      );
    }

    final unavailableVariety = RegExp(
      r'^(.+) ya no esta disponible en "(.+)"\. quita ese producto del carrito para continuar\.$',
    ).firstMatch(normalized);
    if (unavailableVariety != null) {
      final quoted = RegExp(r'"([^"]+)"').allMatches(message).toList();
      final varietyName = quoted.isNotEmpty
          ? quoted.first.group(1)!
          : l10n.oneVariety;
      final productName = quoted.length > 1
          ? quoted[1].group(1)!
          : unavailableVariety.group(2)!;
      return l10n.cartVarietyUnavailable(varietyName, productName);
    }

    return switch (normalized) {
      'accion no permitida' => l10n.operationNotAllowed,
      'perfil no disponible' => l10n.profileUnavailable,
      'error cargando datos' => l10n.loadingDataError,
      'error cargando tienda' => l10n.shopLoadingError,
      'no se pudo iniciar la aplicacion' => l10n.appBootstrapError,
      'no hay usuario autenticado' => l10n.notAuthenticated,
      'no hay email pendiente de verificacion' =>
        l10n.noPendingVerificationEmail,
      'este email ya esta registrado' => l10n.emailAlreadyRegistered,
      'no se pudo crear el usuario' => l10n.createUserError,
      'no se pudo completar el registro' => l10n.registrationError,
      'credenciales incorrectas' => l10n.invalidCredentials,
      'no se pudo iniciar sesion' => l10n.loginError,
      'no se pudo iniciar sesion con google' => l10n.googleLoginError,
      'no se pudo reenviar el correo' => l10n.resendEmailError,
      'no se pudo enviar el correo de recuperacion' =>
        l10n.passwordResetEmailError,
      'introduce tu email para enviarte el enlace de recuperacion' =>
        l10n.passwordResetEmailRequired,
      'te hemos enviado un correo para cambiar tu contrasena' =>
        l10n.passwordResetEmailSent,
      'no se pudo actualizar la contrasena' => l10n.updatePasswordError,
      'no se pudo cerrar sesion' => l10n.logoutError,
      'debes confirmar tu email antes de iniciar sesion' =>
        l10n.emailNotConfirmed,
      'el enlace de verificacion ha caducado. verifica tu cuenta desde el ultimo email recibido.' =>
        l10n.verificationLinkExpired,
      'el enlace de recuperacion no es valido o ha caducado' =>
        l10n.recoveryLinkInvalid,
      'la nueva contrasena debe ser diferente a la anterior' =>
        l10n.passwordMustBeDifferent,
      'espera un minuto antes de solicitar otro correo' =>
        l10n.waitBeforeRequestingEmail,
      'introduce un email valido' => l10n.validEmailRequired,
      'la contrasena no cumple los requisitos de seguridad' =>
        l10n.weakPasswordError,
      'no se pudo conectar. revisa tu conexion' => l10n.connectionError,
      'no se pudo completar la operacion' => l10n.operationFailed,
      'error obteniendo perfil' => l10n.profileLoadError,
      'no se pudo cargar el perfil' => l10n.profileLoadError,
      'no se pudo cargar la configuracion' => l10n.settingsLoadError,
      'no se pudo guardar la configuracion' => l10n.settingsSaveError,
      'no se pudieron cargar los pedidos' => l10n.loadOrdersError,
      'no se pudo marcar el pedido como enviado' => l10n.markOrderShippedError,
      'no se pudo cargar el pedido' => l10n.loadOrderError,
      'no se pudieron cargar las recetas' => l10n.loadRecipesError,
      'no se pudo crear la receta' => l10n.createRecipeError,
      'no se pudo actualizar la receta' => l10n.updateRecipeError,
      'no se pudo eliminar la receta' => l10n.deleteRecipeError,
      'no se pudieron cargar los premios' => l10n.loadAwardsError,
      'no se pudo crear el premio' => l10n.createAwardError,
      'no se pudo actualizar el premio' => l10n.updateAwardError,
      'no se pudo eliminar el premio' => l10n.deleteAwardError,
      'no se pudo cargar la historia' => l10n.loadStoryError,
      'no se pudo actualizar el contenido' => l10n.updateContentError,
      'no se pudo anadir el contenido' => l10n.addContentError,
      'no se pudo subir el archivo' => l10n.uploadFileError,
      'no se pudo eliminar el contenido' => l10n.deleteContentError,
      'no se pudo ordenar la galeria' => l10n.sortGalleryError,
      'no se pudieron cargar los productos' => l10n.loadProductsError,
      'no se pudieron cargar las experiencias' => l10n.loadExperiencesError,
      'no se pudo cargar el carrito' => l10n.loadCartError,
      'no se pudo cargar el carrito de experiencias' =>
        l10n.loadExperienceCartError,
      'no se pudo cargar la disponibilidad de experiencias' =>
        l10n.loadExperienceAvailabilityError,
      'no se pudieron cargar los bonos' => l10n.loadBonusesError,
      'no se pudo anadir el producto al carrito' => l10n.addProductToCartError,
      'no se pudo anadir la experiencia al carrito' =>
        l10n.addExperienceToCartError,
      'el numero de personas no es valido' => l10n.invalidPeopleCount,
      'la cantidad no es valida' => l10n.invalidQuantity,
      'no se pudo actualizar el carrito' => l10n.updateCartError,
      'no se pudo actualizar el carrito de experiencias' =>
        l10n.updateExperienceCartError,
      'no se pudo eliminar el producto' => l10n.deleteProductError,
      'el carrito esta vacio' => l10n.emptyCartError,
      'no se pudo finalizar el pedido' => l10n.finishOrderError,
      'el carrito de experiencias esta vacio' => l10n.emptyExperienceCartError,
      'no se pudo iniciar el pago' => l10n.startPaymentError,
      'no se pudo finalizar la reserva' => l10n.finishReservationError,
      'no tienes bonos disponibles' => l10n.noDiscountBonusesAvailable,
      'no se pudo crear el producto' => l10n.createProductError,
      'no se pudo actualizar el producto' => l10n.updateProductError,
      'selecciona al menos una imagen' => l10n.selectAtLeastOneImage,
      'no se pudo cargar la experiencia creada' =>
        l10n.loadCreatedExperienceError,
      'no se pudo crear la experiencia' => l10n.createExperienceError,
      'no se pudo cargar la experiencia' => l10n.loadExperienceError,
      'no se pudo actualizar la experiencia' => l10n.updateExperienceError,
      'no se pudo eliminar la experiencia' => l10n.deleteExperienceError,
      'producto no disponible' => l10n.productUnavailable,
      'selecciona una fecha valida' => l10n.selectValidDate,
      'ese turno ya no se puede reservar' => l10n.slotNoLongerReservable,
      'no quedan plazas suficientes para esa fecha' =>
        l10n.notEnoughSeatsForDate,
      'no se pudo validar la disponibilidad del carrito' =>
        l10n.validateCartAvailabilityError,
      'selecciona una imagen' => l10n.selectImageRequired,
      'selecciona una imagen para la receta' => l10n.recipeImageRequired,
      'no se pudo leer la imagen seleccionada' => l10n.readSelectedImageError,
      'el nombre no puede estar vacio' => l10n.emptyNameError,
      'la descripcion no puede estar vacia' => l10n.emptyDescriptionError,
      'el tipo no puede estar vacio' => l10n.emptyTypeError,
      'selecciona un tipo de producto valido' => l10n.validProductTypeRequired,
      'el precio no es valido' => l10n.invalidPriceError,
      'indica cuantas unidades se configuran' =>
        l10n.configurationSlotsRequired,
      'anade al menos una variedad' => l10n.addAtLeastOneVariety,
      'selecciona solo variedades disponibles' => l10n.availableVarietiesOnly,
      'el enlace de google maps no puede estar vacio' =>
        l10n.emptyGoogleMapsLinkError,
      'introduce un enlace valido de google maps' =>
        l10n.validGoogleMapsLinkRequired,
      'la duracion no es valida' => l10n.invalidDurationError,
      'el minimo de personas no es valido' => l10n.invalidMinPeopleError,
      'el maximo de personas debe ser igual o mayor que el minimo' =>
        l10n.maxPeopleMustBeAtLeastMin,
      'hay fechas duplicadas' => l10n.duplicateDatesError,
      'hay fechas que se solapan entre si' => l10n.overlappingDatesError,
      'el producto no esta bien configurado' => l10n.misconfiguredProductError,
      'el titulo no puede estar vacio' => l10n.emptyTitleError,
      'la recomendacion de aceite no puede estar vacia' =>
        l10n.emptyOilRecommendationError,
      'los ingredientes no pueden estar vacios' => l10n.emptyIngredientsError,
      'la preparacion no puede estar vacia' => l10n.emptyPreparationError,
      'no se pudieron cargar las respuestas del asistente' =>
        l10n.loadChatbotResponsesError,
      'no se pudo obtener una respuesta del asistente' =>
        l10n.chatbotResponseError,
      'no hay historia configurada' => l10n.noStoryConfigured,
      'la galeria ha cambiado. vuelve a intentarlo' =>
        l10n.galleryChangedRetry,
      'el contenido no puede estar vacio' => l10n.emptyContentError,
      'la url no puede estar vacia' => l10n.emptyUrlError,
      'el archivo esta vacio' => l10n.emptyFileError,
      'selecciona las imagenes del premio' => l10n.awardImagesRequired,
      _ => message,
    };
  }

  static String _parenthesizedValue(String message) {
    return RegExp(r'\(([^)]+)\)$').firstMatch(message)?.group(1) ?? '';
  }

  static String? _quotedValue(String message) {
    return RegExp(r'"([^"]+)"').firstMatch(message)?.group(1);
  }

  static String _normalize(String message) {
    return message
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll(RegExp(r'\s+'), ' ');
  }
}
