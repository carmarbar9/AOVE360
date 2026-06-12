import 'dart:typed_data';

import 'package:aove360/data/dao/story_dao.dart';
import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/data/models/entities/story_model.dart';
import 'package:aove360/data/network/base_result.dart';

class StoryRepository {
  StoryRepository({StoryDao? storyDao}) : _storyDao = storyDao;

  StoryDao? _storyDao;

  StoryDao get _stories => _storyDao ??= StoryDao();

  Future<BaseResult<StoryModel?>> getCurrentStory() {
    return _stories.getCurrentStory();
  }

  Future<BaseResult<StoryModel>> updateStoryContent({
    required StoryModel story,
    required String content,
  }) {
    return _stories.updateStoryContent(
      storyId: story.id,
      content: content,
      media: story.media,
    );
  }

  Future<BaseResult<StoryMediaModel>> addStoryMedia({
    required StoryModel story,
    required String url,
    required StoryMediaType type,
  }) {
    final nextOrder = _nextMediaOrder(story);

    return _stories.addStoryMedia(
      storyId: story.id,
      url: url,
      type: type,
      order: nextOrder,
    );
  }

  Future<BaseResult<StoryMediaModel>> uploadStoryMedia({
    required StoryModel story,
    required Uint8List bytes,
    required String fileName,
    required StoryMediaType type,
  }) {
    final nextOrder = _nextMediaOrder(story);

    return _stories.uploadStoryMedia(
      storyId: story.id,
      bytes: bytes,
      fileName: fileName,
      type: type,
      order: nextOrder,
    );
  }

  Future<BaseResult<void>> deleteStoryMedia(StoryMediaModel media) {
    return _stories.deleteStoryMedia(media);
  }

  Future<BaseResult<void>> reorderStoryMedia(
    List<StoryMediaModel> media,
  ) {
    final orderedMedia = [
      for (var index = 0; index < media.length; index++)
        media[index].copyWith(order: index),
    ];

    return _stories.updateStoryMediaOrder(orderedMedia);
  }

  int _nextMediaOrder(StoryModel story) {
    if (story.media.isEmpty) return 0;

    return story.media
            .map((media) => media.order)
            .reduce((value, element) => value > element ? value : element) +
        1;
  }
}
