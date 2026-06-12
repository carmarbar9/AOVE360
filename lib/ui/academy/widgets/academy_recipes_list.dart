import 'dart:async';

import 'package:aove360/data/models/entities/recipe_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_empty_state.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AcademyRecipeActions {
  const AcademyRecipeActions({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;
}

class AcademyRecipesList extends StatefulWidget {
  const AcademyRecipesList({
    super.key,
    required this.recipes,
    this.actionsBuilder,
  });

  final List<RecipeModel> recipes;
  final AcademyRecipeActions Function(RecipeModel recipe)? actionsBuilder;

  @override
  State<AcademyRecipesList> createState() => _AcademyRecipesListState();
}

class _AcademyRecipesListState extends State<AcademyRecipesList> {
  static const Duration _recipeMotionDuration = Duration(milliseconds: 280);

  late List<RecipeModel> _visibleRecipes;
  final Set<String> _removingRecipeIds = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _visibleRecipes = widget.recipes;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AcademyRecipesList oldWidget) {
    super.didUpdateWidget(oldWidget);

    final incomingById = {
      for (final recipe in widget.recipes) recipe.id: recipe,
    };
    final incomingIds = incomingById.keys.toSet();
    final visibleIds = _visibleRecipes.map((recipe) => recipe.id).toSet();
    final removedIds = visibleIds
        .where((id) => !incomingIds.contains(id))
        .where((id) => !_removingRecipeIds.contains(id))
        .toList(growable: false);

    _removingRecipeIds.removeWhere(incomingIds.contains);
    _removingRecipeIds.addAll(removedIds);

    final nextVisibleRecipes = <RecipeModel>[];
    for (final recipe in _visibleRecipes) {
      final updatedRecipe = incomingById[recipe.id];
      if (updatedRecipe != null) {
        nextVisibleRecipes.add(updatedRecipe);
        continue;
      }

      if (_removingRecipeIds.contains(recipe.id)) {
        nextVisibleRecipes.add(recipe);
      }
    }

    final nextVisibleIds = nextVisibleRecipes
        .map((recipe) => recipe.id)
        .toSet();
    for (var index = 0; index < widget.recipes.length; index++) {
      final recipe = widget.recipes[index];
      if (nextVisibleIds.contains(recipe.id)) continue;

      nextVisibleRecipes.insert(
        index.clamp(0, nextVisibleRecipes.length),
        recipe,
      );
      nextVisibleIds.add(recipe.id);
    }

    _visibleRecipes = nextVisibleRecipes;

    for (final id in removedIds) {
      unawaited(_removeRecipeAfterAnimation(id));
    }
  }

  Future<void> _removeRecipeAfterAnimation(String id) async {
    await Future<void>.delayed(_recipeMotionDuration);
    if (!mounted) return;
    if (widget.recipes.any((recipe) => recipe.id == id)) return;

    setState(() {
      _removingRecipeIds.remove(id);
      _visibleRecipes = _visibleRecipes
          .where((recipe) => recipe.id != id)
          .toList(growable: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final l10n = context.l10n;

    if (widget.recipes.isEmpty && _visibleRecipes.isEmpty) {
      return ListView(
        key: const PageStorageKey<String>('academy-recipes-empty-scroll'),
        controller: _scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          responsive.pagePadding,
          responsive.value(72),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        children: [
          AppEmptyState(
            icon: Icons.restaurant_menu_outlined,
            title: l10n.emptyRecipesTitle,
            message: widget.actionsBuilder != null
                ? l10n.emptyRecipesAdminMessage
                : l10n.emptyRecipesClientMessage,
            compact: true,
          ),
        ],
      );
    }

    return AppScrollbar(
      right: 5,
      child: ListView.separated(
        key: const PageStorageKey<String>('academy-recipes-list-scroll'),
        controller: _scrollController,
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
        itemCount: _visibleRecipes.length,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.lg)),
        itemBuilder: (context, index) {
          final recipe = _visibleRecipes[index];
          final isRemoving = _removingRecipeIds.contains(recipe.id);

          return _RecipeMotion(
            key: ValueKey(recipe.id),
            isRemoving: isRemoving,
            child: _RecipeSection(
              recipe: recipe,
              actions: isRemoving ? null : widget.actionsBuilder?.call(recipe),
            ),
          );
        },
      ),
    );
  }
}

class _RecipeMotion extends StatelessWidget {
  const _RecipeMotion({
    super.key,
    required this.isRemoving,
    required this.child,
  });

  final bool isRemoving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isRemoving) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: _AcademyRecipesListState._recipeMotionDuration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return ClipRect(
          child: Align(
            heightFactor: value,
            child: Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - value)),
                child: Transform.scale(
                  scale: 0.985 + value * 0.015,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _RecipeSection extends StatelessWidget {
  const _RecipeSection({required this.recipe, required this.actions});

  final RecipeModel recipe;
  final AcademyRecipeActions? actions;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(430)),
        child: _RecipeCard(recipe: recipe, actions: actions),
      ),
    );
  }
}

