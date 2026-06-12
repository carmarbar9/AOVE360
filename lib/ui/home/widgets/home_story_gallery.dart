import 'dart:async';

import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_empty_state.dart';
import 'package:aove360/ui/base/app_image_viewer_modal.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_video_player_modal.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class HomeStoryGallery extends StatefulWidget {
  const HomeStoryGallery({
    super.key,
    required this.media,
    required this.onDelete,
  });

  final List<StoryMediaModel> media;
  final ValueChanged<StoryMediaModel>? onDelete;

  @override
  State<HomeStoryGallery> createState() => _HomeStoryGalleryState();
}

class _HomeStoryGalleryState extends State<HomeStoryGallery> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(keepPage: false);
  }

  @override
  void didUpdateWidget(covariant HomeStoryGallery oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_currentIndex >= widget.media.length && widget.media.isNotEmpty) {
      _currentIndex = widget.media.length - 1;
      unawaited(
        _pageController.animateToPage(
          _currentIndex,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    final media = widget.media;

    if (media.isEmpty) {
      return AppAnimatedSwitcher(
        child: Container(
          key: const ValueKey('story-gallery-empty'),
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.20),
            ),
          ),
          child: AppEmptyState(
            icon: Icons.photo_library_outlined,
            title: l10n.galleryEmpty,
            message: widget.onDelete != null
                ? l10n.galleryAdminMessage
                : l10n.galleryClientMessage,
            compact: true,
          ),
        ),
      );
    }

    return AppAnimatedSwitcher(
      child: DecoratedBox(
        key: const ValueKey('story-gallery-content'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.24),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ColoredBox(
            color: colorScheme.secondary.withValues(alpha: 0.28),
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: media.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return _GalleryMediaPreview(
                      media: media[index],
                      isActive: index == _currentIndex,
                    );
                  },
                ),
                if (widget.onDelete != null)
                  Positioned(
                    top: responsive.value(AppSpacing.sm),
                    right: responsive.value(AppSpacing.sm),
                    child: _GalleryDeleteButton(
                      onTap: () => widget.onDelete!(media[_currentIndex]),
                    ),
                  ),
                if (media.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: responsive.value(AppSpacing.xs),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var index = 0; index < media.length; index++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 160),
                            width: responsive.value(
                              index == _currentIndex ? 18 : 7,
                              minScale: 0.90,
                            ),
                            height: responsive.value(7, minScale: 0.90),
                            margin: EdgeInsets.symmetric(
                              horizontal: responsive.value(3, minScale: 0.90),
                            ),
                            decoration: BoxDecoration(
                              color: index == _currentIndex
                                  ? colorScheme.primary
                                  : colorScheme.surface.withValues(alpha: 0.80),
                              borderRadius: BorderRadius.circular(99),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryMediaPreview extends StatelessWidget {
  const _GalleryMediaPreview({required this.media, required this.isActive});

  final StoryMediaModel media;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    if (media.isVideo) {
      return _GalleryVideoPreview(media: media, isActive: isActive);
    }

    void openExpandedImage() {
      unawaited(AppImageViewerModal.open(context, url: media.url));
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        AppCachedImage(
          url: media.url,
          fit: BoxFit.cover,
          errorIconSize: responsive.icon(34),
        ),
        Positioned(
          right: responsive.value(AppSpacing.sm),
          bottom: responsive.value(AppSpacing.sm),
          child: _GalleryMediaExpandButton(onTap: openExpandedImage),
        ),
      ],
    );
  }
}

class _GalleryVideoPreview extends StatefulWidget {
  const _GalleryVideoPreview({required this.media, required this.isActive});

  final StoryMediaModel media;
  final bool isActive;

  @override
  State<_GalleryVideoPreview> createState() => _GalleryVideoPreviewState();
}

