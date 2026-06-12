import 'dart:typed_data';

import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/data/models/entities/story_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/dynamic_content_translation_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoryDao {
  StoryDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  static const String _storyMediaBucket = 'story-media';

  final SupabaseClient _client;

  DynamicContentTranslationService get _translator =>
      DynamicContentTranslationService(client: _client);

  Future<BaseResult<StoryModel?>> getCurrentStory() async {
    try {
      final storyData = await _client
          .from('story')
          .select()
          .order('created_at', ascending: true)
          .limit(1)
          .maybeSingle();

      if (storyData == null) {
        return const BaseResultSuccess(null);
      }

      final storyId = storyData['id'] as String;
      final media = await _getStoryMedia(storyId);

      return BaseResultSuccess(StoryModel.fromJson(storyData, media: media));
    } catch (_) {
      return const BaseResultError("No se pudo cargar la historia");
    }
  }

  Future<BaseResult<StoryModel>> updateStoryContent({
    required String storyId,
    required String content,
    List<StoryMediaModel> media = const [],
  }) async {
    try {
      final storyData = await _client
          .from('story')
          .update({
            'content': content.trim(),
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', storyId)
          .select()
          .single();

      await _translator.translateRecord(table: 'story', id: storyId);
      final translatedStory = await _getStory(storyId);

      return BaseResultSuccess(
        translatedStory?.copyWith(media: media) ??
            StoryModel.fromJson(storyData, media: media),
      );
    } catch (_) {
      return const BaseResultError("No se pudo actualizar el contenido");
    }
  }

  Future<StoryModel?> _getStory(String id) async {
    final storyData = await _client
        .from('story')
        .select()
        .eq('id', id)
        .maybeSingle();
    if (storyData == null) return null;

    return StoryModel.fromJson(storyData);
  }

  Future<BaseResult<StoryMediaModel>> addStoryMedia({
    required String storyId,
    required String url,
    required StoryMediaType type,
    required int order,
  }) async {
    try {
      final mediaData = await _client
          .from('story_media')
          .insert({
            'story_id': storyId,
            'url': url.trim(),
            'type': StoryMediaModel.typeToJson(type),
            'order': order,
          })
          .select()
          .single();

      return BaseResultSuccess(StoryMediaModel.fromJson(mediaData));
    } catch (_) {
      return const BaseResultError("No se pudo añadir el contenido");
    }
  }

  Future<BaseResult<StoryMediaModel>> uploadStoryMedia({
    required String storyId,
    required Uint8List bytes,
    required String fileName,
    required StoryMediaType type,
    required int order,
  }) async {
    try {
      final storagePath = _storagePath(
        storyId: storyId,
        fileName: fileName,
        type: type,
      );
      final contentType = _contentType(fileName: fileName, type: type);

      await _client.storage
          .from(_storyMediaBucket)
          .uploadBinary(
            storagePath,
            bytes,
            fileOptions: FileOptions(contentType: contentType, upsert: false),
          );

      final publicUrl = _client.storage
          .from(_storyMediaBucket)
          .getPublicUrl(storagePath);

      return addStoryMedia(
        storyId: storyId,
        url: publicUrl,
        type: type,
        order: order,
      );
    } catch (_) {
      return const BaseResultError("No se pudo subir el archivo");
    }
  }

  Future<BaseResult<void>> deleteStoryMedia(StoryMediaModel media) async {
    try {
      await _client.from('story_media').delete().eq('id', media.id);

      final storagePath = _storagePathFromPublicUrl(media.url);
      if (storagePath != null) {
        await _client.storage.from(_storyMediaBucket).remove([storagePath]);
      }

      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError("No se pudo eliminar el contenido");
    }
  }

  Future<BaseResult<void>> updateStoryMediaOrder(
    List<StoryMediaModel> media,
  ) async {
    try {
      for (var index = 0; index < media.length; index++) {
        await _client
            .from('story_media')
            .update({'order': 10000 + index})
            .eq('id', media[index].id);
      }

      for (final item in media) {
        await _client
            .from('story_media')
            .update({'order': item.order})
            .eq('id', item.id);
      }

      return const BaseResultSuccess(null);
    } catch (_) {
      return const BaseResultError("No se pudo ordenar la galería");
    }
  }

  Future<List<StoryMediaModel>> _getStoryMedia(String storyId) async {
    final data = await _client
        .from('story_media')
        .select()
        .eq('story_id', storyId)
        .order('order', ascending: true);

    return data
        .whereType<Map<String, dynamic>>()
        .map(StoryMediaModel.fromJson)
        .toList(growable: false);
  }

  String _storagePath({
    required String storyId,
    required String fileName,
    required StoryMediaType type,
  }) {
    final timestamp = DateTime.now().toUtc().millisecondsSinceEpoch;
    final extension = _extension(fileName: fileName, type: type);
    final safeName = fileName
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9._-]+'), '-')
        .replaceAll(RegExp(r'-+'), '-');

    return '$storyId/$timestamp-$safeName$extension';
  }

  String _extension({required String fileName, required StoryMediaType type}) {
    final hasExtension = RegExp(r'\.[a-zA-Z0-9]+$').hasMatch(fileName);
    if (hasExtension) return '';

    return switch (type) {
      StoryMediaType.image => '.jpg',
      StoryMediaType.video => '.mp4',
      StoryMediaType.unknown => '',
    };
  }

  String _contentType({
    required String fileName,
    required StoryMediaType type,
  }) {
    final extension = fileName.split('.').last.toLowerCase();

    return switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      'mp4' => 'video/mp4',
      'mov' => 'video/quicktime',
      'webm' => 'video/webm',
      _ => type == StoryMediaType.video ? 'video/mp4' : 'image/jpeg',
    };
  }

  String? _storagePathFromPublicUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    final marker = '/object/public/$_storyMediaBucket/';
    final markerIndex = uri.path.indexOf(marker);
    if (markerIndex == -1) return null;

    final path = uri.path.substring(markerIndex + marker.length);
    if (path.isEmpty) return null;

    return Uri.decodeComponent(path);
  }
}
