import 'dart:async';

import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/academy/academy_provider.dart';
import 'package:aove360/ui/academy/widgets/academy_recipe_edit_modal.dart';
import 'package:aove360/ui/academy/widgets/academy_recipes_list.dart';
import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/base/app_confirm_delete_dialog.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AcademyRecipesTab extends StatefulWidget {
  const AcademyRecipesTab({super.key, required this.isAdminMode});

  final bool isAdminMode;

  @override
  State<AcademyRecipesTab> createState() => _AcademyRecipesTabState();
}

class _AcademyRecipesTabState extends State<AcademyRecipesTab> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    _isInitialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(context.read<AcademyProvider>().loadRecipes());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AcademyProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    Widget refreshable(Widget child) {
      return RefreshIndicator(
        color: colorScheme.primary,
        onRefresh: provider.refreshSelectedTab,
        child: child,
      );
    }

    if (provider.isLoadingRecipes) {
      return refreshable(
        const AppAnimatedSwitcher(
          child: _RecipesSkeleton(
            key: ValueKey('recipes-loading'),
            itemCount: 2,
          ),
        ),
      );
    }

    if (provider.recipesError != null) {
      return refreshable(
        AppAnimatedSwitcher(
          child: ListView(
            key: const ValueKey('recipes-error'),
            primary: false,
            physics: const AlwaysScrollableScrollPhysics(
              parent: ClampingScrollPhysics(),
            ),
            padding: EdgeInsets.fromLTRB(
              responsive.pagePadding,
              responsive.value(AppSpacing.lg),
              responsive.pagePadding,
              AppBottomNavBar.contentBottomPadding(context),
            ),
            children: [
              Text(
                context.localizedErrorText(provider.recipesError!),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.error,
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(AppSpacing.md)),
              Center(
                child: _RecipesActionButton(
                  label: l10n.retry,
                  icon: EvaIcons.refreshOutline,
                  onTap: () =>
                      unawaited(provider.loadRecipes(forceRefresh: true)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return refreshable(
      AppAnimatedSwitcher(
        child: Column(
          key: ValueKey('recipes-content-${widget.isAdminMode}'),
          children: [
            if (widget.isAdminMode) ...[
              _RecipesActionButton(
                label: l10n.add,
                icon: EvaIcons.plusCircleOutline,
                onTap: () => _showCreateRecipeModal(context, provider),
              ),
              SizedBox(height: responsive.value(AppSpacing.sm)),
            ],
            Expanded(
              child: AcademyRecipesList(
                recipes: provider.recipes,
                actionsBuilder: widget.isAdminMode
                    ? (recipe) => AcademyRecipeActions(
                        onEdit: () =>
                            _showEditRecipeModal(context, provider, recipe),
                        onDelete: () =>
                            _showDeleteRecipeDialog(context, provider, recipe),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateRecipeModal(BuildContext context, AcademyProvider provider) {
    final l10n = context.l10n;

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AcademyRecipeEditModal(
          title: l10n.newRecipe,
          onConfirm: (data) async {
            final result = await provider.createRecipe(
              title: data.title,
              description: data.description,
              oilRecommendation: data.oilRecommendation,
              ingredients: data.ingredients,
              preparation: data.preparation,
              imageBytes: data.imageBytes!,
              imageFileName: data.imageFileName!,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.recipeCreated,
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

  void _showEditRecipeModal(
    BuildContext context,
    AcademyProvider provider,
    RecipeModel recipe,
  ) {
    final l10n = context.l10n;

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AcademyRecipeEditModal(
          title: l10n.editRecipe,
          recipe: recipe,
          onConfirm: (data) async {
            final result = await provider.updateRecipe(
              recipe: recipe,
              title: data.title,
              description: data.description,
              oilRecommendation: data.oilRecommendation,
              ingredients: data.ingredients,
              preparation: data.preparation,
              imageBytes: data.imageBytes,
              imageFileName: data.imageFileName,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.recipeUpdated,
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

  void _showDeleteRecipeDialog(
    BuildContext context,
    AcademyProvider provider,
    RecipeModel recipe,
  ) {
    final l10n = context.l10n;

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppConfirmDeleteDialog(
          title: l10n.deleteRecipe,
          message: l10n.deleteRecipeMessage,
          onConfirm: () async {
            final result = await provider.deleteRecipe(recipe);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.recipeDeleted,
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

class _RecipesSkeleton extends StatelessWidget {
  const _RecipesSkeleton({super.key, required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return AppSkeleton(
      child: ListView.separated(
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          responsive.pagePadding,
          responsive.value(AppSpacing.xs),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: itemCount,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.lg)),
        itemBuilder: (_, __) => const _RecipeCardSkeleton(),
      ),
    );
  }
}

class _RecipeCardSkeleton extends StatelessWidget {
  const _RecipeCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(430)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.primary.withValues(
                alpha: isDark ? 0.34 : 0.16,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(
                  alpha: isDark ? 0.34 : 0.11,
                ),
                blurRadius: 22,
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
                  height: responsive.value(214, minScale: 0.90, maxScale: 1.08),
                  child: Stack(
                    children: [
                      const Positioned.fill(child: AppSkeletonBox()),
                      Positioned(
                        left: responsive.value(AppSpacing.md),
                        right: responsive.value(AppSpacing.md),
                        bottom: responsive.value(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSkeletonBox(
                              width: responsive.value(152, minScale: 0.90),
                              height: responsive.value(24, minScale: 0.92),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            SizedBox(height: responsive.value(AppSpacing.sm)),
                            const AppSkeletonLine(
                              widthFactor: 0.72,
                              height: 24,
                            ),
                          ],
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
                        height: responsive.value(64, minScale: 0.94),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      SizedBox(height: responsive.value(AppSpacing.md)),
                      const AppSkeletonLine(widthFactor: 0.94, height: 12),
                      SizedBox(height: responsive.value(AppSpacing.xs)),
                      const AppSkeletonLine(widthFactor: 0.82, height: 12),
                      SizedBox(height: responsive.value(AppSpacing.lg)),
                      const AppSkeletonLine(widthFactor: 0.42, height: 14),
                      SizedBox(height: responsive.value(AppSpacing.sm)),
                      Wrap(
                        spacing: responsive.value(AppSpacing.xs),
                        runSpacing: responsive.value(AppSpacing.xs),
                        children: [
                          for (final width in const [78.0, 112.0, 92.0, 124.0])
                            AppSkeletonBox(
                              width: responsive.value(width, minScale: 0.92),
                              height: responsive.value(26, minScale: 0.92),
                              borderRadius: BorderRadius.circular(99),
                            ),
                        ],
                      ),
                      SizedBox(height: responsive.value(AppSpacing.lg)),
                      const AppSkeletonLine(widthFactor: 0.38, height: 14),
                      SizedBox(height: responsive.value(AppSpacing.sm)),
                      for (var index = 0; index < 3; index++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppSkeletonBox(
                              width: responsive.value(26, minScale: 0.94),
                              height: responsive.value(26, minScale: 0.94),
                              shape: BoxShape.circle,
                            ),
                            SizedBox(width: responsive.value(AppSpacing.sm)),
                            const Expanded(
                              child: AppSkeletonLine(
                                widthFactor: 0.92,
                                height: 12,
                              ),
                            ),
                          ],
                        ),
                        if (index != 2)
                          SizedBox(height: responsive.value(AppSpacing.sm)),
                      ],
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

class _RecipesActionButton extends StatelessWidget {
  const _RecipesActionButton({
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
