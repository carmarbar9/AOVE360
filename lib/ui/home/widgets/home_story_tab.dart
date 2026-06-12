import 'dart:async';

import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:aove360/data/models/entities/story_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/base/app_confirm_delete_dialog.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_media_picker_modal.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/base/app_text_edit_modal.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:aove360/ui/home/widgets/home_content_box.dart';
import 'package:aove360/ui/home/widgets/home_story_gallery.dart';
import 'package:aove360/ui/home/widgets/home_story_media_order_modal.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeStoryTab extends StatelessWidget {
  const HomeStoryTab({super.key, required this.isAdminMode});

  final bool isAdminMode;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (provider.isLoadingStory) {
      return const AppAnimatedSwitcher(
        child: _HomeStorySkeleton(key: ValueKey('story-loading')),
      );
    }

    if (provider.storyError != null) {
      return AppAnimatedSwitcher(
        child: Padding(
          key: const ValueKey('story-error'),
          padding: EdgeInsets.only(top: responsive.value(AppSpacing.lg)),
          child: Text(
            context.localizedErrorText(provider.storyError!),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
      );
    }

    final story = provider.story;

    return AppAnimatedSwitcher(
      child: LayoutBuilder(
        key: ValueKey('story-content-$isAdminMode'),
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          final heightScale = (availableHeight / 520).clamp(0.72, 1.0);
          final actionHeight = responsive.value(
            36,
            minScale: 0.94,
            maxScale: 1.04,
          );
          final editGap = isAdminMode
              ? responsive.value(AppSpacing.xl * heightScale)
              : 0.0;
          final sectionGap = responsive.value(AppSpacing.lg * heightScale);
          final descriptionHeight = responsive.value(
            (isAdminMode ? 182 : 250) * heightScale,
            minScale: 0.90,
            maxScale: 1.03,
          );
          final galleryHeaderHeight = responsive.value(
            34,
            minScale: 0.94,
            maxScale: 1.04,
          );
          final fixedHeight =
              descriptionHeight +
              (isAdminMode ? editGap + actionHeight + sectionGap : sectionGap) +
              galleryHeaderHeight +
              sectionGap +
              (isAdminMode ? actionHeight + sectionGap : 0);
          final minGalleryHeight = responsive.value(
            120,
            minScale: 0.90,
            maxScale: 1.04,
          );
          final needsEmergencyScroll =
              availableHeight < fixedHeight + minGalleryHeight;

          if (needsEmergencyScroll) {
            return AppScrollbar(
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('home-story-overflow-scroll'),
                primary: false,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: AppBottomNavBar.contentBottomPadding(context),
                ),
                child: _buildStoryContent(
                  context,
                  provider,
                  story,
                  descriptionHeight: descriptionHeight,
                  editGap: editGap,
                  sectionGap: sectionGap,
                  gallery: HomeContentBox(
                    child: SizedBox(
                      height: responsive.value(
                        160,
                        minScale: 0.92,
                        maxScale: 1.04,
                      ),
                      child: HomeStoryGallery(
                        media: story?.media ?? const [],
                        onDelete: isAdminMode
                            ? (media) {
                                _showDeleteMediaDialog(
                                  context,
                                  provider,
                                  media,
                                );
                              }
                            : null,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return _buildStoryContent(
            context,
            provider,
            story,
            descriptionHeight: descriptionHeight,
            editGap: editGap,
            sectionGap: sectionGap,
            bottomPadding: AppBottomNavBar.contentBottomPadding(context),
            gallery: Expanded(
              child: HomeContentBox(
                expandHeight: true,
                child: HomeStoryGallery(
                  media: story?.media ?? const [],
                  onDelete: isAdminMode
                      ? (media) {
                          _showDeleteMediaDialog(context, provider, media);
                        }
                      : null,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStoryContent(
    BuildContext context,
    HomeProvider provider,
    StoryModel? story, {
    required double descriptionHeight,
    required double editGap,
    required double sectionGap,
    required Widget gallery,
    double bottomPadding = 0,
  }) {
    final media = story?.media ?? const <StoryMediaModel>[];
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final l10n = context.l10n;

    return Column(
      children: [
        HomeContentBox(
          child: Column(
            children: [
              _HomeStoryDescription(
                content: story?.localizedContent(isEnglish),
                height: descriptionHeight,
                isAdminMode: isAdminMode,
              ),
              if (isAdminMode) ...[
                SizedBox(height: editGap),
                _HomeSmallActionButton(
                  label: l10n.edit,
                  icon: EvaIcons.edit2Outline,
                  onTap: () => _showEditContentModal(context, provider),
                ),
              ],
            ],
          ),
        ),
        SizedBox(height: sectionGap),
        const _HomeStoryGalleryHeader(),
        SizedBox(height: sectionGap),
        if (isAdminMode) ...[
          HomeContentBox(
            child: _HomeStoryMediaActions(
              canReorder: media.length > 1,
              isReordering: provider.isReorderingStoryMedia,
              onAdd: () => _showAddMediaModal(context, provider),
              onReorder: () => _showReorderMediaModal(context, provider, media),
            ),
          ),
          SizedBox(height: sectionGap),
        ],
        gallery,
        if (bottomPadding > 0) SizedBox(height: bottomPadding),
      ],
    );
  }

  void _showReorderMediaModal(
    BuildContext context,
    HomeProvider provider,
    List<StoryMediaModel> media,
  ) {
    final l10n = context.l10n;
    if (media.length < 2) {
      AppNavigator.showSnackBar(
        l10n.needTwoMediaToOrder,
        type: AppSnackBarType.error,
      );
      return;
    }

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => HomeStoryMediaOrderModal(
          media: media,
          onConfirm: (orderedMedia) async {
            final result = await provider.reorderStoryMedia(orderedMedia);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.gallerySorted,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }

  void _showEditContentModal(BuildContext context, HomeProvider provider) {
    final l10n = context.l10n;
    final story = provider.story;
    if (story == null) {
      AppNavigator.showSnackBar(
        l10n.noStoryConfigured,
        type: AppSnackBarType.error,
      );
      return;
    }

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppTextEditModal(
          title: l10n.storyContent,
          fieldLabel: l10n.storyContent,
          initialValue: story.content,
          onConfirm: (value) async {
            final result = await provider.updateStoryContent(value);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.contentUpdated,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }

  void _showAddMediaModal(BuildContext context, HomeProvider provider) {
    final l10n = context.l10n;
    if (provider.story == null) {
      AppNavigator.showSnackBar(
        l10n.noStoryConfigured,
        type: AppSnackBarType.error,
      );
      return;
    }

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppMediaPickerModal(
          title: l10n.addContent,
          onConfirm: (result) async {
            final mediaType = switch (result.type) {
              AppPickedMediaType.image => StoryMediaType.image,
              AppPickedMediaType.video => StoryMediaType.video,
            };
            final addResult = await provider.uploadStoryMedia(
              bytes: result.bytes,
              fileName: result.fileName,
              type: mediaType,
            );

            switch (addResult) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.contentAdded,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }

  void _showDeleteMediaDialog(
    BuildContext context,
    HomeProvider provider,
    StoryMediaModel media,
  ) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppConfirmDeleteDialog(
          title: l10n.deleteContent,
          message: l10n.deleteContentMessage,
          onConfirm: () async {
            final result = await provider.deleteStoryMedia(media);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.contentDeleted,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }
}

class _HomeStorySkeleton extends StatelessWidget {
  const _HomeStorySkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return AppSkeleton(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          final heightScale = (availableHeight / 520).clamp(0.72, 1.0);
          final sectionGap = responsive.value(AppSpacing.lg * heightScale);
          final descriptionHeight = responsive.value(
            220 * heightScale,
            minScale: 0.90,
            maxScale: 1.03,
          );

          return Column(
            children: [
              HomeContentBox(
                child: SizedBox(
                  height: descriptionHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.value(AppSpacing.md),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AppSkeletonLine(
                          widthFactor: 0.92,
                          height: 13,
                          alignment: Alignment.center,
                        ),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        const AppSkeletonLine(
                          widthFactor: 0.86,
                          height: 13,
                          alignment: Alignment.center,
                        ),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        const AppSkeletonLine(
                          widthFactor: 0.74,
                          height: 13,
                          alignment: Alignment.center,
                        ),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        const AppSkeletonLine(
                          widthFactor: 0.80,
                          height: 13,
                          alignment: Alignment.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: sectionGap),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.pagePadding,
                ),
                child: AppSkeletonBox(
                  height: responsive.value(34, minScale: 0.94, maxScale: 1.04),
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              SizedBox(height: sectionGap),
              Expanded(
                child: HomeContentBox(
                  expandHeight: true,
                  child: AppSkeletonBox(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              SizedBox(height: AppBottomNavBar.contentBottomPadding(context)),
            ],
          );
        },
      ),
    );
  }
}

class _HomeStoryGalleryHeader extends StatelessWidget {
  const _HomeStoryGalleryHeader();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SizedBox(
      height: responsive.value(34, minScale: 0.94, maxScale: 1.04),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: responsive.pagePadding),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: responsive.contentMaxWidth(420),
            ),
            child: ClipPath(
              clipper: const _GalleryDiagonalBandClipper(),
              child: CustomPaint(
                foregroundPainter: _GalleryDiagonalBandBorderPainter(
                  borderColor: theme.priceTagBorderColor,
                  highlightColor: AppColors.white.withValues(
                    alpha: isDark ? 0.10 : 0.18,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        theme.priceTagStartColor,
                        theme.priceTagEndColor,
                      ],
                    ),
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: responsive.value(AppSpacing.lg),
                      ),
                      child: Text(
                        context.l10n.corporateGallery,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.priceTagTextColor,
                          fontSize: responsive.text(12),
                          height: 1,
                          letterSpacing: 0.7,
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryDiagonalBandClipper extends CustomClipper<Path> {
  const _GalleryDiagonalBandClipper();

  @override
  Path getClip(Size size) {
    final inset = size.height * 0.32;

    return Path()
      ..moveTo(inset, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - inset, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _GalleryDiagonalBandClipper oldClipper) {
    return false;
  }
}

class _GalleryDiagonalBandBorderPainter extends CustomPainter {
  const _GalleryDiagonalBandBorderPainter({
    required this.borderColor,
    required this.highlightColor,
  });

  final Color borderColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = const _GalleryDiagonalBandClipper().getClip(size);

    canvas
      ..drawPath(
        path,
        Paint()
          ..color = borderColor.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawLine(
        Offset(size.height * 0.32 + 1, 1),
        Offset(size.width - 1, 1),
        Paint()
          ..color = highlightColor
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _GalleryDiagonalBandBorderPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}

class _HomeStoryDescription extends StatelessWidget {
  const _HomeStoryDescription({
    required this.content,
    required this.height,
    required this.isAdminMode,
  });

  final String? content;
  final double height;
  final bool isAdminMode;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final text = content?.trim().isNotEmpty == true
        ? content!.trim()
        : context.l10n.noStoryConfigured;

    return SizedBox(
      height: height,
      child: AppScrollbar(
        child: Center(
          child: SingleChildScrollView(
            primary: false,
            physics: const ClampingScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: responsive.value(AppSpacing.md),
            ),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: content == null ? colorScheme.primary : null,
                fontSize: responsive.text(isAdminMode ? 12 : 13),
                height: isAdminMode ? 1.02 : 1.10,
                fontVariations: AppTheme.medium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeStoryMediaActions extends StatelessWidget {
  const _HomeStoryMediaActions({
    required this.canReorder,
    required this.isReordering,
    required this.onAdd,
    required this.onReorder,
  });

  final bool canReorder;
  final bool isReordering;
  final VoidCallback onAdd;
  final VoidCallback onReorder;

  @override
  Widget build(BuildContext context) {
    if (!canReorder) {
      return _HomeSmallActionButton(
        label: context.l10n.add,
        icon: EvaIcons.plusCircleOutline,
        onTap: onAdd,
      );
    }

    final responsive = context.responsive;
    final gap = responsive.value(AppSpacing.sm);

    return LayoutBuilder(
      builder: (context, constraints) {
        final buttonWidth = responsive.buttonWidth(124);
        final hasRoomForRow =
            !constraints.hasBoundedWidth ||
            constraints.maxWidth >= buttonWidth * 2 + gap;
        final buttons = [
          _HomeSmallActionButton(
            label: context.l10n.add,
            icon: EvaIcons.plusCircleOutline,
            onTap: onAdd,
          ),
          _HomeSmallActionButton(
            label: context.l10n.order,
            icon: Icons.swap_vert_rounded,
            isLoading: isReordering,
            onTap: onReorder,
          ),
        ];

        if (hasRoomForRow) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: buttons,
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            buttons.first,
            SizedBox(height: gap),
            buttons.last,
          ],
        );
      },
    );
  }
}

class _HomeSmallActionButton extends StatelessWidget {
  const _HomeSmallActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return AppGlassButton(
      onPressed: isLoading ? null : onTap,
      width: 124,
      height: 36,
      borderRadius: 99,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              maxLines: 1,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurface,
                fontSize: responsive.text(14),
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            isLoading
                ? AppLoadingOverlay(
                    size: responsive.icon(18),
                    fullScreen: false,
                  )
                : Icon(
                    icon,
                    color: colorScheme.primary,
                    size: responsive.icon(21),
                  ),
          ],
        ),
      ),
    );
  }
}
