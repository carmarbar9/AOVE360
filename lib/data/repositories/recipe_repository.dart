import 'dart:typed_data';

import 'package:aove360/data/dao/recipe_dao.dart';
import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/data/network/base_result.dart';

class RecipeRepository {
  RecipeRepository({RecipeDao? recipeDao}) : _recipeDao = recipeDao;

  RecipeDao? _recipeDao;

  RecipeDao get _recipes => _recipeDao ??= RecipeDao();

  Future<BaseResult<List<RecipeModel>>> getRecipes() {
    return _recipes.getRecipes();
  }

  Future<BaseResult<RecipeModel>> createRecipe({
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
    required Uint8List imageBytes,
    required String imageFileName,
  }) {
    return _recipes.createRecipe(
      title: title,
      description: description,
      oilRecommendation: oilRecommendation,
      ingredients: ingredients,
      preparation: preparation,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
  }

  Future<BaseResult<RecipeModel>> updateRecipe({
    required RecipeModel recipe,
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
    Uint8List? imageBytes,
    String? imageFileName,
  }) {
    return _recipes.updateRecipe(
      recipe: recipe,
      title: title,
      description: description,
      oilRecommendation: oilRecommendation,
      ingredients: ingredients,
      preparation: preparation,
      imageBytes: imageBytes,
      imageFileName: imageFileName,
    );
  }

  Future<BaseResult<void>> deleteRecipe(RecipeModel recipe) {
    return _recipes.deleteRecipe(recipe);
  }
}
