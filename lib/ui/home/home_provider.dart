import 'dart:async';
import 'dart:typed_data';

import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/data/models/entities/story_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/award_repository.dart';
import 'package:aove360/data/repositories/story_repository.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum HomeTab { story, awards }

class HomeProvider extends ChangeNotifier {
  HomeProvider({
    StoryRepository? storyRepository,
    AwardRepository? awardRepository,
  }) : _storyRepository = storyRepository,
       _awardRepository = awardRepository;

  StoryRepository? _storyRepository;
  AwardRepository? _awardRepository;

  StoryRepository get _stories => _storyRepository ??= StoryRepository();
  AwardRepository get _awards => _awardRepository ??= AwardRepository();

  bool isLoading = false;
  bool isLoadingStory = false;
  bool isLoadingAwards = false;
  bool isSavingStoryContent = false;
  bool isAddingStoryMedia = false;
  bool isDeletingStoryMedia = false;
  bool isReorderingStoryMedia = false;
  bool isSavingAward = false;
  bool isDeletingAward = false;
  String? error;
  String? storyError;
  String? awardsError;

  String? email;
  String? role;
  StoryModel? story;
  List<AwardModel> awards = const [];
  HomeTab selectedHomeTab = HomeTab.story;

  bool _isInitialized = false;
  bool _hasLoadedStory = false;
  bool _hasLoadedAwards = false;
  bool _isDisposed = false;
  RealtimeChannel? _homeRealtimeChannel;
  Timer? _storyRealtimeDebounce;
  Timer? _awardsRealtimeDebounce;

  static const Duration _realtimeRefreshDebounce = Duration(milliseconds: 350);

  bool get isInitialized => _isInitialized;

  bool get isAdmin => role?.toLowerCase() == 'admin';

  void initialize(SessionProvider session) {
    if (_isInitialized) return;

    _isInitialized = true;
    _loadFromSession(session);
    if (error != null) return;

    _startRealtimeSubscriptions();
    unawaited(loadStory());
  }

  void setHomeTab(HomeTab tab) {
    if (selectedHomeTab == tab) return;

    selectedHomeTab = tab;
    notifyListeners();

    if (tab == HomeTab.awards) {
      unawaited(loadAwards());
    }
  }

  Future<void> refreshSelectedTab() {
    return switch (selectedHomeTab) {
      HomeTab.story => loadStory(forceRefresh: true),
      HomeTab.awards => loadAwards(forceRefresh: true),
    };
  }

  void _loadFromSession(SessionProvider session) {
    try {
      isLoading = true;
      error = null;

      if (session.profile == null) {
        error = "Perfil no disponible";
        return;
      }

      email = session.profile!.email;
      role = session.profile!.role;
    } catch (_) {
      error = "Error cargando datos";
    } finally {
      isLoading = false;
      _notifyIfAlive();
    }
  }

