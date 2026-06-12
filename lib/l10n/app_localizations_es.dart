// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'AOVE360';

  @override
  String get email => 'Email';

  @override
  String get password => 'Contraseña';

  @override
  String get confirmPassword => 'Confirmar contraseña';

  @override
  String get newPassword => 'Nueva contraseña';

  @override
  String get forgotPasswordQuestion => '¿Has olvidado tu contraseña? ';

  @override
  String get tapHere => 'Pulsa aquí';

  @override
  String get continueWithGoogle => 'Continúa con Google';

  @override
  String get login => 'Iniciar sesión';

  @override
  String get noAccountQuestion => '¿No tienes cuenta? ';

  @override
  String get registerCta => '¡Regístrate!';

  @override
  String get register => 'Regístrate';

  @override
  String get alreadyHaveAccountQuestion => '¿Ya tienes cuenta? ';

  @override
  String get loginCta => '¡Inicia sesión!';

  @override
  String get changePassword => 'Cambia tu contraseña';

  @override
  String get backToLogin => 'Volver al login';

  @override
  String get update => 'Actualizar';

  @override
  String get verificationEmailSent =>
      'Te hemos enviado un correo de verificación.';

  @override
  String get verificationInstructions =>
      'Revisa tu email y confirma tu cuenta antes de iniciar sesión.';

  @override
  String get verificationResendHelp =>
      'Si no lo has recibido, puedes solicitar un nuevo correo.';

  @override
  String resendIn(int seconds) {
    return 'Reenviar en ${seconds}s';
  }

  @override
  String get resendEmail => 'Reenviar email';

  @override
  String get navHome => 'Inicio';

  @override
  String get navShop => 'Tienda';

  @override
  String get navChatbot => 'Chatbot';

  @override
  String get navAcademy => 'Academia';

  @override
  String get navProfile => 'Perfil';

  @override
  String get profileOf => 'Perfil de';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get map => 'Mapa';

  @override
  String get recipes => 'Recetas';

  @override
  String get story => 'Historia';

  @override
  String get awards => 'Premios';

  @override
  String get loading => 'Cargando';

  @override
  String get image => 'Imagen';

  @override
  String get video => 'Vídeo';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get delete => 'Eliminar';

  @override
  String get save => 'Guardar';

  @override
  String get retry => 'Reintentar';

  @override
  String get add => 'Añadir';

  @override
  String get edit => 'Editar';

  @override
  String get select => 'Seleccionar';

  @override
  String get settings => 'Ajustes';

  @override
  String get language => 'Idioma';

  @override
  String get theme => 'Tema';

  @override
  String get lightTheme => 'Claro';

  @override
  String get darkTheme => 'Oscuro';

  @override
  String get spanish => 'Español';

  @override
  String get english => 'English';

  @override
  String get logout => 'Cerrar sesión';

  @override
  String get logoutSubtitle => 'Salir de la cuenta';

  @override
  String get changeLanguage => 'Cambiar idioma';

  @override
  String get changeTheme => 'Cambiar tema';

  @override
  String get openSettings => 'Abrir ajustes';

  @override
  String get currentPoints => 'Puntos actuales';

  @override
  String get discountBonuses => 'Bonos 10%';

  @override
  String availableBonusMessage(int count) {
    return 'Tienes $count bono(s) del 10% disponibles para tu próxima compra.';
  }

  @override
  String missingPointsBonusMessage(int count) {
    return 'Faltan $count puntos para conseguir un bono del 10%.';
  }

  @override
  String get fullName => 'Nombre completo';

  @override
  String get address => 'Dirección';

  @override
  String get city => 'Ciudad';

  @override
  String get postalCodeShort => 'CP';

  @override
  String get province => 'Provincia';

  @override
  String get country => 'País';

  @override
  String get phone => 'Teléfono';

  @override
  String get notes => 'Notas';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get shipping => 'Envío';

  @override
  String get free => 'Gratis';

  @override
  String get points => 'Puntos';

  @override
  String pointsValue(int points) {
    return '$points pts';
  }

  @override
  String get total => 'Total';

  @override
  String bonusPercent(int percent) {
    return 'Bono $percent%';
  }

  @override
  String useBonusPercent(int percent) {
    return 'Usar bono $percent%';
  }

  @override
  String get notApplicable => 'No aplica';

  @override
  String get products => 'Productos';

  @override
  String get experiences => 'Experiencias';

  @override
  String get selectExperience => 'Seleccionar experiencia';

  @override
  String get available => 'Disponible';

  @override
  String get soldOut => 'Agotado';

  @override
  String get simple => 'Simple';

  @override
  String get configurable => 'Configurable';

  @override
  String get name => 'Nombre';

  @override
  String get description => 'Descripción';

  @override
  String get price => 'Precio';

  @override
  String get title => 'Título';

  @override
  String get year => 'Año';

  @override
  String get selectProductImage => 'Seleccionar imagen de producto';

  @override
  String get selectRecipeImage => 'Seleccionar imagen de receta';

  @override
  String get recipeImage => 'Imagen receta';

  @override
  String get currentImage => 'Imagen actual';

  @override
  String get noImage => 'Sin imagen';

  @override
  String get readSelectedImageError => 'No se pudo leer la imagen seleccionada';

  @override
  String get selectImageError => 'No se pudo seleccionar la imagen';

  @override
  String get recipeImageRequired => 'Selecciona una imagen para la receta';

  @override
  String get requiredTitle => 'Introduce el título';

  @override
  String get requiredDescription => 'Introduce la descripción';

  @override
  String get requiredContent => 'Introduce el contenido';

  @override
  String get requiredOilRecommendation => 'Introduce la recomendación';

  @override
  String get requiredIngredients => 'Introduce ingredientes';

  @override
  String get requiredPreparation => 'Introduce la preparación';

  @override
  String get awardImage => 'Imagen premio';

  @override
  String get award => 'Premio';

  @override
  String get awardedProduct => 'Producto';

  @override
  String get productImage => 'Imagen producto';

  @override
  String get galleryEmpty => 'Galería sin contenido';

  @override
  String get galleryAdminMessage =>
      'Añade imágenes o vídeos para mostrar la historia de la marca.';

  @override
  String get galleryClientMessage =>
      'Las imágenes y vídeos de la marca aparecerán aquí.';

  @override
  String get emptyRecipesTitle => 'Sin recetas publicadas';

  @override
  String get emptyRecipesAdminMessage =>
      'Añade la primera receta para mostrarla en la academia.';

  @override
  String get emptyRecipesClientMessage =>
      'Las recetas con AOVE aparecerán aquí.';

  @override
  String get newRecipe => 'Nueva receta';

  @override
  String get editRecipe => 'Editar receta';

  @override
  String get deleteRecipe => 'Eliminar receta';

  @override
  String get deleteRecipeMessage =>
      'Esta acción eliminará la receta seleccionada.';

  @override
  String get recipeCreated => 'Receta creada';

  @override
  String get recipeUpdated => 'Receta actualizada';

  @override
  String get recipeDeleted => 'Receta eliminada';

  @override
  String get oilRecommendation => 'Recomendación de aceite';

  @override
  String get ingredients => 'Ingredientes';

  @override
  String get ingredientsHint => 'Un ingrediente por línea o separado por comas';

  @override
  String get preparation => 'Preparación';

  @override
  String get preparationHint => 'Un paso por línea';

  @override
  String get oilPairing => 'Maridaje AOVE';

  @override
  String ingredientStepCount(int ingredientCount, int stepCount) {
    return '$ingredientCount ingredientes - $stepCount pasos';
  }

  @override
  String get previous => 'Anterior';

  @override
  String get next => 'Siguiente';

  @override
  String academyMapStepCount(int current, int total) {
    return 'Fase $current de $total';
  }

  @override
  String get academyMapTruckTitle => 'Báscula';

  @override
  String get academyMapTruckDescription =>
      'El camión se pesa al llegar para registrar los kilos de aceituna de cada lote. Este dato inicia la trazabilidad y permite calcular rendimientos al comparar el fruto recibido con el aceite obtenido.';

  @override
  String get academyMapReceptionTitle => 'Toma de recepción';

  @override
  String get academyMapReceptionDescription =>
      'Tras el pesaje, la aceituna se descarga en la toma de recepción. Conviene procesarla cuanto antes para evitar fermentaciones, calentamientos y defectos sensoriales en el aceite.';

  @override
  String get academyMapCleaningTitle => 'Lavadora';

  @override
  String get academyMapCleaningDescription =>
      'La lavadora y el sistema de limpieza retiran hojas, ramas, tierra, piedras y otros materiales. Esto protege la maquinaria y evita que impurezas alteren el sabor o la limpieza del AOVE.';

  @override
  String get academyMapHopperTitle => 'Tolvas';

  @override
  String get academyMapHopperDescription =>
      'La cinta transporta la aceituna limpia hasta las tolvas, que regulan la entrada al molino. Un flujo continuo evita paradas, acumulaciones y tiempos de espera innecesarios.';

  @override
  String get academyMapMillingTitle => 'Molino';

  @override
  String get academyMapMillingDescription =>
      'El molino rompe pulpa, piel y hueso para liberar el aceite contenido en las células de la aceituna. El objetivo es obtener una pasta homogénea sin calentarla en exceso.';

  @override
  String get academyMapBeatingTitle => 'Batidoras';

  @override
  String get academyMapBeatingDescription =>
      'En las batidoras, la pasta se mueve lentamente para que las pequeñas gotas de aceite se unan en gotas mayores. Tiempo, temperatura y contacto con oxígeno influyen mucho en aromas, rendimiento y calidad.';

  @override
  String get academyMapExtractionTitle => 'Decanter';

  @override
  String get academyMapExtractionDescription =>
      'El decanter usa centrifugación horizontal para separar fases por densidad: aceite, agua de vegetación y orujo formado por hueso y pulpa. Es el corazón de la extracción mecánica.';

  @override
  String get academyMapCentrifugeTitle => 'Centrifugadora vertical';

  @override
  String get academyMapCentrifugeDescription =>
      'La centrifugadora vertical afina el aceite que sale del decanter, retirando agua y pequeñas partículas sólidas. Así se mejora su estabilidad antes de pasar a bodega.';

  @override
  String get academyMapCellarTitle => 'Bodega';

  @override
  String get academyMapCellarDescription =>
      'En bodega, el aceite se guarda en depósitos cerrados y protegidos de luz, oxígeno y cambios bruscos de temperatura. Una buena conservación ayuda a mantener aromas, color y vida útil.';

  @override
  String get academyMapLaboratoryTitle => 'Laboratorio';

  @override
  String get academyMapLaboratoryDescription =>
      'El laboratorio analiza muestras para comprobar parámetros básicos de calidad y detectar posibles desviaciones. Estos controles ayudan a decidir clasificación, conservación y destino del aceite.';

  @override
  String get academyMapBottlingTitle => 'Sala de envasado';

  @override
  String get academyMapBottlingDescription =>
      'En la sala de envasado, el aceite pasa a botellas, latas o estuches. El envase lo protege de luz y oxígeno, dos factores que aceleran la pérdida de calidad.';

  @override
  String get academyMapDispatchTitle => 'Almacén';

  @override
  String get academyMapDispatchDescription =>
      'El producto terminado se almacena ordenado por formato y lote hasta preparar pedidos. Esta fase mantiene la trazabilidad y facilita que el AOVE llegue al cliente en buen estado.';

  @override
  String get newAward => 'Nuevo premio';

  @override
  String get editAward => 'Editar premio';

  @override
  String get deleteAward => 'Eliminar premio';

  @override
  String get deleteAwardMessage =>
      'Esta acción eliminará el premio seleccionado.';

  @override
  String get emptyAwardsTitle => 'Sin premios publicados';

  @override
  String get emptyAwardsAdminMessage =>
      'Añade el primer reconocimiento para que aparezca en Home.';

  @override
  String get viewAwardImage => 'Ver imagen del premio';

  @override
  String get viewAwardProductImage => 'Ver imagen del producto premiado';

  @override
  String get newProduct => 'Nuevo producto';

  @override
  String get editProduct => 'Editar producto';

  @override
  String get deleteProduct => 'Eliminar producto';

  @override
  String get productCreated => 'Producto creado';

  @override
  String get productType => 'Tipo de producto';

  @override
  String get type => 'Tipo';

  @override
  String get productStatus => 'Estado del producto';

  @override
  String get status => 'Estado';

  @override
  String get customization => 'Personalización';

  @override
  String get unitsToChoose => 'Unidades a elegir';

  @override
  String unitsCount(int count) {
    return '$count unidades';
  }

  @override
  String get emptyCartTitle => 'Carrito vacío';

  @override
  String cartTitle(int count) {
    return 'Carrito ($count)';
  }

  @override
  String get emptyCartMessage => 'Añade productos para preparar el pedido.';

  @override
  String get openCart => 'Abrir carrito';

  @override
  String get finishOrder => 'Finalizar pedido';

  @override
  String get confirmOrder => 'Confirmar pedido';

  @override
  String get shippingData => 'Datos de envío';

  @override
  String get totalToPay => 'Total a pagar';

  @override
  String get paymentGatewayError => 'No se pudo abrir la pasarela de pago';

  @override
  String get unavailable => 'No disponible';

  @override
  String get newExperience => 'Nueva experiencia';

  @override
  String get editExperience => 'Editar experiencia';

  @override
  String get deleteExperience => 'Eliminar experiencia';

  @override
  String get experienceCreated => 'Experiencia creada';

  @override
  String get experienceUpdated => 'Experiencia actualizada';

  @override
  String get experienceDeleted => 'Experiencia eliminada';

  @override
  String get deleteExperienceMessage =>
      'Se eliminarán la experiencia, sus imágenes y sus fechas. Las reservas ya realizadas se conservarán en el historial.';

  @override
  String get book => 'Reservar';

  @override
  String get emptyExperiencesTitle => 'Sin experiencias';

  @override
  String get emptyExperiencesAdminMessage =>
      'Añade la primera visita guiada para mostrarla aquí.';

  @override
  String get experiencesComingSoonTitle => 'Experiencias próximamente';

  @override
  String get experiencesComingSoonMessage =>
      'Las reservas de catas y visitas aparecerán aquí.';

  @override
  String get addProduct => 'Añadir producto';

  @override
  String get productAdded => 'Producto añadido';

  @override
  String get productUpdated => 'Producto actualizado';

  @override
  String get productDeletedOrDisabled => 'Producto eliminado o desactivado';

  @override
  String get deleteProductMessage =>
      'Esta acción eliminará el producto seleccionado.';

  @override
  String get emptyProductsTitle => 'Sin productos';

  @override
  String get emptyProductsAdminMessage =>
      'Añade el primer producto para mostrarlo en tienda.';

  @override
  String get emptyProductsClientMessage =>
      'Los productos disponibles aparecerán aquí.';

  @override
  String get requiredName => 'Introduce el nombre';

  @override
  String get validPriceRequired => 'Introduce un precio válido';

  @override
  String get priceCannotBeNegative => 'El precio no puede ser negativo';

  @override
  String get selectAtLeastOneVariety => 'Selecciona al menos una variedad';

  @override
  String get selectAtLeastOneImage => 'Selecciona al menos una imagen';

  @override
  String get productImageRequired => 'Selecciona una imagen para el producto';

  @override
  String get varieties => 'Variedades';

  @override
  String get selectionComplete => 'Selección completa';

  @override
  String chooseRemainingUnits(int count) {
    return 'Elige $count';
  }

  @override
  String get couldNotAddProduct => 'No se pudo añadir el producto';

  @override
  String get allProducts => 'Todos';

  @override
  String get filterProducts => 'Filtrar productos';

  @override
  String get openExperienceCart => 'Abrir carrito de experiencias';

  @override
  String reservationsTitle(int count) {
    return 'Reservas ($count)';
  }

  @override
  String get emptyReservationsTitle => 'Sin reservas';

  @override
  String get emptyReservationsMessage =>
      'Añade una experiencia para preparar la reserva.';

  @override
  String get finishReservation => 'Finalizar reserva';

  @override
  String get addReservation => 'Añadir reserva';

  @override
  String get reservationAdded => 'Reserva añadida';

  @override
  String get noExperienceSlotsAvailable =>
      'No hay fechas con plazas suficientes';

  @override
  String get confirmReservation => 'Confirmar reserva';

  @override
  String get reservationData => 'Datos de reserva';

  @override
  String get contactData => 'Datos de contacto';

  @override
  String get selectSchedule => 'Seleccionar horario';

  @override
  String get selectPeople => 'Seleccionar personas';

  @override
  String get people => 'Personas';

  @override
  String peopleCount(int count) {
    return '$count personas';
  }

  @override
  String get date => 'Fecha';

  @override
  String get pricePerPerson => 'Precio por persona';

  @override
  String get googleMapsLink => 'Enlace de Google Maps';

  @override
  String get googleMapsLocation => 'Ubicación en Google Maps';

  @override
  String get openLocationError => 'No se pudo abrir la ubicación';

  @override
  String get scheduledDates => 'Fechas programadas';

  @override
  String get noDates => 'Sin fechas';

  @override
  String get durationMinutes => 'Duración en minutos';

  @override
  String get minPeople => 'Min. personas';

  @override
  String get maxPeople => 'Max. personas';

  @override
  String get addImages => 'Añadir imágenes';

  @override
  String get addDate => 'Añadir fecha';

  @override
  String get availableSlots => 'Disponibles';

  @override
  String get freeSlot => 'Libre';

  @override
  String get occupiedSlot => 'Ocupado';

  @override
  String get maxPeopleMustBeAtLeastMin =>
      'El máximo de personas debe ser igual o mayor que el mínimo';

  @override
  String get imageCarousel => 'Carrusel de imágenes';

  @override
  String get noImages => 'Sin imágenes';

  @override
  String get visitDates => 'Fechas de visita';

  @override
  String get selectShift => 'Selecciona un turno';

  @override
  String shiftCount(int count) {
    return '$count turnos';
  }

  @override
  String get invalidDurationRequired => 'Introduce una duración válida';

  @override
  String get durationMustBePositive => 'La duración debe ser mayor que 0';

  @override
  String get invalidValue => 'Valor no válido';

  @override
  String get valueMustBePositive => 'Debe ser mayor que 0';

  @override
  String get googleMapsLinkRequired => 'Introduce el enlace de Google Maps';

  @override
  String get validGoogleMapsLinkRequired =>
      'Introduce un enlace válido de Google Maps';

  @override
  String get readOneImageError => 'No se pudo leer una de las imágenes';

  @override
  String get selectImagesError => 'No se pudieron seleccionar las imágenes';

  @override
  String get validDurationBeforeDates =>
      'Indica una duración válida antes de añadir fechas';

  @override
  String get noAvailableDates => 'No hay fechas disponibles';

  @override
  String get noAvailableTimesForDay =>
      'No hay horarios disponibles para ese día';

  @override
  String get awardCreated => 'Premio creado';

  @override
  String get awardUpdated => 'Premio actualizado';

  @override
  String get awardDeleted => 'Premio eliminado';

  @override
  String get enterYear => 'Introduce el año';

  @override
  String get validYearRequired => 'Introduce un año válido';

  @override
  String get awardImagesRequired => 'Selecciona las dos imágenes del premio';

  @override
  String get emptyAwardsClientMessage => 'Los premios aparecerán aquí.';

  @override
  String get storyContent => 'Contenido';

  @override
  String get addContent => 'Añadir contenido';

  @override
  String get deleteContent => 'Eliminar contenido';

  @override
  String get deleteContentMessage =>
      'Esta acción eliminará este elemento de la galería.';

  @override
  String get contentUpdated => 'Contenido actualizado';

  @override
  String get contentAdded => 'Contenido añadido';

  @override
  String get contentDeleted => 'Contenido eliminado';

  @override
  String get noStoryConfigured => 'No hay historia configurada';

  @override
  String get gallerySorted => 'Galería ordenada';

  @override
  String get needTwoMediaToOrder =>
      'Necesitas al menos dos elementos para ordenar';

  @override
  String get corporateGallery => 'GALERÍA CORPORATIVA';

  @override
  String get orderGallery => 'Ordenar galería';

  @override
  String positionWithNumber(int position) {
    return 'Posición $position';
  }

  @override
  String get order => 'Ordenar';

  @override
  String get selectedFileReadError => 'No se pudo leer el archivo seleccionado';

  @override
  String get selectedFileError => 'No se pudo seleccionar el archivo';

  @override
  String get orderDetailOrderTitle => 'Pedido';

  @override
  String get orderDetailReservationTitle => 'Reserva';

  @override
  String get shippingDetails => 'Datos de envío';

  @override
  String get customers => 'Clientes';

  @override
  String get unnamedCustomer => 'Cliente sin nombre';

  @override
  String notesWithValue(String notes) {
    return 'Notas: $notes';
  }

  @override
  String get chatbotInputHint => '¿Qué te gustaría saber?';

  @override
  String get sendMessage => 'Enviar mensaje';

  @override
  String get clear => 'Limpiar';

  @override
  String get openDocumentError => 'No se pudo abrir el documento';

  @override
  String get chatbotWelcomeTitle => 'Bienvenido al asistente\nde AOVE360';

  @override
  String get chatbotWelcomeMessage =>
      'Puedes pedirme fichas de variedades,\ninformación de visitas y puntos,\no recomendaciones para elegir\nel AOVE adecuado.';

  @override
  String get tryThis => 'Prueba con esto';

  @override
  String get sheets => 'Fichas';

  @override
  String get recommendations => 'Recomendaciones';

  @override
  String get visits => 'Visitas';

  @override
  String orderShortId(String id) {
    return 'Pedido $id';
  }

  @override
  String get itemSingular => 'artículo';

  @override
  String get itemPlural => 'artículos';

  @override
  String get send => 'Enviar';

  @override
  String get shipped => 'Enviado';

  @override
  String get orderMarkedShipped => 'Pedido marcado como enviado';

  @override
  String get paymentCanceled => 'Pago cancelado';

  @override
  String get paymentConfirmedUpdatingOrder =>
      'Pago confirmado. Actualizando tu pedido...';

  @override
  String get orderCompletedSuccessfully => 'Pedido completado correctamente';

  @override
  String get ordersCompletedTitle => 'PEDIDOS REALIZADOS';

  @override
  String get reservedExperiencesTitle => 'EXPERIENCIAS RESERVADAS';

  @override
  String get emptyOrdersTitle => 'Sin pedidos';

  @override
  String get emptyCompletedOrdersText => 'Aún no hay pedidos completados.';

  @override
  String get emptyPurchasedProductsText => 'Aún no hay productos comprados';

  @override
  String get emptyReservedExperiencesText =>
      'Aún no hay experiencias reservadas';

  @override
  String get historyProductSingular => 'producto';

  @override
  String get historyProductPlural => 'productos';

  @override
  String get historyReservationSingular => 'reserva';

  @override
  String get historyReservationPlural => 'reservas';

  @override
  String historyOrderDate(String date) {
    return 'Pedido $date';
  }

  @override
  String historyReservationDate(String date) {
    return 'Reserva $date';
  }

  @override
  String get deletedProductFallback => 'Producto eliminado';

  @override
  String get deletedExperienceFallback => 'Experiencia eliminada';

  @override
  String get emptyDashboardExperiencesTitle => 'Sin experiencias';

  @override
  String get emptyCompletedExperiencesText =>
      'Aún no hay reservas de experiencias completadas.';

  @override
  String reservationShortId(String id) {
    return 'Reserva $id';
  }

  @override
  String shiftTime(String time) {
    return 'Turno $time';
  }

  @override
  String get personSingular => 'persona';

  @override
  String get personPlural => 'personas';

  @override
  String get clientSingular => 'cliente';

  @override
  String get clientPlural => 'clientes';

  @override
  String get operationNotAllowed => 'Acción no permitida';

  @override
  String get profileUnavailable => 'Perfil no disponible';

  @override
  String get loadingDataError => 'Error cargando datos';

  @override
  String get shopLoadingError => 'Error cargando tienda';

  @override
  String get appBootstrapError => 'No se pudo iniciar la aplicación';

  @override
  String get notAuthenticated => 'No hay usuario autenticado';

  @override
  String get noPendingVerificationEmail =>
      'No hay email pendiente de verificación';

  @override
  String get emailAlreadyRegistered => 'Este email ya está registrado';

  @override
  String get createUserError => 'No se pudo crear el usuario';

  @override
  String get registrationError => 'No se pudo completar el registro';

  @override
  String get invalidCredentials => 'Credenciales incorrectas';

  @override
  String get loginError => 'No se pudo iniciar sesión';

  @override
  String get googleLoginError => 'No se pudo iniciar sesión con Google';

  @override
  String get resendEmailError => 'No se pudo reenviar el correo';

  @override
  String get passwordResetEmailError =>
      'No se pudo enviar el correo de recuperación';

  @override
  String get passwordResetEmailRequired =>
      'Introduce tu email para enviarte el enlace de recuperación';

  @override
  String get passwordResetEmailSent =>
      'Te hemos enviado un correo para cambiar tu contraseña';

  @override
  String get updatePasswordError => 'No se pudo actualizar la contraseña';

  @override
  String get logoutError => 'No se pudo cerrar sesión';

  @override
  String get emailNotConfirmed =>
      'Debes confirmar tu email antes de iniciar sesión';

  @override
  String get verificationLinkExpired =>
      'El enlace de verificación ha caducado. Verifica tu cuenta desde el último email recibido.';

  @override
  String get recoveryLinkInvalid =>
      'El enlace de recuperación no es válido o ha caducado';

  @override
  String get passwordMustBeDifferent =>
      'La nueva contraseña debe ser diferente a la anterior';

  @override
  String get waitBeforeRequestingEmail =>
      'Espera un minuto antes de solicitar otro correo';

  @override
  String get validEmailRequired => 'Introduce un email válido';

  @override
  String get weakPasswordError =>
      'La contraseña no cumple los requisitos de seguridad';

  @override
  String get connectionError => 'No se pudo conectar. Revisa tu conexión';

  @override
  String get operationFailed => 'No se pudo completar la operación';

  @override
  String operationFailedWithStatus(String status) {
    return 'No se pudo completar la operación ($status)';
  }

  @override
  String get profileLoadError => 'No se pudo cargar el perfil';

  @override
  String get settingsLoadError => 'No se pudo cargar la configuración';

  @override
  String get settingsSaveError => 'No se pudo guardar la configuración';

  @override
  String get loadOrdersError => 'No se pudieron cargar los pedidos';

  @override
  String get markOrderShippedError =>
      'No se pudo marcar el pedido como enviado';

  @override
  String get loadOrderError => 'No se pudo cargar el pedido';

  @override
  String get loadRecipesError => 'No se pudieron cargar las recetas';

  @override
  String get createRecipeError => 'No se pudo crear la receta';

  @override
  String get updateRecipeError => 'No se pudo actualizar la receta';

  @override
  String get deleteRecipeError => 'No se pudo eliminar la receta';

  @override
  String get loadAwardsError => 'No se pudieron cargar los premios';

  @override
  String get createAwardError => 'No se pudo crear el premio';

  @override
  String get updateAwardError => 'No se pudo actualizar el premio';

  @override
  String get deleteAwardError => 'No se pudo eliminar el premio';

  @override
  String get loadStoryError => 'No se pudo cargar la historia';

  @override
  String get updateContentError => 'No se pudo actualizar el contenido';

  @override
  String get addContentError => 'No se pudo añadir el contenido';

  @override
  String get uploadFileError => 'No se pudo subir el archivo';

  @override
  String get deleteContentError => 'No se pudo eliminar el contenido';

  @override
  String get sortGalleryError => 'No se pudo ordenar la galería';

  @override
  String get loadProductsError => 'No se pudieron cargar los productos';

  @override
  String get loadExperiencesError => 'No se pudieron cargar las experiencias';

  @override
  String get loadCartError => 'No se pudo cargar el carrito';

  @override
  String get loadExperienceCartError =>
      'No se pudo cargar el carrito de experiencias';

  @override
  String get loadExperienceAvailabilityError =>
      'No se pudo cargar la disponibilidad de experiencias';

  @override
  String get loadBonusesError => 'No se pudieron cargar los bonos';

  @override
  String get addProductToCartError =>
      'No se pudo añadir el producto al carrito';

  @override
  String get addExperienceToCartError =>
      'No se pudo añadir la experiencia al carrito';

  @override
  String get invalidPeopleCount => 'El número de personas no es válido';

  @override
  String get invalidQuantity => 'La cantidad no es válida';

  @override
  String get updateCartError => 'No se pudo actualizar el carrito';

  @override
  String get updateExperienceCartError =>
      'No se pudo actualizar el carrito de experiencias';

  @override
  String get emptyCartError => 'El carrito está vacío';

  @override
  String get finishOrderError => 'No se pudo finalizar el pedido';

  @override
  String get emptyExperienceCartError =>
      'El carrito de experiencias está vacío';

  @override
  String get startPaymentError => 'No se pudo iniciar el pago';

  @override
  String get finishReservationError => 'No se pudo finalizar la reserva';

  @override
  String get noDiscountBonusesAvailable => 'No tienes bonos disponibles';

  @override
  String get createProductError => 'No se pudo crear el producto';

  @override
  String get updateProductError => 'No se pudo actualizar el producto';

  @override
  String get deleteProductError => 'No se pudo eliminar el producto';

  @override
  String get loadCreatedExperienceError =>
      'No se pudo cargar la experiencia creada';

  @override
  String get createExperienceError => 'No se pudo crear la experiencia';

  @override
  String get loadExperienceError => 'No se pudo cargar la experiencia';

  @override
  String get updateExperienceError => 'No se pudo actualizar la experiencia';

  @override
  String get deleteExperienceError => 'No se pudo eliminar la experiencia';

  @override
  String get productUnavailable => 'Producto no disponible';

  @override
  String get selectValidDate => 'Selecciona una fecha válida';

  @override
  String get slotNoLongerReservable => 'Ese turno ya no se puede reservar';

  @override
  String get notEnoughSeatsForDate =>
      'No quedan plazas suficientes para esa fecha';

  @override
  String get validateCartAvailabilityError =>
      'No se pudo validar la disponibilidad del carrito';

  @override
  String get selectImageRequired => 'Selecciona una imagen';

  @override
  String get emptyNameError => 'El nombre no puede estar vacío';

  @override
  String get emptyDescriptionError => 'La descripción no puede estar vacía';

  @override
  String get emptyTypeError => 'El tipo no puede estar vacío';

  @override
  String get validProductTypeRequired =>
      'Selecciona un tipo de producto válido';

  @override
  String get invalidPriceError => 'El precio no es válido';

  @override
  String get configurationSlotsRequired =>
      'Indica cuántas unidades se configuran';

  @override
  String get addAtLeastOneVariety => 'Añade al menos una variedad';

  @override
  String get availableVarietiesOnly => 'Selecciona solo variedades disponibles';

  @override
  String get emptyGoogleMapsLinkError =>
      'El enlace de Google Maps no puede estar vacío';

  @override
  String get invalidDurationError => 'La duración no es válida';

  @override
  String get invalidMinPeopleError => 'El mínimo de personas no es válido';

  @override
  String get duplicateDatesError => 'Hay fechas duplicadas';

  @override
  String get overlappingDatesError => 'Hay fechas que se solapan entre sí';

  @override
  String get misconfiguredProductError =>
      'El producto no está bien configurado';

  @override
  String selectExactUnits(int count) {
    return 'Selecciona exactamente $count unidades';
  }

  @override
  String minimumReservationPeople(int count) {
    return 'La reserva mínima es de $count personas';
  }

  @override
  String onlyRemainingSeats(int count) {
    return 'Solo quedan $count plazas para esa fecha';
  }

  @override
  String get emptyTitleError => 'El título no puede estar vacío';

  @override
  String get emptyOilRecommendationError =>
      'La recomendación de aceite no puede estar vacía';

  @override
  String get emptyIngredientsError => 'Los ingredientes no pueden estar vacíos';

  @override
  String get emptyPreparationError => 'La preparación no puede estar vacía';

  @override
  String get loadChatbotResponsesError =>
      'No se pudieron cargar las respuestas del asistente';

  @override
  String get chatbotResponseError =>
      'No se pudo obtener una respuesta del asistente';

  @override
  String get emptyContentError => 'El contenido no puede estar vacío';

  @override
  String get emptyUrlError => 'La URL no puede estar vacía';

  @override
  String get emptyFileError => 'El archivo está vacío';

  @override
  String get galleryChangedRetry =>
      'La galería ha cambiado. Vuelve a intentarlo';

  @override
  String paymentGatewayWithStatusError(String status) {
    return 'No se pudo iniciar la pasarela de pago ($status)';
  }

  @override
  String get oneVariety => 'Una variedad';

  @override
  String cartProductUnavailable(String productName) {
    return '\"$productName\" ya no está disponible. Quítalo del carrito para continuar.';
  }

  @override
  String cartVarietyUnavailable(String varietyName, String productName) {
    return '\"$varietyName\" ya no está disponible en \"$productName\". Quita ese producto del carrito para continuar.';
  }
}
