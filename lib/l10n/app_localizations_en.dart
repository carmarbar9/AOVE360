// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'AOVE360';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get newPassword => 'New password';

  @override
  String get forgotPasswordQuestion => 'Forgot your password? ';

  @override
  String get tapHere => 'Tap here';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get login => 'Log in';

  @override
  String get noAccountQuestion => 'Don\'t have an account? ';

  @override
  String get registerCta => 'Sign up!';

  @override
  String get register => 'Sign up';

  @override
  String get alreadyHaveAccountQuestion => 'Already have an account? ';

  @override
  String get loginCta => 'Log in!';

  @override
  String get changePassword => 'Change your password';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get update => 'Update';

  @override
  String get verificationEmailSent => 'We sent you a verification email.';

  @override
  String get verificationInstructions =>
      'Check your email and confirm your account before logging in.';

  @override
  String get verificationResendHelp =>
      'If you did not receive it, you can request a new email.';

  @override
  String resendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get resendEmail => 'Resend email';

  @override
  String get navHome => 'Home';

  @override
  String get navShop => 'Shop';

  @override
  String get navChatbot => 'Chatbot';

  @override
  String get navAcademy => 'Academy';

  @override
  String get navProfile => 'Profile';

  @override
  String get profileOf => 'Profile of';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get map => 'Map';

  @override
  String get recipes => 'Recipes';

  @override
  String get story => 'Story';

  @override
  String get awards => 'Awards';

  @override
  String get loading => 'Loading';

  @override
  String get image => 'Image';

  @override
  String get video => 'Video';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Retry';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get select => 'Select';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get logout => 'Log out';

  @override
  String get logoutSubtitle => 'Sign out of your account';

  @override
  String get changeLanguage => 'Change language';

  @override
  String get changeTheme => 'Change theme';

  @override
  String get openSettings => 'Open settings';

  @override
  String get currentPoints => 'Current points';

  @override
  String get discountBonuses => '10% bonuses';

  @override
  String availableBonusMessage(int count) {
    return 'You have $count 10% bonus(es) available for your next purchase.';
  }

  @override
  String missingPointsBonusMessage(int count) {
    return 'You need $count more points to get a 10% bonus.';
  }

  @override
  String get fullName => 'Full name';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get postalCodeShort => 'ZIP';

  @override
  String get province => 'Province';

  @override
  String get country => 'Country';

  @override
  String get phone => 'Phone';

  @override
  String get notes => 'Notes';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get shipping => 'Shipping';

  @override
  String get free => 'Free';

  @override
  String get points => 'Points';

  @override
  String pointsValue(int points) {
    return '$points pts';
  }

  @override
  String get total => 'Total';

  @override
  String bonusPercent(int percent) {
    return '$percent% bonus';
  }

  @override
  String useBonusPercent(int percent) {
    return 'Use $percent% bonus';
  }

  @override
  String get notApplicable => 'Not applicable';

  @override
  String get products => 'Products';

  @override
  String get experiences => 'Experiences';

  @override
  String get selectExperience => 'Select experience';

  @override
  String get available => 'Available';

  @override
  String get soldOut => 'Sold out';

  @override
  String get simple => 'Simple';

  @override
  String get configurable => 'Configurable';

  @override
  String get name => 'Name';

  @override
  String get description => 'Description';

  @override
  String get price => 'Price';

  @override
  String get title => 'Title';

  @override
  String get year => 'Year';

  @override
  String get selectProductImage => 'Select product image';

  @override
  String get selectRecipeImage => 'Select recipe image';

  @override
  String get recipeImage => 'Recipe image';

  @override
  String get currentImage => 'Current image';

  @override
  String get noImage => 'No image';

  @override
  String get readSelectedImageError => 'Could not read the selected image';

  @override
  String get selectImageError => 'Could not select the image';

  @override
  String get recipeImageRequired => 'Select an image for the recipe';

  @override
  String get requiredTitle => 'Enter the title';

  @override
  String get requiredDescription => 'Enter the description';

  @override
  String get requiredContent => 'Enter the content';

  @override
  String get requiredOilRecommendation => 'Enter the recommendation';

  @override
  String get requiredIngredients => 'Enter ingredients';

  @override
  String get requiredPreparation => 'Enter the preparation';

  @override
  String get awardImage => 'Award image';

  @override
  String get award => 'Award';

  @override
  String get awardedProduct => 'Product';

  @override
  String get productImage => 'Product image';

  @override
  String get galleryEmpty => 'Gallery has no content';

  @override
  String get galleryAdminMessage =>
      'Add images or videos to show the brand story.';

  @override
  String get galleryClientMessage =>
      'Brand images and videos will appear here.';

  @override
  String get emptyRecipesTitle => 'No recipes published';

  @override
  String get emptyRecipesAdminMessage =>
      'Add the first recipe to show it in the academy.';

  @override
  String get emptyRecipesClientMessage => 'Recipes with EVOO will appear here.';

  @override
  String get newRecipe => 'New recipe';

  @override
  String get editRecipe => 'Edit recipe';

  @override
  String get deleteRecipe => 'Delete recipe';

  @override
  String get deleteRecipeMessage =>
      'This action will delete the selected recipe.';

  @override
  String get recipeCreated => 'Recipe created';

  @override
  String get recipeUpdated => 'Recipe updated';

  @override
  String get recipeDeleted => 'Recipe deleted';

  @override
  String get oilRecommendation => 'Oil recommendation';

  @override
  String get ingredients => 'Ingredients';

  @override
  String get ingredientsHint =>
      'One ingredient per line or separated by commas';

  @override
  String get preparation => 'Preparation';

  @override
  String get preparationHint => 'One step per line';

  @override
  String get oilPairing => 'EVOO pairing';

  @override
  String ingredientStepCount(int ingredientCount, int stepCount) {
    return '$ingredientCount ingredients - $stepCount steps';
  }

  @override
  String get previous => 'Previous';

  @override
  String get next => 'Next';

  @override
  String academyMapStepCount(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get academyMapTruckTitle => 'Scale';

  @override
  String get academyMapTruckDescription =>
      'The truck is weighed on arrival to record the kilos of olives in each batch. This starts traceability and makes it possible to compare fruit received with oil obtained.';

  @override
  String get academyMapReceptionTitle => 'Reception intake';

  @override
  String get academyMapReceptionDescription =>
      'After weighing, the olives are unloaded at the reception intake. Processing them quickly helps prevent fermentation, heating, and sensory defects in the oil.';

  @override
  String get academyMapCleaningTitle => 'Washer';

  @override
  String get academyMapCleaningDescription =>
      'The washer and cleaning system remove leaves, branches, soil, stones, and other materials. This protects the equipment and prevents impurities from affecting EVOO flavor or cleanliness.';

  @override
  String get academyMapHopperTitle => 'Hoppers';

  @override
  String get academyMapHopperDescription =>
      'The conveyor carries clean olives to the hoppers, which regulate their entry into the mill. A continuous flow avoids stops, accumulation, and unnecessary waiting time.';

  @override
  String get academyMapMillingTitle => 'Mill';

  @override
  String get academyMapMillingDescription =>
      'The mill breaks pulp, skin, and pit to release oil held inside the olive cells. The goal is to obtain a uniform paste without overheating it.';

  @override
  String get academyMapBeatingTitle => 'Malaxers';

  @override
  String get academyMapBeatingDescription =>
      'In the malaxers, the paste is slowly mixed so tiny oil droplets join into larger ones. Time, temperature, and oxygen exposure strongly influence aroma, yield, and quality.';

  @override
  String get academyMapExtractionTitle => 'Decanter';

  @override
  String get academyMapExtractionDescription =>
      'The decanter uses horizontal centrifugation to separate phases by density: oil, vegetation water, and pomace made of pit and pulp. It is the core of mechanical extraction.';

  @override
  String get academyMapCentrifugeTitle => 'Vertical centrifuge';

  @override
  String get academyMapCentrifugeDescription =>
      'The vertical centrifuge polishes the oil coming from the decanter by removing water and fine solid particles. This improves stability before storage.';

  @override
  String get academyMapCellarTitle => 'Cellar';

  @override
  String get academyMapCellarDescription =>
      'In the cellar, the oil is kept in closed tanks protected from light, oxygen, and sudden temperature changes. Good storage helps preserve aroma, color, and shelf life.';

  @override
  String get academyMapLaboratoryTitle => 'Laboratory';

  @override
  String get academyMapLaboratoryDescription =>
      'The laboratory checks samples to monitor basic quality parameters and detect possible deviations. These controls help decide classification, storage, and destination.';

  @override
  String get academyMapBottlingTitle => 'Bottling room';

  @override
  String get academyMapBottlingDescription =>
      'In the bottling room, the oil is packed into bottles, tins, or cases. Packaging protects it from light and oxygen, two factors that accelerate quality loss.';

  @override
  String get academyMapDispatchTitle => 'Warehouse';

  @override
  String get academyMapDispatchDescription =>
      'The finished product is stored by format and batch until orders are prepared. This stage preserves traceability and helps EVOO reach customers in good condition.';

  @override
  String get newAward => 'New award';

  @override
  String get editAward => 'Edit award';

  @override
  String get deleteAward => 'Delete award';

  @override
  String get deleteAwardMessage =>
      'This action will delete the selected award.';

  @override
  String get emptyAwardsTitle => 'No awards published';

  @override
  String get emptyAwardsAdminMessage =>
      'Add the first recognition to show it on Home.';

  @override
  String get viewAwardImage => 'View award image';

  @override
  String get viewAwardProductImage => 'View awarded product image';

  @override
  String get newProduct => 'New product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String get productCreated => 'Product created';

  @override
  String get productType => 'Product type';

  @override
  String get type => 'Type';

  @override
  String get productStatus => 'Product status';

  @override
  String get status => 'Status';

  @override
  String get customization => 'Customization';

  @override
  String get unitsToChoose => 'Units to choose';

  @override
  String unitsCount(int count) {
    return '$count units';
  }

  @override
  String get emptyCartTitle => 'Empty cart';

  @override
  String cartTitle(int count) {
    return 'Cart ($count)';
  }

  @override
  String get emptyCartMessage => 'Add products to prepare the order.';

  @override
  String get openCart => 'Open cart';

  @override
  String get finishOrder => 'Finish order';

  @override
  String get confirmOrder => 'Confirm order';

  @override
  String get shippingData => 'Shipping details';

  @override
  String get totalToPay => 'Total to pay';

  @override
  String get paymentGatewayError => 'Could not open the payment gateway';

  @override
  String get unavailable => 'Unavailable';

  @override
  String get newExperience => 'New experience';

  @override
  String get editExperience => 'Edit experience';

  @override
  String get deleteExperience => 'Delete experience';

  @override
  String get experienceCreated => 'Experience created';

  @override
  String get experienceUpdated => 'Experience updated';

  @override
  String get experienceDeleted => 'Experience deleted';

  @override
  String get deleteExperienceMessage =>
      'This will delete the experience, its images, and its dates. Existing reservations will remain in the history.';

  @override
  String get book => 'Book';

  @override
  String get emptyExperiencesTitle => 'No experiences';

  @override
  String get emptyExperiencesAdminMessage =>
      'Add the first guided tour to show it here.';

  @override
  String get experiencesComingSoonTitle => 'Experiences coming soon';

  @override
  String get experiencesComingSoonMessage =>
      'Tasting and tour reservations will appear here.';

  @override
  String get addProduct => 'Add product';

  @override
  String get productAdded => 'Product added';

  @override
  String get productUpdated => 'Product updated';

  @override
  String get productDeletedOrDisabled => 'Product deleted or disabled';

  @override
  String get deleteProductMessage =>
      'This action will delete the selected product.';

  @override
  String get emptyProductsTitle => 'No products';

  @override
  String get emptyProductsAdminMessage =>
      'Add the first product to show it in the shop.';

  @override
  String get emptyProductsClientMessage =>
      'Available products will appear here.';

  @override
  String get requiredName => 'Enter the name';

  @override
  String get validPriceRequired => 'Enter a valid price';

  @override
  String get priceCannotBeNegative => 'The price cannot be negative';

  @override
  String get selectAtLeastOneVariety => 'Select at least one variety';

  @override
  String get selectAtLeastOneImage => 'Select at least one image';

  @override
  String get productImageRequired => 'Select an image for the product';

  @override
  String get varieties => 'Varieties';

  @override
  String get selectionComplete => 'Selection complete';

  @override
  String chooseRemainingUnits(int count) {
    return 'Choose $count';
  }

  @override
  String get couldNotAddProduct => 'Could not add the product';

  @override
  String get allProducts => 'All';

  @override
  String get filterProducts => 'Filter products';

  @override
  String get openExperienceCart => 'Open experience cart';

  @override
  String reservationsTitle(int count) {
    return 'Reservations ($count)';
  }

  @override
  String get emptyReservationsTitle => 'No reservations';

  @override
  String get emptyReservationsMessage =>
      'Add an experience to prepare the reservation.';

  @override
  String get finishReservation => 'Finish reservation';

  @override
  String get addReservation => 'Add reservation';

  @override
  String get reservationAdded => 'Reservation added';

  @override
  String get noExperienceSlotsAvailable =>
      'There are no dates with enough seats';

  @override
  String get confirmReservation => 'Confirm reservation';

  @override
  String get reservationData => 'Reservation details';

  @override
  String get contactData => 'Contact details';

  @override
  String get selectSchedule => 'Select schedule';

  @override
  String get selectPeople => 'Select people';

  @override
  String get people => 'People';

  @override
  String peopleCount(int count) {
    return '$count people';
  }

  @override
  String get date => 'Date';

  @override
  String get pricePerPerson => 'Price per person';

  @override
  String get googleMapsLink => 'Google Maps link';

  @override
  String get googleMapsLocation => 'Google Maps location';

  @override
  String get openLocationError => 'Could not open the location';

  @override
  String get scheduledDates => 'Scheduled dates';

  @override
  String get noDates => 'No dates';

  @override
  String get durationMinutes => 'Duration in minutes';

  @override
  String get minPeople => 'Min. people';

  @override
  String get maxPeople => 'Max. people';

  @override
  String get addImages => 'Add images';

  @override
  String get addDate => 'Add date';

  @override
  String get availableSlots => 'Available';

  @override
  String get freeSlot => 'Free';

  @override
  String get occupiedSlot => 'Occupied';

  @override
  String get maxPeopleMustBeAtLeastMin =>
      'Maximum people must be equal to or greater than the minimum';

  @override
  String get imageCarousel => 'Image carousel';

  @override
  String get noImages => 'No images';

  @override
  String get visitDates => 'Visit dates';

  @override
  String get selectShift => 'Select a slot';

  @override
  String shiftCount(int count) {
    return '$count slots';
  }

  @override
  String get invalidDurationRequired => 'Enter a valid duration';

  @override
  String get durationMustBePositive => 'The duration must be greater than 0';

  @override
  String get invalidValue => 'Invalid value';

  @override
  String get valueMustBePositive => 'Must be greater than 0';

  @override
  String get googleMapsLinkRequired => 'Enter the Google Maps link';

  @override
  String get validGoogleMapsLinkRequired => 'Enter a valid Google Maps link';

  @override
  String get readOneImageError => 'Could not read one of the images';

  @override
  String get selectImagesError => 'Could not select the images';

  @override
  String get validDurationBeforeDates =>
      'Enter a valid duration before adding dates';

  @override
  String get noAvailableDates => 'There are no available dates';

  @override
  String get noAvailableTimesForDay =>
      'There are no available times for that day';

  @override
  String get awardCreated => 'Award created';

  @override
  String get awardUpdated => 'Award updated';

  @override
  String get awardDeleted => 'Award deleted';

  @override
  String get enterYear => 'Enter the year';

  @override
  String get validYearRequired => 'Enter a valid year';

  @override
  String get awardImagesRequired => 'Select both award images';

  @override
  String get emptyAwardsClientMessage => 'Awards will appear here.';

  @override
  String get storyContent => 'Content';

  @override
  String get addContent => 'Add content';

  @override
  String get deleteContent => 'Delete content';

  @override
  String get deleteContentMessage =>
      'This action will delete this gallery item.';

  @override
  String get contentUpdated => 'Content updated';

  @override
  String get contentAdded => 'Content added';

  @override
  String get contentDeleted => 'Content deleted';

  @override
  String get noStoryConfigured => 'No story configured';

  @override
  String get gallerySorted => 'Gallery sorted';

  @override
  String get needTwoMediaToOrder => 'You need at least two items to sort';

  @override
  String get corporateGallery => 'CORPORATE GALLERY';

  @override
  String get orderGallery => 'Sort gallery';

  @override
  String positionWithNumber(int position) {
    return 'Position $position';
  }

  @override
  String get order => 'Sort';

  @override
  String get selectedFileReadError => 'Could not read the selected file';

  @override
  String get selectedFileError => 'Could not select the file';

  @override
  String get orderDetailOrderTitle => 'Order';

  @override
  String get orderDetailReservationTitle => 'Reservation';

  @override
  String get shippingDetails => 'Shipping details';

  @override
  String get customers => 'Customers';

  @override
  String get unnamedCustomer => 'Unnamed customer';

  @override
  String notesWithValue(String notes) {
    return 'Notes: $notes';
  }

  @override
  String get chatbotInputHint => 'What would you like to know?';

  @override
  String get sendMessage => 'Send message';

  @override
  String get clear => 'Clear';

  @override
  String get openDocumentError => 'Could not open the document';

  @override
  String get chatbotWelcomeTitle => 'Welcome to the\nAOVE360 assistant';

  @override
  String get chatbotWelcomeMessage =>
      'Ask me for variety sheets,\nvisit and points information,\nor recommendations to choose\nthe right EVOO.';

  @override
  String get tryThis => 'Try this';

  @override
  String get sheets => 'Sheets';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get visits => 'Visits';

  @override
  String orderShortId(String id) {
    return 'Order $id';
  }

  @override
  String get itemSingular => 'item';

  @override
  String get itemPlural => 'items';

  @override
  String get send => 'Send';

  @override
  String get shipped => 'Shipped';

  @override
  String get orderMarkedShipped => 'Order marked as shipped';

  @override
  String get paymentCanceled => 'Payment canceled';

  @override
  String get paymentConfirmedUpdatingOrder =>
      'Payment confirmed. Updating your order...';

  @override
  String get orderCompletedSuccessfully => 'Order completed successfully';

  @override
  String get ordersCompletedTitle => 'COMPLETED ORDERS';

  @override
  String get reservedExperiencesTitle => 'RESERVED EXPERIENCES';

  @override
  String get emptyOrdersTitle => 'No orders';

  @override
  String get emptyCompletedOrdersText => 'There are no completed orders yet.';

  @override
  String get emptyPurchasedProductsText => 'No purchased products yet';

  @override
  String get emptyReservedExperiencesText => 'No reserved experiences yet';

  @override
  String get historyProductSingular => 'product';

  @override
  String get historyProductPlural => 'products';

  @override
  String get historyReservationSingular => 'reservation';

  @override
  String get historyReservationPlural => 'reservations';

  @override
  String historyOrderDate(String date) {
    return 'Order $date';
  }

  @override
  String historyReservationDate(String date) {
    return 'Reservation $date';
  }

  @override
  String get deletedProductFallback => 'Deleted product';

  @override
  String get deletedExperienceFallback => 'Deleted experience';

  @override
  String get emptyDashboardExperiencesTitle => 'No experiences';

  @override
  String get emptyCompletedExperiencesText =>
      'There are no completed experience reservations yet.';

  @override
  String reservationShortId(String id) {
    return 'Reservation $id';
  }

  @override
  String shiftTime(String time) {
    return 'Slot $time';
  }

  @override
  String get personSingular => 'person';

  @override
  String get personPlural => 'people';

  @override
  String get clientSingular => 'client';

  @override
  String get clientPlural => 'clients';

  @override
  String get operationNotAllowed => 'Action not allowed';

  @override
  String get profileUnavailable => 'Profile unavailable';

  @override
  String get loadingDataError => 'Error loading data';

  @override
  String get shopLoadingError => 'Error loading shop';

  @override
  String get appBootstrapError => 'Could not start the app';

  @override
  String get notAuthenticated => 'No authenticated user';

  @override
  String get noPendingVerificationEmail => 'No pending verification email';

  @override
  String get emailAlreadyRegistered => 'This email is already registered';

  @override
  String get createUserError => 'Could not create the user';

  @override
  String get registrationError => 'Could not complete registration';

  @override
  String get invalidCredentials => 'Incorrect credentials';

  @override
  String get loginError => 'Could not log in';

  @override
  String get googleLoginError => 'Could not log in with Google';

  @override
  String get resendEmailError => 'Could not resend the email';

  @override
  String get passwordResetEmailError => 'Could not send the recovery email';

  @override
  String get passwordResetEmailRequired =>
      'Enter your email to send the recovery link';

  @override
  String get passwordResetEmailSent =>
      'We sent you an email to change your password';

  @override
  String get updatePasswordError => 'Could not update the password';

  @override
  String get logoutError => 'Could not log out';

  @override
  String get emailNotConfirmed =>
      'You must confirm your email before logging in';

  @override
  String get verificationLinkExpired =>
      'The verification link has expired. Verify your account from the latest email received.';

  @override
  String get recoveryLinkInvalid =>
      'The recovery link is invalid or has expired';

  @override
  String get passwordMustBeDifferent =>
      'The new password must be different from the previous one';

  @override
  String get waitBeforeRequestingEmail =>
      'Wait one minute before requesting another email';

  @override
  String get validEmailRequired => 'Enter a valid email';

  @override
  String get weakPasswordError =>
      'The password does not meet the security requirements';

  @override
  String get connectionError => 'Could not connect. Check your connection';

  @override
  String get operationFailed => 'Could not complete the operation';

  @override
  String operationFailedWithStatus(String status) {
    return 'Could not complete the operation ($status)';
  }

  @override
  String get profileLoadError => 'Could not load the profile';

  @override
  String get settingsLoadError => 'Could not load the settings';

  @override
  String get settingsSaveError => 'Could not save the settings';

  @override
  String get loadOrdersError => 'Could not load the orders';

  @override
  String get markOrderShippedError => 'Could not mark the order as shipped';

  @override
  String get loadOrderError => 'Could not load the order';

  @override
  String get loadRecipesError => 'Could not load the recipes';

  @override
  String get createRecipeError => 'Could not create the recipe';

  @override
  String get updateRecipeError => 'Could not update the recipe';

  @override
  String get deleteRecipeError => 'Could not delete the recipe';

  @override
  String get loadAwardsError => 'Could not load the awards';

  @override
  String get createAwardError => 'Could not create the award';

  @override
  String get updateAwardError => 'Could not update the award';

  @override
  String get deleteAwardError => 'Could not delete the award';

  @override
  String get loadStoryError => 'Could not load the story';

  @override
  String get updateContentError => 'Could not update the content';

  @override
  String get addContentError => 'Could not add the content';

  @override
  String get uploadFileError => 'Could not upload the file';

  @override
  String get deleteContentError => 'Could not delete the content';

  @override
  String get sortGalleryError => 'Could not sort the gallery';

  @override
  String get loadProductsError => 'Could not load the products';

  @override
  String get loadExperiencesError => 'Could not load the experiences';

  @override
  String get loadCartError => 'Could not load the cart';

  @override
  String get loadExperienceCartError => 'Could not load the experience cart';

  @override
  String get loadExperienceAvailabilityError =>
      'Could not load experience availability';

  @override
  String get loadBonusesError => 'Could not load the bonuses';

  @override
  String get addProductToCartError => 'Could not add the product to the cart';

  @override
  String get addExperienceToCartError =>
      'Could not add the experience to the cart';

  @override
  String get invalidPeopleCount => 'The number of people is not valid';

  @override
  String get invalidQuantity => 'The quantity is not valid';

  @override
  String get updateCartError => 'Could not update the cart';

  @override
  String get updateExperienceCartError =>
      'Could not update the experience cart';

  @override
  String get emptyCartError => 'The cart is empty';

  @override
  String get finishOrderError => 'Could not finish the order';

  @override
  String get emptyExperienceCartError => 'The experience cart is empty';

  @override
  String get startPaymentError => 'Could not start the payment';

  @override
  String get finishReservationError => 'Could not finish the reservation';

  @override
  String get noDiscountBonusesAvailable =>
      'You do not have any bonuses available';

  @override
  String get createProductError => 'Could not create the product';

  @override
  String get updateProductError => 'Could not update the product';

  @override
  String get deleteProductError => 'Could not delete the product';

  @override
  String get loadCreatedExperienceError =>
      'Could not load the created experience';

  @override
  String get createExperienceError => 'Could not create the experience';

  @override
  String get loadExperienceError => 'Could not load the experience';

  @override
  String get updateExperienceError => 'Could not update the experience';

  @override
  String get deleteExperienceError => 'Could not delete the experience';

  @override
  String get productUnavailable => 'Product unavailable';

  @override
  String get selectValidDate => 'Select a valid date';

  @override
  String get slotNoLongerReservable => 'That slot can no longer be booked';

  @override
  String get notEnoughSeatsForDate =>
      'There are not enough seats left for that date';

  @override
  String get validateCartAvailabilityError =>
      'Could not validate cart availability';

  @override
  String get selectImageRequired => 'Select an image';

  @override
  String get emptyNameError => 'The name cannot be empty';

  @override
  String get emptyDescriptionError => 'The description cannot be empty';

  @override
  String get emptyTypeError => 'The type cannot be empty';

  @override
  String get validProductTypeRequired => 'Select a valid product type';

  @override
  String get invalidPriceError => 'The price is not valid';

  @override
  String get configurationSlotsRequired =>
      'Enter how many units are configured';

  @override
  String get addAtLeastOneVariety => 'Add at least one variety';

  @override
  String get availableVarietiesOnly => 'Select only available varieties';

  @override
  String get emptyGoogleMapsLinkError => 'The Google Maps link cannot be empty';

  @override
  String get invalidDurationError => 'The duration is not valid';

  @override
  String get invalidMinPeopleError =>
      'The minimum number of people is not valid';

  @override
  String get duplicateDatesError => 'There are duplicate dates';

  @override
  String get overlappingDatesError => 'There are overlapping dates';

  @override
  String get misconfiguredProductError =>
      'The product is not configured correctly';

  @override
  String selectExactUnits(int count) {
    return 'Select exactly $count units';
  }

  @override
  String minimumReservationPeople(int count) {
    return 'The minimum reservation is $count people';
  }

  @override
  String onlyRemainingSeats(int count) {
    return 'Only $count seats are left for that date';
  }

  @override
  String get emptyTitleError => 'The title cannot be empty';

  @override
  String get emptyOilRecommendationError =>
      'The oil recommendation cannot be empty';

  @override
  String get emptyIngredientsError => 'Ingredients cannot be empty';

  @override
  String get emptyPreparationError => 'Preparation cannot be empty';

  @override
  String get loadChatbotResponsesError => 'Could not load assistant responses';

  @override
  String get chatbotResponseError => 'Could not get an assistant response';

  @override
  String get emptyContentError => 'The content cannot be empty';

  @override
  String get emptyUrlError => 'The URL cannot be empty';

  @override
  String get emptyFileError => 'The file is empty';

  @override
  String get galleryChangedRetry => 'The gallery has changed. Try again';

  @override
  String paymentGatewayWithStatusError(String status) {
    return 'Could not start the payment gateway ($status)';
  }

  @override
  String get oneVariety => 'One variety';

  @override
  String cartProductUnavailable(String productName) {
    return '\"$productName\" is no longer available. Remove it from the cart to continue.';
  }

  @override
  String cartVarietyUnavailable(String varietyName, String productName) {
    return '\"$varietyName\" is no longer available in \"$productName\". Remove that product from the cart to continue.';
  }
}