class _RecipeCard extends StatelessWidget {
  const _RecipeCard({required this.recipe, required this.actions});

  final RecipeModel recipe;
  final AcademyRecipeActions? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(8);
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final ingredients = _splitRecipeLines(
      recipe.localizedIngredients(isEnglish),
    );
    final steps = _splitRecipeSteps(recipe.localizedPreparation(isEnglish));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.34 : 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.34 : 0.11),
            blurRadius: 22,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RecipeHero(
              recipe: recipe,
              actions: actions,
              ingredientCount: ingredients.length,
              stepCount: steps.length,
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
                  _RecipeOilPairing(
                    oilRecommendation: recipe.localizedOilRecommendation(
                      isEnglish,
                    ),
                  ),
                  SizedBox(height: responsive.value(AppSpacing.md)),
                  Text(
                    recipe.localizedDescription(isEnglish).trim(),
                    textAlign: TextAlign.left,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.78),
                      fontSize: responsive.text(13),
                      height: 1.20,
                      fontVariations: AppTheme.expandedRegular,
                    ),
                  ),
                  SizedBox(height: responsive.value(AppSpacing.lg)),
                  _RecipeSectionTitle(
                    icon: Icons.format_list_bulleted_rounded,
                    title: context.l10n.ingredients,
                  ),
                  SizedBox(height: responsive.value(AppSpacing.sm)),
                  _RecipeIngredientWrap(ingredients: ingredients),
                  SizedBox(height: responsive.value(AppSpacing.lg)),
                  _RecipeSectionTitle(
                    icon: Icons.format_list_numbered_rounded,
                    title: context.l10n.preparation,
                  ),
                  SizedBox(height: responsive.value(AppSpacing.sm)),
                  _RecipeStepsList(steps: steps),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeHero extends StatelessWidget {
  const _RecipeHero({
    required this.recipe,
    required this.actions,
    required this.ingredientCount,
    required this.stepCount,
  });

  final RecipeModel recipe;
  final AcademyRecipeActions? actions;
  final int ingredientCount;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final imageHeight = responsive.value(214, minScale: 0.90, maxScale: 1.08);

    return SizedBox(
      height: imageHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AppCachedImage(
            url: recipe.imageUrl,
            fit: BoxFit.cover,
            errorIconSize: responsive.icon(34),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.black.withValues(alpha: 0.08),
                  AppColors.black.withValues(alpha: 0.16),
                  AppColors.black.withValues(alpha: 0.72),
                ],
                stops: const [0.0, 0.42, 1.0],
              ),
            ),
          ),
          if (actions != null)
            Positioned(
              top: responsive.value(AppSpacing.sm),
              right: responsive.value(AppSpacing.sm),
              child: _RecipeActionsRow(actions: actions!),
            ),
          Positioned(
            left: responsive.value(AppSpacing.md),
            right: responsive.value(AppSpacing.md),
            bottom: responsive.value(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _RecipeHeroLabel(
                  ingredientCount: ingredientCount,
                  stepCount: stepCount,
                ),
                SizedBox(height: responsive.value(AppSpacing.sm)),
                Text(
                  recipe.localizedTitle(
                    context.watch<UserPreferencesProvider>().isEnglish,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: AppColors.white,
                    fontSize: responsive.text(24),
                    height: 1.04,
                    fontVariations: AppTheme.medium,
                    shadows: [
                      Shadow(
                        color: colorScheme.shadow.withValues(alpha: 0.48),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeHeroLabel extends StatelessWidget {
  const _RecipeHeroLabel({
    required this.ingredientCount,
    required this.stepCount,
  });

  final int ingredientCount;
  final int stepCount;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.90),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.sm),
          vertical: responsive.value(5, minScale: 0.92),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.restaurant_menu_rounded,
              color: AppColors.primary,
              size: responsive.icon(15),
            ),
            SizedBox(width: responsive.value(5)),
            Text(
              context.l10n.ingredientStepCount(ingredientCount, stepCount),
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.black.withValues(alpha: 0.82),
                fontSize: responsive.text(10.5),
                height: 1,
                fontVariations: AppTheme.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeOilPairing extends StatelessWidget {
  const _RecipeOilPairing({required this.oilRecommendation});

  final String oilRecommendation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: isDark ? 0.20 : 0.10),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.32 : 0.18),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.water_drop_outlined,
              color: colorScheme.primary,
              size: responsive.icon(22),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.oilPairing,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontSize: responsive.text(11),
                      height: 1,
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  SizedBox(height: responsive.value(4)),
                  Text(
                    oilRecommendation.trim(),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colorScheme.onSurface,
                      fontSize: responsive.text(15),
                      height: 1.08,
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecipeSectionTitle extends StatelessWidget {
  const _RecipeSectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, color: colorScheme.primary, size: responsive.icon(18)),
        SizedBox(width: responsive.value(AppSpacing.xs)),
        Text(
          title.toUpperCase(),
          style: theme.textTheme.labelLarge?.copyWith(
            color: colorScheme.onSurface,
            fontSize: responsive.text(12),
            height: 1,
            fontVariations: AppTheme.medium,
          ),
        ),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        Expanded(
          child: Divider(
            height: 1,
            color: colorScheme.primary.withValues(alpha: 0.18),
          ),
        ),
      ],
    );
  }
}

class _RecipeIngredientWrap extends StatelessWidget {
  const _RecipeIngredientWrap({required this.ingredients});

  final List<String> ingredients;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Wrap(
      spacing: responsive.value(AppSpacing.xs),
      runSpacing: responsive.value(AppSpacing.xs),
      children: [
        for (final ingredient in ingredients)
          _RecipeIngredientChip(label: ingredient),
      ],
    );
  }
}

