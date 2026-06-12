import 'dart:async';

import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/base/app_confirm_delete_dialog.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:aove360/ui/home/widgets/home_award_edit_modal.dart';
import 'package:aove360/ui/home/widgets/home_awards_list.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeAwardsTab extends StatefulWidget {
  const HomeAwardsTab({super.key, required this.isAdminMode});

  final bool isAdminMode;

  @override
  State<HomeAwardsTab> createState() => _HomeAwardsTabState();
}

class _HomeAwardsTabState extends State<HomeAwardsTab> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    _isInitialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(context.read<HomeProvider>().loadAwards());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    if (provider.isLoadingAwards) {
      return const AppAnimatedSwitcher(
        child: _AwardsSkeleton(key: ValueKey('awards-loading')),
      );
    }

    if (provider.awardsError != null) {
      return AppAnimatedSwitcher(
        child: Padding(
          key: const ValueKey('awards-error'),
          padding: EdgeInsets.only(top: responsive.value(AppSpacing.lg)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.localizedErrorText(provider.awardsError!),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.error,
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(AppSpacing.md)),
              _AwardsActionButton(
                label: l10n.retry,
                icon: EvaIcons.refreshOutline,
                onTap: () => unawaited(provider.loadAwards(forceRefresh: true)),
              ),
            ],
          ),
        ),
      );
    }

    return AppAnimatedSwitcher(
      child: Column(
        key: ValueKey('awards-content-${widget.isAdminMode}'),
        children: [
          if (widget.isAdminMode) ...[
            _AwardsActionButton(
              label: l10n.add,
              icon: EvaIcons.plusCircleOutline,
              onTap: () => _showCreateAwardModal(context, provider),
            ),
            SizedBox(height: responsive.value(AppSpacing.sm)),
          ],
          Expanded(
            child: HomeAwardsList(
              awards: provider.awards,
              actionsBuilder: widget.isAdminMode
                  ? (award) => HomeAwardActions(
                      onEdit: () =>
                          _showEditAwardModal(context, provider, award),
                      onDelete: () =>
                          _showDeleteAwardDialog(context, provider, award),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  void _showCreateAwardModal(BuildContext context, HomeProvider provider) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => HomeAwardEditModal(
          title: l10n.newAward,
          onConfirm: (data) async {
            final result = await provider.createAward(
              title: data.title,
              description: data.description,
              year: data.year,
              awardImageBytes: data.awardImageBytes!,
              awardImageFileName: data.awardImageFileName!,
              productImageBytes: data.productImageBytes!,
              productImageFileName: data.productImageFileName!,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.awardCreated,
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

  void _showEditAwardModal(
    BuildContext context,
    HomeProvider provider,
    AwardModel award,
  ) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => HomeAwardEditModal(
          title: l10n.editAward,
          award: award,
          onConfirm: (data) async {
            final result = await provider.updateAward(
              award: award,
              title: data.title,
              description: data.description,
              year: data.year,
              awardImageBytes: data.awardImageBytes,
              awardImageFileName: data.awardImageFileName,
              productImageBytes: data.productImageBytes,
              productImageFileName: data.productImageFileName,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.awardUpdated,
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

  void _showDeleteAwardDialog(
    BuildContext context,
    HomeProvider provider,
    AwardModel award,
  ) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppConfirmDeleteDialog(
          title: l10n.deleteAward,
          message: l10n.deleteAwardMessage,
          onConfirm: () async {
            final result = await provider.deleteAward(award);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.awardDeleted,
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

class _AwardsSkeleton extends StatelessWidget {
  const _AwardsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return AppSkeleton(
      child: ListView.separated(
        primary: false,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(
          top: responsive.value(AppSpacing.xs),
          bottom: AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: 2,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.md)),
        itemBuilder: (_, __) => const _AwardCardSkeleton(),
      ),
    );
  }
}

class _AwardCardSkeleton extends StatelessWidget {
  const _AwardCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.xs),
        responsive.pagePadding,
        0,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(430),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: colorScheme.primary.withValues(
                  alpha: isDark ? 0.30 : 0.16,
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(
                    alpha: isDark ? 0.32 : 0.10,
                  ),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: responsive.value(
                      214,
                      minScale: 0.88,
                      maxScale: 1.06,
                    ),
                    child: Stack(
                      children: [
                        const Positioned.fill(child: AppSkeletonBox()),
                        Positioned(
                          left: responsive.value(30, minScale: 0.86),
                          bottom: responsive.value(32, minScale: 0.86),
                          child: AppSkeletonBox(
                            width: responsive.value(118, minScale: 0.82),
                            height: responsive.value(118, minScale: 0.82),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Positioned(
                          right: responsive.value(26, minScale: 0.82),
                          bottom: responsive.value(18, minScale: 0.86),
                          child: AppSkeletonBox(
                            width: responsive.value(154, minScale: 0.82),
                            height: responsive.value(154, minScale: 0.82),
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      responsive.value(AppSpacing.lg),
                      responsive.value(AppSpacing.md),
                      responsive.value(AppSpacing.lg),
                      responsive.value(AppSpacing.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(
                          width: responsive.value(72, minScale: 0.90),
                          height: responsive.value(25, minScale: 0.90),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        const AppSkeletonLine(widthFactor: 0.82, height: 20),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        AppSkeletonBox(
                          width: responsive.value(58, minScale: 0.90),
                          height: responsive.value(2, minScale: 0.90),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        SizedBox(height: responsive.value(AppSpacing.sm)),
                        const AppSkeletonLine(widthFactor: 0.94, height: 12),
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                        const AppSkeletonLine(widthFactor: 0.76, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AwardsActionButton extends StatelessWidget {
  const _AwardsActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return AppGlassButton(
      onPressed: onTap,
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
            Icon(icon, color: colorScheme.primary, size: responsive.icon(21)),
          ],
        ),
      ),
    );
  }
}
