import 'dart:typed_data';

import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/dynamic_content_translation_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RecipeDao {
  RecipeDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const String _recipeMediaBucket = 'recipe-media';

  DynamicContentTranslationService get _translator =>
      DynamicContentTranslationService(client: _client);

  Future<BaseResult<List<RecipeModel>>> getRecipes() async {
    try {
      final data = await _client
          .from('recipes')
          .select()
          .order('created_at', ascending: false);

      final recipes = data
          .whereType<Map<String, dynamic>>()
          .map(RecipeModel.fromJson)
          .toList(growable: false);

      return BaseResultSuccess(recipes);
    } catch (_) {
      return const BaseResultError('No se pudieron cargar las recetas');
    }
  }

  Future<BaseResult<RecipeModel>> createRecipe({
    required String title,
    required String description,
    required String oilRecommendation,
    required String ingredients,
    required String preparation,
    required Uint8List imageBytes,
    required String imageFileName,
  }) async {
    _UploadedRecipeImage? uploadedImage;

    try {
      uploadedImage = await _uploadRecipeImage(
        bytes: imageBytes,
        fileName: imageFileName,
      );

      final data = await _client
          .from('recipes')
          .insert({
            'title': title.trim(),
            'description': description.trim(),
            'oil_recommendation': oilRecommendation.trim(),
            'ingredients': ingredients.trim(),
            'preparation': preparation.trim(),
            'image_url': uploadedImage.url,
          })
          .select()
          .single();

      await _translator.translateRecord(
        table: 'recipes',
        id: data['id'] as String,
      );

      return BaseResultSuccess(
        await _getRecipe(data['id'] as String) ?? RecipeModel.fromJson(data),
      );
    } catch (_) {
      if (uploadedImage != null) {
        await _removeStoragePaths([uploadedImage.path]);
      }
      return const BaseResultError('No se pudo crear la receta');
    }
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
  }) async {
    _UploadedRecipeImage? uploadedImage;

    try {
      var imageUrl = recipe.imageUrl;

      if (imageBytes != null && imageFileName != null) {
        uploadedImage = await _uploadRecipeImage(
          bytes: imageBytes,
          fileName: imageFileName,
        );
        imageUrl = uploadedImage.url;
      }

      final data = await _client
          .from('recipes')
          .update({
            'title': title.trim(),
            'description': description.trim(),
            'oil_recommendation': oilRecommendation.trim(),
            'ingredients': ingredients.trim(),
            'preparation': preparation.trim(),
            'image_url': imageUrl,
          })
          .eq('id', recipe.id)
          .select()
          .single();

      if (uploadedImage != null) {
        final oldPath = _storagePathFromPublicUrl(recipe.imageUrl);
        if (oldPath != null) {
          await _removeStoragePaths([oldPath]);
        }
      }

      await _translator.translateRecord(table: 'recipes', id: recipe.id);

      return BaseResultSuccess(
        await _getRecipe(recipe.id) ?? RecipeModel.fromJson(data),
      );
    } catch (_) {
      if (uploadedImage != null) {
        await _removeStoragePaths([uploadedImage.path]);
      }
      return const BaseResultError('No se pudo actualizar la receta');
    }
  }

  Future<RecipeModel?> _getRecipe(String id) async {
    final data = await _client
        .from('recipes')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return RecipeModel.fromJson(data);
  }

  Future<BaseResult<void>> deleteRecipe(RecipeModel recipe) async {
    try {
      final deletedRecipe = await _client
          .from('recipes')
          .delete()
          .eq('id', recipe.id)
          .select('id')
          .maybeSingle();

      if (deletedRecipe == null) {
        return const BaseResultError('No se pudo eliminar la receta');
      }

      final storagePath = _storagePathFromPublicUrl(recipe.imageUrl);
      if (storagePath != null) {
        await _removeStoragePaths([storagePath]);
      }

      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError('No se pudo eliminar la receta');
    }
  }

  Future<_UploadedRecipeImage> _uploadRecipeImage({
    required Uint8List bytes,
    required String fileName,
  }) async {
    final storagePath = _storagePath(fileName);

    await _client.storage
        .from(_recipeMediaBucket)
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentType(fileName),
            upsert: false,
          ),
        );

    final publicUrl = _client.storage
        .from(_recipeMediaBucket)
        .getPublicUrl(storagePath);

    return _UploadedRecipeImage(url: publicUrl, path: storagePath);
  }

  String _storagePath(String fileName) {
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final safeName = fileName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    final extension = _extension(fileName);

    return 'recipes/$timestamp-$safeName$extension';
  }

  String _extension(String fileName) {
    final hasExtension = RegExp(r'\.[a-zA-Z0-9]+$').hasMatch(fileName);
    if (hasExtension) return '';

    return '.jpg';
  }

  String _contentType(String fileName) {
    final extension = fileName.split('.').last.toLowerCase();

    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };
  }

  String? _storagePathFromPublicUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    final marker = '/object/public/$_recipeMediaBucket/';
    final markerIndex = uri.path.indexOf(marker);
    if (markerIndex == -1) return null;

    final path = uri.path.substring(markerIndex + marker.length);
    if (path.isEmpty) return null;

    return Uri.decodeComponent(path);
  }

  Future<void> _removeStoragePaths(List<String> paths) async {
    if (paths.isEmpty) return;

    try {
      await _client.storage.from(_recipeMediaBucket).remove(paths);
    } catch (_) {
      return;
    }
  }
}

class _UploadedRecipeImage {
  const _UploadedRecipeImage({required this.url, required this.path});

  final String url;
  final String path;
}
