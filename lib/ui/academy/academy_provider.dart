import 'dart:async';
import 'dart:typed_data';

import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/recipe_repository.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum AcademyTab { map, recipes }

class AcademyProvider extends ChangeNotifier {
  AcademyProvider({RecipeRepository? recipeRepository})
    : _recipeRepository = recipeRepository;

  RecipeRepository? _recipeRepository;

  RecipeRepository get _recipes => _recipeRepository ??= RecipeRepository();

  bool isLoading = false;
  bool isLoadingRecipes = false;
  bool isSavingRecipe = false;
  bool isDeletingRecipe = false;
  String? error;
  String? recipesError;

  String? role;
  List<RecipeModel> recipes = const [];
  AcademyTab selectedAcademyTab = AcademyTab.map;

  bool _isInitialized = false;
  bool _hasLoadedRecipes = false;
  bool _isDisposed = false;
  RealtimeChannel? _academyRealtimeChannel;
  Timer? _recipesRealtimeDebounce;

  static const Duration _realtimeRefreshDebounce = Duration(milliseconds: 350);

  bool get isInitialized => _isInitialized;

  bool get isAdmin => role?.toLowerCase() == 'admin';

  void initialize(SessionProvider session) {
    if (_isInitialized) return;

    _isInitialized = true;
    _loadFromSession(session);
    if (error != null) return;

    if (isAdmin) {
      selectedAcademyTab = AcademyTab.recipes;
    }

    _startRealtimeSubscriptions();
    if (selectedAcademyTab == AcademyTab.recipes) {
      unawaited(loadRecipes());
    }
  }

  void setAcademyTab(AcademyTab tab) {
    if (selectedAcademyTab == tab) return;

    selectedAcademyTab = tab;
    notifyListeners();

    if (tab == AcademyTab.recipes) {
      unawaited(loadRecipes());
    }
  }

  Future<void> refreshSelectedTab() {
    return switch (selectedAcademyTab) {
      AcademyTab.map => Future.value(),
      AcademyTab.recipes => loadRecipes(forceRefresh: true),
    };
  }

  Future<void> loadRecipes({
    bool forceRefresh = false,
    bool showLoading = true,
  }) async {
    if (!forceRefresh && _hasLoadedRecipes) return;

    _hasLoadedRecipes = true;
    recipesError = null;
    if (showLoading) {
      isLoadingRecipes = true;
      _notifyIfAlive();
    }

    try {
      final result = await _recipes.getRecipes();

      switch (result) {
        case BaseResultSuccess(data: final recipesData):
          recipes = recipesData;
          recipesError = null;
        case BaseResultError(:final message):
          recipesError = message;
      }
    } catch (_) {
      recipesError = 'No se pudieron cargar las recetas';
    } finally {
      if (showLoading) {
        isLoadingRecipes = false;
      }
      _notifyIfAlive();
    }
  }

  Future<BaseResult<void>> createRecipe({
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
    required Uint8List imageBytes,
    required String imageFileName,
  }) async {
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = _validateRecipeData(
      title: title,
      description: description,
      oilRecommendation: oilRecommendation,
      ingredients: ingredients,
      preparation: preparation,
    );
    if (validationError != null) return BaseResultError(validationError);

    if (imageBytes.isEmpty) {
      return const BaseResultError('Selecciona una imagen para la receta');
    }

    isSavingRecipe = true;
    recipesError = null;
    _notifyIfAlive();

    final result = await _recipes.createRecipe(
      title: title.trim(),
      description: description.trim(),
      oilRecommendation: oilRecommendation.trim(),
      ingredients: ingredients.trim(),
      preparation: preparation.trim(),
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );

    switch (result) {
      case BaseResultSuccess(data: final recipe):
        recipes = [recipe, ...recipes]..sort(_compareRecipes);
        isSavingRecipe = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        recipesError = message;
        isSavingRecipe = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> updateRecipe({
    required RecipeModel recipe,
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
    Uint8List? imageBytes,
    String? imageFileName,
  }) async {
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    final validationError = _validateRecipeData(
      title: title,
      description: description,
      oilRecommendation: oilRecommendation,
      ingredients: ingredients,
      preparation: preparation,
    );
    if (validationError != null) return BaseResultError(validationError);

    if ((imageBytes == null) != (imageFileName == null)) {
      return const BaseResultError('No se pudo leer la imagen seleccionada');
    }

    isSavingRecipe = true;
    recipesError = null;
    _notifyIfAlive();

    final result = await _recipes.updateRecipe(
      recipe: recipe,
      title: title.trim(),
      description: description.trim(),
      oilRecommendation: oilRecommendation.trim(),
      ingredients: ingredients.trim(),
      preparation: preparation.trim(),
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );

    switch (result) {
      case BaseResultSuccess(data: final updatedRecipe):
        recipes =
            recipes
                .map(
                  (item) => item.id == updatedRecipe.id ? updatedRecipe : item,
                )
                .toList(growable: false)
              ..sort(_compareRecipes);
        isSavingRecipe = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        recipesError = message;
        isSavingRecipe = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  Future<BaseResult<void>> deleteRecipe(RecipeModel recipe) async {
    if (!isAdmin) return const BaseResultError('Acción no permitida');

    isDeletingRecipe = true;
    recipesError = null;
    _notifyIfAlive();

    final result = await _recipes.deleteRecipe(recipe);

    switch (result) {
      case BaseResultSuccess():
        recipes = recipes
            .where((item) => item.id != recipe.id)
            .toList(growable: false);
        isDeletingRecipe = false;
        _notifyIfAlive();
        return const BaseResultSuccess(null);
      case BaseResultError(:final message):
        recipesError = message;
        isDeletingRecipe = false;
        _notifyIfAlive();
        return BaseResultError(message);
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _recipesRealtimeDebounce?.cancel();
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
    } catch (_) {
      error = 'Error cargando datos';
    } finally {
      isLoading = false;
      _notifyIfAlive();
    }
  }

  void _startRealtimeSubscriptions() {
    if (_academyRealtimeChannel != null) return;

    _academyRealtimeChannel = Supabase.instance.client
        .channel('academy-recipes-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'recipes',
          callback: (_) => _scheduleRecipesRealtimeRefresh(),
        )
        .subscribe();
  }

  void _removeRealtimeSubscriptions() {
    final channel = _academyRealtimeChannel;
    if (channel == null) return;

    _academyRealtimeChannel = null;
    unawaited(Supabase.instance.client.removeChannel(channel));
  }

  void _scheduleRecipesRealtimeRefresh() {
    if (_isDisposed || !_hasLoadedRecipes) return;

    _recipesRealtimeDebounce?.cancel();
    _recipesRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      unawaited(loadRecipes(forceRefresh: true, showLoading: false));
    });
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }

  String? _validateRecipeData({
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
  }) {
    if (title.trim().isEmpty) return 'El título no puede estar vacío';
    if (description.trim().isEmpty) {
      return 'La descripción no puede estar vacía';
    }
    if (oilRecommendation.trim().isEmpty) {
      return 'La recomendación de aceite no puede estar vacía';
    }
    if (ingredients.trim().isEmpty) {
      return 'Los ingredientes no pueden estar vacíos';
    }
    if (preparation.trim().isEmpty) {
      return 'La preparación no puede estar vacía';
    }

    return null;
  }

  int _compareRecipes(RecipeModel a, RecipeModel b) {
    return b.createdAt.compareTo(a.createdAt);
  }
}