class _RecipeIngredientChip extends StatelessWidget {
  const _RecipeIngredientChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: isDark ? 0.18 : 0.38),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.12),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.sm),
          vertical: responsive.value(5, minScale: 0.92),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.82),
            fontSize: responsive.text(11),
            height: 1,
            fontVariations: AppTheme.expandedRegular,
          ),
        ),
      ),
    );
  }
}

class _RecipeStepsList extends StatelessWidget {
  const _RecipeStepsList({required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Column(
      children: [
        for (var index = 0; index < steps.length; index++) ...[
          _RecipeStep(number: index + 1, text: steps[index]),
          if (index != steps.length - 1)
            SizedBox(height: responsive.value(AppSpacing.sm)),
        ],
      ],
    );
  }
}

class _RecipeStep extends StatelessWidget {
  const _RecipeStep({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox.square(
          dimension: responsive.value(26, minScale: 0.94, maxScale: 1.04),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.white,
                  fontSize: responsive.text(11),
                  height: 1,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: responsive.value(2, minScale: 0.90)),
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.78),
                fontSize: responsive.text(12),
                height: 1.20,
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RecipeActionsRow extends StatelessWidget {
  const _RecipeActionsRow({required this.actions});

  final AcademyRecipeActions actions;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlassCircleButton(
          semanticLabel: context.l10n.editRecipe,
          onTap: actions.onEdit,
          size: 42,
          showShadow: false,
          child: Icon(EvaIcons.edit2Outline, size: responsive.icon(21)),
        ),
        SizedBox(width: responsive.value(AppSpacing.xs)),
        AppGlassCircleButton(
          semanticLabel: context.l10n.deleteRecipe,
          onTap: actions.onDelete,
          size: 42,
          showShadow: false,
          child: Icon(Icons.delete_outline_rounded, size: responsive.icon(22)),
        ),
      ],
    );
  }
}

List<String> _splitRecipeLines(String value) {
  return value
      .split(RegExp(r'(?:\r?\n|[,;])+'))
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);
}

List<String> _splitRecipeSteps(String value) {
  return value
      .split(RegExp(r'\r?\n+'))
      .map((line) => line.replaceFirst(RegExp(r'^\d+[\.\)]\s*'), '').trim())
      .where((line) => line.isNotEmpty)
      .toList(growable: false);
}
