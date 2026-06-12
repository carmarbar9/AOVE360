import 'dart:typed_data';

import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/dynamic_content_translation_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AwardDao {
  AwardDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  static const String _awardMediaBucket = 'award-media';

  DynamicContentTranslationService get _translator =>
      DynamicContentTranslationService(client: _client);

  Future<BaseResult<List<AwardModel>>> getAwards() async {
    try {
      final data = await _client
          .from('awards')
          .select()
          .order('year', ascending: false)
          .order('created_at', ascending: false);

      final awards = data
          .whereType<Map<String, dynamic>>()
          .map(AwardModel.fromJson)
          .toList(growable: false);

      return BaseResultSuccess(awards);
    } catch (_) {
      return const BaseResultError("No se pudieron cargar los premios");
    }
  }

  Future<BaseResult<AwardModel>> createAward({
    required String title,
    required String description,
    required int year,
    required Uint8List awardImageBytes,
    required String awardImageFileName,
    required Uint8List productImageBytes,
    required String productImageFileName,
  }) async {
    final uploadedPaths = <String>[];

    try {
      final awardImage = await _uploadAwardImage(
        bytes: awardImageBytes,
        fileName: awardImageFileName,
        folder: 'awards',
      );
      uploadedPaths.add(awardImage.path);

      final productImage = await _uploadAwardImage(
        bytes: productImageBytes,
        fileName: productImageFileName,
        folder: 'products',
      );
      uploadedPaths.add(productImage.path);

      final data = await _client
          .from('awards')
          .insert({
            'title': title.trim(),
            'description': description.trim(),
            'year': year,
            'award_image': awardImage.url,
            'product_image': productImage.url,
          })
          .select()
          .single();

      await _translator.translateRecord(
        table: 'awards',
        id: data['id'] as String,
      );

      return BaseResultSuccess(
        await _getAward(data['id'] as String) ?? AwardModel.fromJson(data),
      );
    } catch (_) {
      await _removeStoragePaths(uploadedPaths);
      return const BaseResultError("No se pudo crear el premio");
    }
  }

  Future<BaseResult<AwardModel>> updateAward({
    required AwardModel award,
    required String title,
    required String description,
    required int year,
    Uint8List? awardImageBytes,
    String? awardImageFileName,
    Uint8List? productImageBytes,
    String? productImageFileName,
  }) async {
    final uploadedPaths = <String>[];

    try {
      var awardImageUrl = award.awardImage;
      var productImageUrl = award.productImage;

      if (awardImageBytes != null && awardImageFileName != null) {
        final uploadedAwardImage = await _uploadAwardImage(
          bytes: awardImageBytes,
          fileName: awardImageFileName,
          folder: 'awards',
        );
        uploadedPaths.add(uploadedAwardImage.path);
        awardImageUrl = uploadedAwardImage.url;
      }

      if (productImageBytes != null && productImageFileName != null) {
        final uploadedProductImage = await _uploadAwardImage(
          bytes: productImageBytes,
          fileName: productImageFileName,
          folder: 'products',
        );
        uploadedPaths.add(uploadedProductImage.path);
        productImageUrl = uploadedProductImage.url;
      }

      final data = await _client
          .from('awards')
          .update({
            'title': title.trim(),
            'description': description.trim(),
            'year': year,
            'award_image': awardImageUrl,
            'product_image': productImageUrl,
          })
          .eq('id', award.id)
          .select()
          .single();

      await _removeStoragePaths(
        [
          if (awardImageBytes != null)
            _storagePathFromPublicUrl(award.awardImage),
          if (productImageBytes != null)
            _storagePathFromPublicUrl(award.productImage),
        ].whereType<String>().toList(growable: false),
      );

      await _translator.translateRecord(table: 'awards', id: award.id);

      return BaseResultSuccess(
        await _getAward(award.id) ?? AwardModel.fromJson(data),
      );
    } catch (_) {
      await _removeStoragePaths(uploadedPaths);
      return const BaseResultError("No se pudo actualizar el premio");
    }
  }

  Future<AwardModel?> _getAward(String id) async {
    final data = await _client
        .from('awards')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (data == null) return null;
    return AwardModel.fromJson(data);
  }

  Future<BaseResult<void>> deleteAward(AwardModel award) async {
    try {
      await _client.from('awards').delete().eq('id', award.id);

      await _removeStoragePaths(
        [
          _storagePathFromPublicUrl(award.awardImage),
          _storagePathFromPublicUrl(award.productImage),
        ].whereType<String>().toList(growable: false),
      );

      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError("No se pudo eliminar el premio");
    }
  }

  Future<_UploadedAwardImage> _uploadAwardImage({
    required Uint8List bytes,
    required String fileName,
    required String folder,
  }) async {
    final storagePath = _storagePath(folder: folder, fileName: fileName);

    await _client.storage
        .from(_awardMediaBucket)
        .uploadBinary(
          storagePath,
          bytes,
          fileOptions: FileOptions(
            contentType: _contentType(fileName),
            upsert: false,
          ),
        );

    final publicUrl = _client.storage
        .from(_awardMediaBucket)
        .getPublicUrl(storagePath);

    return _UploadedAwardImage(url: publicUrl, path: storagePath);
  }

  String _storagePath({required String folder, required String fileName}) {
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final safeName = fileName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');
    final extension = _extension(fileName);

    return '$folder/$timestamp-$safeName$extension';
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

    final marker = '/object/public/$_awardMediaBucket/';
    final markerIndex = uri.path.indexOf(marker);
    if (markerIndex == -1) return null;

    final path = uri.path.substring(markerIndex + marker.length);
    if (path.isEmpty) return null;

    return Uri.decodeComponent(path);
  }

  Future<void> _removeStoragePaths(List<String> paths) async {
    if (paths.isEmpty) return;

    try {
      await _client.storage.from(_awardMediaBucket).remove(paths);
    } catch (_) {
      return;
    }
  }
}

class _UploadedAwardImage {
  const _UploadedAwardImage({required this.url, required this.path});

  final String url;
  final String path;
}
