import 'dart:async';

import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

class HomeStoryMediaOrderModal extends StatefulWidget {
  const HomeStoryMediaOrderModal({
    super.key,
    required this.media,
    required this.onConfirm,
  });

  final List<StoryMediaModel> media;
  final Future<bool> Function(List<StoryMediaModel> media) onConfirm;

  @override
  State<HomeStoryMediaOrderModal> createState() =>
      _HomeStoryMediaOrderModalState();
}

class _HomeStoryMediaOrderModalState extends State<HomeStoryMediaOrderModal> {
  late List<StoryMediaModel> _orderedMedia;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _orderedMedia = [...widget.media]
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      child: Dialog(
        insetPadding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.md),
          vertical: responsive.value(AppSpacing.lg),
        ),
        backgroundColor: AppColors.transparent,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(360),
            maxHeight: responsive.height * 0.84,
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
                  const _ModalHeader(),
                  SizedBox(height: responsive.value(AppSpacing.md)),
                  Flexible(
                    child: ReorderableListView.builder(
                      buildDefaultDragHandles: false,
                      shrinkWrap: true,
                      proxyDecorator: _proxyDecorator,
                      itemCount: _orderedMedia.length,
                      onReorder: _onReorder,
                      itemBuilder: (context, index) {
                        final media = _orderedMedia[index];

                        return _MediaOrderTile(
                          key: ValueKey(media.id),
                          index: index,
                          media: media,
                          isEnabled: !_isSubmitting,
                        );
                      },
                    ),
                  ),
                  SizedBox(height: responsive.value(AppSpacing.md)),
                  _ConfirmButton(isSubmitting: _isSubmitting, onTap: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _proxyDecorator(Widget child, int index, Animation<double> animation) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final value = Curves.easeOutCubic.transform(animation.value);

        return Transform.scale(
          scale: 1 + value * 0.025,
          child: Material(
            color: AppColors.transparent,
            elevation: 10 * value,
            borderRadius: BorderRadius.circular(12),
            child: child,
          ),
        );
      },
      child: child,
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (_isSubmitting) return;

    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final item = _orderedMedia.removeAt(oldIndex);
      _orderedMedia.insert(newIndex, item);
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    final shouldClose = await widget.onConfirm(_orderedMedia);
    if (!mounted) return;

    if (shouldClose) {
      Navigator.of(context).pop();
      return;
    }

    setState(() => _isSubmitting = false);
  }
}

class _ModalHeader extends StatelessWidget {
  const _ModalHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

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
                l10n.orderGallery,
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
                Icons.close_rounded,
                color: colorScheme.primary,
                size: responsive.icon(32),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MediaOrderTile extends StatelessWidget {
  const _MediaOrderTile({
    super.key,
    required this.index,
    required this.media,
    required this.isEnabled,
  });

  final int index;
  final StoryMediaModel media;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.sm)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.secondary.withValues(alpha: 0.20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.14),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
          child: Row(
            children: [
              _MediaPreview(media: media),
              SizedBox(width: responsive.value(AppSpacing.md)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      media.isVideo ? l10n.video : l10n.image,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontSize: responsive.text(14),
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                    SizedBox(height: responsive.value(3, minScale: 0.94)),
                    Text(
                      l10n.positionWithNumber(index + 1),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.62),
                        fontVariations: AppTheme.expandedRegular,
                      ),
                    ),
                  ],
                ),
              ),
              ReorderableDragStartListener(
                index: index,
                enabled: isEnabled,
                child: SizedBox(
                  width: responsive.value(42, minScale: 0.94, maxScale: 1.04),
                  height: responsive.value(42, minScale: 0.94, maxScale: 1.04),
                  child: Icon(
                    Icons.drag_handle_rounded,
                    color: colorScheme.primary.withValues(
                      alpha: isEnabled ? 1 : 0.34,
                    ),
                    size: responsive.icon(26),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MediaPreview extends StatelessWidget {
  const _MediaPreview({required this.media});

  final StoryMediaModel media;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final size = responsive.value(58, minScale: 0.94, maxScale: 1.04);

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: size,
        height: size,
        child: media.isVideo
            ? ColoredBox(
                color: colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  color: colorScheme.primary,
                  size: responsive.icon(30),
                ),
              )
            : AppCachedImage(
                url: media.url,
                fit: BoxFit.cover,
                errorIconSize: responsive.icon(24),
              ),
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.isSubmitting, required this.onTap});

  final bool isSubmitting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return AppGlassButton(
      onPressed: isSubmitting ? null : onTap,
      width: 166,
      height: 42,
      borderRadius: 99,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSubmitting) ...[
              AppLoadingOverlay(size: responsive.icon(18), fullScreen: false),
              SizedBox(width: responsive.value(AppSpacing.xs)),
            ],
            Text(
              l10n.save,
              maxLines: 1,
              style: theme.textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurface,
                fontSize: responsive.text(16),
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.xs)),
            Icon(
              EvaIcons.saveOutline,
              color: colorScheme.primary,
              size: responsive.icon(20),
            ),
          ],
        ),
      ),
    );
  }
}