  Future<void> loadStory({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (!forceRefresh && _hasLoadedStory) return;

    _hasLoadedStory = true;
    storyError = null;
    if (showLoading) {
      isLoadingStory = true;
      _notifyIfAlive();
    }

    try {
      final result = await _stories.getCurrentStory();

      switch (result) {
        case BaseResultSuccess(data: final storyData):
          story = storyData;
          storyError = null;
        case BaseResultError(:final message):
          storyError = message;
      }
    } catch (_) {
      storyError = 'No se pudo cargar la historia';
    } finally {
      if (showLoading) {
        isLoadingStory = false;
      }
      _notifyIfAlive();
    }
  }

  Future<void> loadAwards({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (!forceRefresh && _hasLoadedAwards) return;

    _hasLoadedAwards = true;
    awardsError = null;
    if (showLoading) {
      isLoadingAwards = true;
      _notifyIfAlive();
    }

    try {
      final result = await _awards.getAwards();

      switch (result) {
        case BaseResultSuccess(data: final awardsData):
          awards = awardsData;
          awardsError = null;
        case BaseResultError(:final message):
          awardsError = message;
      }
    } catch (_) {
      awardsError = 'No se pudieron cargar los premios';
    } finally {
      if (showLoading) {
        isLoadingAwards = false;
      }
      _notifyIfAlive();
    }
  }

  Future<BaseResult<void>> updateStoryContent(String content) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final currentStory = story;
    final normalizedContent = content.trim();

    if (currentStory == null) {
      return const BaseResultError("No hay historia configurada");
    }

    if (normalizedContent.isEmpty) {
      return const BaseResultError("El contenido no puede estar vacío");
    }

    isSavingStoryContent = true;
    storyError = null;
    _notifyIfAlive();

    final result = await _stories.updateStoryContent(
      story: currentStory,
      content: normalizedContent,
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedStory):
        story = updatedStory;
        isSavingStoryContent = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        storyError = message;
        isSavingStoryContent = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> addStoryMedia({
    required String url,
    required StoryMediaType type,
  }) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final currentStory = story;
    final normalizedUrl = url.trim();

    if (currentStory == null) {
      return const BaseResultError("No hay historia configurada");
    }

    if (normalizedUrl.isEmpty) {
      return const BaseResultError("La URL no puede estar vacía");
    }

    isAddingStoryMedia = true;
    storyError = null;
    _notifyIfAlive();

    final result = await _stories.addStoryMedia(
      story: currentStory,
      url: normalizedUrl,
      type: type,
    );

    switch (result) {
      case BaseResultSuccess(data: final media):
        final updatedMedia = [...currentStory.media, media]
          ..sort((a, b) => a.order.compareTo(b.order));
        story = currentStory.copyWith(media: updatedMedia);
        isAddingStoryMedia = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        storyError = message;
        isAddingStoryMedia = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> uploadStoryMedia({
    required Uint8List bytes,
    required String fileName,
    required StoryMediaType type,
  }) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final currentStory = story;

    if (currentStory == null) {
      return const BaseResultError("No hay historia configurada");
    }

    if (bytes.isEmpty) {
      return const BaseResultError("El archivo está vacío");
    }

    isAddingStoryMedia = true;
    storyError = null;
    _notifyIfAlive();

    final result = await _stories.uploadStoryMedia(
      story: currentStory,
      bytes: bytes,
      fileName: fileName,
      type: type,
    );

    switch (result) {
      case BaseResultSuccess(data: final media):
        final updatedMedia = [...currentStory.media, media]
          ..sort((a, b) => a.order.compareTo(b.order));
        story = currentStory.copyWith(media: updatedMedia);
        isAddingStoryMedia = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        storyError = message;
        isAddingStoryMedia = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> deleteStoryMedia(StoryMediaModel media) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final currentStory = story;
    if (currentStory == null) {
      return const BaseResultError("No hay historia configurada");
    }

    isDeletingStoryMedia = true;
    storyError = null;
    _notifyIfAlive();

    final result = await _stories.deleteStoryMedia(media);

    switch (result) {
      case BaseResultSuccess():
        final updatedMedia = currentStory.media
            .where((item) => item.id != media.id)
            .toList(growable: false);
        story = currentStory.copyWith(media: updatedMedia);
        isDeletingStoryMedia = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        storyError = message;
        isDeletingStoryMedia = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> reorderStoryMedia(
    List<StoryMediaModel> reorderedMedia,
  ) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final currentStory = story;
    if (currentStory == null) {
      return const BaseResultError("No hay historia configurada");
    }

    final currentIds = currentStory.media.map((media) => media.id).toSet();
    final reorderedIds = reorderedMedia.map((media) => media.id).toSet();
    if (currentIds.length != reorderedIds.length ||
        !currentIds.containsAll(reorderedIds)) {
      return const BaseResultError(
        "La galería ha cambiado. Vuelve a intentarlo",
      );
    }

    final orderedMedia = [
      for (var index = 0; index < reorderedMedia.length; index++)
        reorderedMedia[index].copyWith(order: index),
    ];

    isReorderingStoryMedia = true;
    storyError = null;
    _notifyIfAlive();

    final result = await _stories.reorderStoryMedia(orderedMedia);

    switch (result) {
      case BaseResultSuccess():
        story = currentStory.copyWith(media: orderedMedia);
        isReorderingStoryMedia = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        storyError = message;
        isReorderingStoryMedia = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> createAward({
    required String title,
    required String description,
    required int year,
    required Uint8List awardImageBytes,
    required String awardImageFileName,
    required Uint8List productImageBytes,
    required String productImageFileName,
  }) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final validationError = _validateAwardData(
      title: title,
      description: description,
      year: year,
    );
    if (validationError != null) return BaseResultError(validationError);

    if (awardImageBytes.isEmpty || productImageBytes.isEmpty) {
      return const BaseResultError("Selecciona las imágenes del premio");
    }

    isSavingAward = true;
    awardsError = null;
    _notifyIfAlive();

    final result = await _awards.createAward(
      title: title.trim(),
      description: description.trim(),
      year: year,
      awardImageBytes: awardImageBytes,
      awardImageFileName: awardImageFileName,
      productImageBytes: productImageBytes,
      productImageFileName: productImageFileName,
    );

    switch (result) {
      case BaseResultSuccess(data: final award):
        awards = [award, ...awards]..sort(_compareAwards);
        isSavingAward = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        awardsError = message;
        isSavingAward = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> updateAward({
    required AwardModel award,
    required String title,
    required String description,
    required int year,
    Uint8List? awardImageBytes,
    String? awardImageFileName,
    Uint8List? productImageBytes,
    String? productImageFileName,
  }) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    final validationError = _validateAwardData(
      title: title,
      description: description,
      year: year,
    );
    if (validationError != null) return BaseResultError(validationError);

    if ((awardImageBytes == null) != (awardImageFileName == null) ||
        (productImageBytes == null) != (productImageFileName == null)) {
      return const BaseResultError("No se pudo leer la imagen seleccionada");
    }

    isSavingAward = true;
    awardsError = null;
    _notifyIfAlive();

    final result = await _awards.updateAward(
      award: award,
      title: title.trim(),
      description: description.trim(),
      year: year,
      awardImageBytes: awardImageBytes,
      awardImageFileName: awardImageFileName,
      productImageBytes: productImageBytes,
      productImageFileName: productImageFileName,
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedAward):
        awards =
            awards
                .map((item) => item.id == updatedAward.id ? updatedAward : item)
                .toList(growable: false)
              ..sort(_compareAwards);
        isSavingAward = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        awardsError = message;
        isSavingAward = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> deleteAward(AwardModel award) async {
    if (!isAdmin) return const BaseResultError("Acción no permitida");

    isDeletingAward = true;
    awardsError = null;
    _notifyIfAlive();

    final result = await _awards.deleteAward(award);

    switch (result) {
      case BaseResultSuccess():
        awards = awards
            .where((item) => item.id != award.id)
            .toList(growable: false);
        isDeletingAward = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        awardsError = message;
        isDeletingAward = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _storyRealtimeDebounce?.cancel();
    _awardsRealtimeDebounce?.cancel();
    _removeRealtimeSubscriptions();
    super.dispose();
  }

  void _startRealtimeSubscriptions() {
    if (_homeRealtimeChannel != null) return;

    _homeRealtimeChannel = Supabase.instance.client
        .channel('home-content-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'story',
          callback: (_) => _scheduleStoryRealtimeRefresh(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'story_media',
          callback: (_) => _scheduleStoryRealtimeRefresh(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'awards',
          callback: (_) => _scheduleAwardsRealtimeRefresh(),
        )
        .subscribe();
  }

  void _removeRealtimeSubscriptions() {
    final channel = _homeRealtimeChannel;
    if (channel == null) return;

    _homeRealtimeChannel = null;
    unawaited(Supabase.instance.client.removeChannel(channel));
  }

  void _scheduleStoryRealtimeRefresh() {
    if (_isDisposed) return;

    _storyRealtimeDebounce?.cancel();
    _storyRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      unawaited(loadStory(forceRefresh: true, showLoading: false));
    });
  }

  void _scheduleAwardsRealtimeRefresh() {
    if (_isDisposed || !_hasLoadedAwards) return;

    _awardsRealtimeDebounce?.cancel();
    _awardsRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      unawaited(loadAwards(forceRefresh: true, showLoading: false));
    });
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String? _validateAwardData({
    required String title,
    required String description,
    required int year,
  }) {
    if (title.trim().isEmpty) return "El título no puede estar vacío";
    if (description.trim().isEmpty) {
      return "La descripción no puede estar vacía";
    }

    if (year < 1900 || year > 2100) return "Introduce un año válido";

    return null;
  }

  int _compareAwards(AwardModel a, AwardModel b) {
    final yearComparison = (b.year ?? 0).compareTo(a.year ?? 0);
    if (yearComparison != 0) return yearComparison;

    return b.createdAt.compareTo(a.createdAt);
  }
}