class _GalleryVideoPreviewState extends State<_GalleryVideoPreview> {
  VideoPlayerController? _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant _GalleryVideoPreview oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.media.url != widget.media.url) {
      _disposeController();
      _initializeController();
      return;
    }

    if (oldWidget.isActive && !widget.isActive) {
      unawaited(_controller?.pause());
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _initializeController() {
    final uri = Uri.tryParse(widget.media.url);
    if (uri == null || !uri.hasScheme) {
      _hasError = true;
      return;
    }

    _hasError = false;
    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;

    controller
        .initialize()
        .then((_) {
          if (!mounted) return;

          controller.setLooping(false);
          setState(() {});
        })
        .catchError((_) {
          if (!mounted) return;

          setState(() => _hasError = true);
        });
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    unawaited(controller?.dispose());
  }

  void _togglePlayback() {
    final controller = _controller;
    if (!widget.isActive ||
        controller == null ||
        !controller.value.isInitialized) {
      return;
    }

    if (controller.value.isPlaying) {
      unawaited(controller.pause());
      return;
    }

    if (controller.value.position >= controller.value.duration) {
      unawaited(controller.seekTo(Duration.zero));
    }

    unawaited(controller.play());
  }

  void _openExpandedVideo() {
    unawaited(_controller?.pause());

    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => AppVideoPlayerModal(url: widget.media.url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final responsive = context.responsive;
    final controller = _controller;

    return ColoredBox(
      color: colorScheme.secondary.withValues(alpha: 0.45),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _togglePlayback,
        child: controller == null
            ? _GalleryVideoFallback(hasError: _hasError)
            : ValueListenableBuilder<VideoPlayerValue>(
                valueListenable: controller,
                builder: (context, value, _) {
                  if (_hasError || value.hasError) {
                    return const _GalleryVideoFallback(hasError: true);
                  }

                  if (!value.isInitialized) {
                    return Center(
                      child: AppLoadingOverlay(
                        size: responsive.value(42),
                        fullScreen: false,
                      ),
                    );
                  }

                  return Stack(
                    fit: StackFit.expand,
                    alignment: Alignment.center,
                    children: [
                      FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: value.size.width,
                          height: value.size.height,
                          child: VideoPlayer(controller),
                        ),
                      ),
                      if (value.isBuffering)
                        Center(
                          child: AppLoadingOverlay(
                            size: responsive.value(42),
                            fullScreen: false,
                          ),
                        ),
                      if (!value.isPlaying)
                        Center(
                          child: _GalleryVideoPlayButton(
                            icon: Icons.play_arrow_rounded,
                            size: responsive.value(54),
                            iconSize: responsive.icon(42),
                          ),
                        ),
                      Positioned(
                        right: responsive.value(AppSpacing.sm),
                        bottom: responsive.value(AppSpacing.sm),
                        child: _GalleryMediaExpandButton(
                          onTap: _openExpandedVideo,
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _GalleryVideoFallback extends StatelessWidget {
  const _GalleryVideoFallback({required this.hasError});

  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final responsive = context.responsive;

    return Center(
      child: hasError
          ? Icon(
              Icons.video_file_outlined,
              color: colorScheme.primary,
              size: responsive.icon(40),
            )
          : _GalleryVideoPlayButton(
              icon: Icons.play_arrow_rounded,
              size: responsive.value(54),
              iconSize: responsive.icon(42),
            ),
    );
  }
}

class _GalleryMediaExpandButton extends StatelessWidget {
  const _GalleryMediaExpandButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: responsive.value(42, minScale: 0.94, maxScale: 1.04),
      height: responsive.value(42, minScale: 0.94, maxScale: 1.04),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.74),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          onPressed: onTap,
          padding: EdgeInsets.zero,
          icon: Icon(
            Icons.open_in_full_rounded,
            color: AppColors.white,
            size: responsive.icon(22),
          ),
        ),
      ),
    );
  }
}

class _GalleryVideoPlayButton extends StatelessWidget {
  const _GalleryVideoPlayButton({
    required this.icon,
    required this.size,
    required this.iconSize,
  });

  final IconData icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.74),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: AppColors.white, size: iconSize),
    );
  }
}

class _GalleryDeleteButton extends StatelessWidget {
  const _GalleryDeleteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: responsive.value(42, minScale: 0.94, maxScale: 1.04),
      height: responsive.value(42, minScale: 0.94, maxScale: 1.04),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.primary.withValues(alpha: 0.74),
          shape: BoxShape.circle,
        ),
        child: IconButton(
          onPressed: onTap,
          padding: EdgeInsets.zero,
          icon: Icon(
            Icons.delete_outline_rounded,
            color: AppColors.white,
            size: responsive.icon(24),
          ),
        ),
      ),
    );
  }
}
