import 'dart:async';

import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_confirm_delete_dialog.dart';
import 'package:aove360/ui/base/app_empty_state.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/shop/widgets/shop_action_button.dart';
import 'package:aove360/ui/shop/widgets/shop_experience_booking_modal.dart';
import 'package:aove360/ui/shop/widgets/shop_experience_cart_button.dart';
import 'package:aove360/ui/shop/widgets/shop_experience_card.dart';
import 'package:aove360/ui/shop/widgets/shop_experience_edit_modal.dart';
import 'package:aove360/ui/shop/widgets/shop_experience_filter.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:provider/provider.dart';

class ShopExperiencesTab extends StatefulWidget {
  const ShopExperiencesTab({super.key, required this.isAdminMode});

  final bool isAdminMode;

  @override
  State<ShopExperiencesTab> createState() => _ShopExperiencesTabState();
}

class _ShopExperiencesTabState extends State<ShopExperiencesTab> {
  final ScrollController _scrollController = ScrollController();
  String? _lastSelectedExperienceId;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final l10n = context.l10n;
    _resetScrollIfExperienceChanged(provider.selectedExperienceId);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            responsive.pagePadding,
            0,
            responsive.pagePadding,
            responsive.value(AppSpacing.sm),
          ),
          child: Row(
            children: [
              Expanded(child: ShopExperienceFilter(provider: provider)),
              SizedBox(width: responsive.value(AppSpacing.sm)),
              if (widget.isAdminMode)
                ShopActionButton(
                  label: l10n.add,
                  icon: EvaIcons.plusCircleOutline,
                  onTap: () => _showCreateExperienceModal(context, provider),
                )
              else
                ShopExperienceCartButton(provider: provider),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: Theme.of(context).colorScheme.primary,
            onRefresh: provider.refresh,
            child: _ExperiencesContent(
              experiences: provider.filteredExperiences,
              isLoading: provider.isLoadingExperiences,
              error: provider.experiencesError,
              scrollController: _scrollController,
              onRetry: () =>
                  unawaited(provider.loadExperiences(forceRefresh: true)),
              itemBuilder: (experience) => ShopExperienceCard(
                experience: experience,
                showDates: widget.isAdminMode,
                trailing: widget.isAdminMode
                    ? _AdminExperienceActions(experience: experience)
                    : _BookExperienceButton(experience: experience),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _resetScrollIfExperienceChanged(String? selectedExperienceId) {
    if (_lastSelectedExperienceId == selectedExperienceId) return;

    _lastSelectedExperienceId = selectedExperienceId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.jumpTo(0);
    });
  }

  void _showCreateExperienceModal(BuildContext context, ShopProvider provider) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ShopExperienceEditModal(
          title: l10n.newExperience,
          onConfirm: (data) async {
            final result = await provider.createExperience(
              name: data.name,
              description: data.description,
              location: data.location,
              durationMinutes: data.durationMinutes,
              price: data.price,
              minPeople: data.minPeople,
              maxPeople: data.maxPeople,
              images: data.newImages,
              dates: data.dates,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.experienceCreated,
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

class _ExperiencesContent extends StatelessWidget {
  const _ExperiencesContent({
    required this.experiences,
    required this.isLoading,
    required this.error,
    required this.scrollController,
    required this.onRetry,
    required this.itemBuilder,
  });

  final List<ExperienceModel> experiences;
  final bool isLoading;
  final String? error;
  final ScrollController scrollController;
  final VoidCallback onRetry;
  final Widget Function(ExperienceModel experience) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    if (isLoading) {
      return _ExperiencesSkeletonList(scrollController: scrollController);
    }

    if (error != null) {
      return ListView(
        key: const PageStorageKey<String>('shop-experiences-error-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          responsive.pagePadding,
          responsive.value(AppSpacing.xl),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        children: [
          Text(
            context.localizedErrorText(error!),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Center(
            child: ShopActionButton(
              label: l10n.retry,
              icon: EvaIcons.refreshOutline,
              onTap: onRetry,
            ),
          ),
        ],
      );
    }

    if (experiences.isEmpty) {
      return ListView(
        key: const PageStorageKey<String>('shop-experiences-empty-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.only(
          bottom: AppBottomNavBar.contentBottomPadding(context),
        ),
        children: [
          SizedBox(height: responsive.value(72)),
          AppEmptyState(
            icon: MdiIcons.leaf,
            title: l10n.emptyExperiencesTitle,
            message: l10n.emptyExperiencesAdminMessage,
          ),
        ],
      );
    }

    return AppScrollbar(
      right: 5,
      child: ListView.separated(
        key: const PageStorageKey<String>('shop-experiences-list-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          responsive.value(AppSpacing.xs),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: experiences.length,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.md)),
        itemBuilder: (context, index) => itemBuilder(experiences[index]),
      ),
    );
  }
}

class _ExperiencesSkeletonList extends StatelessWidget {
  const _ExperiencesSkeletonList({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return AppSkeleton(
      child: ListView.separated(
        key: const PageStorageKey<String>('shop-experiences-loading-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          responsive.value(AppSpacing.xs),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: 2,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.md)),
        itemBuilder: (_, __) => const _ExperienceCardSkeleton(),
      ),
    );
  }
}

class _ExperienceCardSkeleton extends StatelessWidget {
  const _ExperienceCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.sm),
        responsive.value(AppSpacing.xs),
        responsive.value(AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSkeletonLine(
            widthFactor: 0.58,
            height: 20,
            alignment: Alignment.center,
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          AppSkeletonBox(
            height: responsive.contentMaxWidth(361) * 9 / 16,
            borderRadius: BorderRadius.circular(8),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          const AppSkeletonLine(
            widthFactor: 0.94,
            height: 12,
            alignment: Alignment.center,
          ),
          SizedBox(height: responsive.value(AppSpacing.xs)),
          const AppSkeletonLine(
            widthFactor: 0.76,
            height: 12,
            alignment: Alignment.center,
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Align(
            alignment: Alignment.center,
            child: AppSkeletonBox(
              width: responsive.contentMaxWidth(230),
              height: responsive.value(38, minScale: 0.94),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: responsive.value(AppSpacing.xs),
            runSpacing: responsive.value(AppSpacing.xs),
            children: [
              for (final width in const [112.0, 128.0, 144.0])
                AppSkeletonBox(
                  width: responsive.value(width, minScale: 0.84),
                  height: responsive.value(30, minScale: 0.92),
                  borderRadius: BorderRadius.circular(99),
                ),
            ],
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Align(
            alignment: Alignment.center,
            child: AppSkeletonBox(
              width: responsive.buttonWidth(116),
              height: responsive.value(38, minScale: 0.94),
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookExperienceButton extends StatelessWidget {
  const _BookExperienceButton({required this.experience});

  final ExperienceModel experience;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final l10n = context.l10n;
    final hasReservableDates = provider.hasReservableExperienceDates(
      experience,
    );

    return ShopActionButton(
      label: hasReservableDates ? l10n.book : l10n.noDates,
      icon: hasReservableDates
          ? EvaIcons.shoppingCartOutline
          : EvaIcons.closeCircleOutline,
      isLoading: provider.isAddingToCart,
      onTap: provider.isAddingToCart || !hasReservableDates
          ? null
          : () => _showBookingModal(context),
    );
  }

  void _showBookingModal(BuildContext context) {
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<ShopProvider>(),
          child: ShopExperienceBookingModal(experience: experience),
        ),
      ),
    );
  }
}

class _AdminExperienceActions extends StatelessWidget {
  const _AdminExperienceActions({required this.experience});

  final ExperienceModel experience;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final provider = context.read<ShopProvider>();
    final l10n = context.l10n;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlassCircleButton(
          semanticLabel: l10n.editExperience,
          onTap: () => _showEditExperienceModal(context, provider),
          size: 44,
          showShadow: false,
          child: Icon(EvaIcons.edit2Outline, size: responsive.icon(22)),
        ),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        AppGlassCircleButton(
          semanticLabel: l10n.deleteExperience,
          onTap: () => _showDeleteExperienceDialog(context, provider),
          size: 44,
          showShadow: false,
          child: Icon(Icons.delete_outline_rounded, size: responsive.icon(23)),
        ),
      ],
    );
  }

  void _showEditExperienceModal(BuildContext context, ShopProvider provider) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ShopExperienceEditModal(
          title: l10n.editExperience,
          experience: experience,
          onConfirm: (data) async {
            final result = await provider.updateExperience(
              experience: experience,
              name: data.name,
              description: data.description,
              location: data.location,
              durationMinutes: data.durationMinutes,
              price: data.price,
              minPeople: data.minPeople,
              maxPeople: data.maxPeople,
              retainedMediaIds: data.retainedMediaIds,
              newImages: data.newImages,
              dates: data.dates,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.experienceUpdated,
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

  void _showDeleteExperienceDialog(
    BuildContext context,
    ShopProvider provider,
  ) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppConfirmDeleteDialog(
          title: l10n.deleteExperience,
          message: l10n.deleteExperienceMessage,
          onConfirm: () async {
            final result = await provider.deleteExperience(experience);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.experienceDeleted,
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
