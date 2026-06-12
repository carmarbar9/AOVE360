import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class AppVideoPlayerModal extends StatefulWidget {
  const AppVideoPlayerModal({super.key, required this.url, this.title});

  final String url;
  final String? title;

  @override
  State<AppVideoPlayerModal> createState() => _AppVideoPlayerModalState();
}

class _AppVideoPlayerModalState extends State<AppVideoPlayerModal> {
  VideoPlayerController? _controller;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void dispose() {
    final controller = _controller;
    _controller = null;
    unawaited(controller?.dispose());
    super.dispose();
  }

  void _initializeController() {
    final uri = Uri.tryParse(widget.url);
    if (uri == null || !uri.hasScheme) {
      _hasError = true;
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;

    controller
        .initialize()
        .then((_) {
          if (!mounted) return;

          controller.setLooping(false);
          unawaited(controller.play());
          setState(() {});
        })
        .catchError((_) {
          if (!mounted) return;

          setState(() => _hasError = true);
        });
  }

  void _togglePlayback() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isPlaying) {
      unawaited(controller.pause());
      return;
    }

    if (controller.value.position >= controller.value.duration) {
      unawaited(controller.seekTo(Duration.zero));
    }

    unawaited(controller.play());
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final screenSize = MediaQuery.sizeOf(context);

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.md),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsive.contentMaxWidth(760),
          maxHeight: screenSize.height * 0.84,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.modalBorderColor,
              width: responsive.value(4, minScale: 0.94, maxScale: 1.04),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.value(AppSpacing.sm),
              responsive.value(AppSpacing.sm),
              responsive.value(AppSpacing.sm),
              responsive.value(AppSpacing.md),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ModalHeader(title: widget.title ?? context.l10n.video),
                SizedBox(height: responsive.value(AppSpacing.md)),
                Flexible(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      width: double.infinity,
                      height: screenSize.height * 0.70,
                      child: ColoredBox(
                        color: colorScheme.secondary.withValues(alpha: 0.45),
                        child: _VideoContent(
                          controller: _controller,
                          hasError: _hasError,
                          onTap: _togglePlayback,
                        ),
                      ),
                    ),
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

class _ModalHeader extends StatelessWidget {
  const _ModalHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(22),
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(4, minScale: 0.94)),
              Container(
                width: responsive.value(138, minScale: 0.90, maxScale: 1.04),
                height: responsive.value(5, minScale: 0.94, maxScale: 1.04),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.70),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          child: SizedBox(
            width: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            height: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              alignment: Alignment.topRight,
              icon: Icon(
                EvaIcons.closeCircleOutline,
                color: colorScheme.primary,
                size: responsive.icon(34),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VideoContent extends StatelessWidget {
  const _VideoContent({
    required this.controller,
    required this.hasError,
    required this.onTap,
  });

  final VideoPlayerController? controller;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final controller = this.controller;

    if (controller == null) {
      return _VideoFallback(hasError: hasError);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ValueListenableBuilder<VideoPlayerValue>(
        valueListenable: controller,
        builder: (context, value, _) {
          if (hasError || value.hasError) {
            return const _VideoFallback(hasError: true);
          }

          if (!value.isInitialized) {
            return Center(
              child: AppLoadingOverlay(
                size: responsive.value(48),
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
                child: RotatedBox(
                  quarterTurns: value.size.width > value.size.height ? 1 : 0,
                  child: SizedBox(
                    width: value.size.width,
                    height: value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
              ),
              if (value.isBuffering)
                Center(
                  child: AppLoadingOverlay(
                    size: responsive.value(48),
                    fullScreen: false,
                  ),
                ),
              if (!value.isPlaying)
                Center(
                  child: Container(
                    width: responsive.value(62),
                    height: responsive.value(62),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.74),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: AppColors.white,
                      size: responsive.icon(48),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _VideoFallback extends StatelessWidget {
  const _VideoFallback({required this.hasError});

  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: hasError
          ? Icon(
              Icons.video_file_outlined,
              color: colorScheme.primary,
              size: responsive.icon(44),
            )
          : AppLoadingOverlay(size: responsive.value(48), fullScreen: false),
    );
  }
}
