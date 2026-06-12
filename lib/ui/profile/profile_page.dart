import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_order_detail_modal.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:aove360/ui/profile/widgets/profile_header.dart';
import 'package:aove360/ui/profile/widgets/profile_history_section.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ScrollController _scrollController = ScrollController();
  bool _isInitialized = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    _isInitialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(
        context.read<ProfileProvider>().initialize(
          context.read<SessionProvider>(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileProvider>();
    final preferencesProvider = context.watch<UserPreferencesProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    if (provider.isLoggingOut) {
      return const AppLoadingOverlay();
    }

    if (provider.isLoading || preferencesProvider.isLoading) {
      return const _ProfileSkeleton();
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(responsive.pagePadding),
          child: Text(
            context.localizedErrorText(provider.error!),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        ProfileHeader(
          email: provider.email,
          points: provider.points,
          availableDiscountBonuses: provider.availableDiscountBonuses,
          preferencesProvider: preferencesProvider,
        ),
        SizedBox(height: responsive.value(AppSpacing.md)),
        Expanded(
          child: RefreshIndicator(
            color: colorScheme.primary,
            onRefresh: provider.refresh,
            child: AppScrollbar(
              right: responsive.pagePadding * 0.35,
              top: 0,
              bottom: AppBottomNavBar.contentBottomPadding(context),
              child: CustomScrollView(
                key: const PageStorageKey<String>('profile-scroll'),
                controller: _scrollController,
                primary: false,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                slivers: [
                  SliverToBoxAdapter(
                    child: ProfileHistorySection(
                      title: l10n.ordersCompletedTitle,
                      emptyText: l10n.emptyPurchasedProductsText,
                      isExperienceSection: false,
                      items: provider.purchasedProducts,
                      onOrderTap: (orderId) =>
                          _showOrderDetail(context, orderId),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: ProfileHistorySection(
                      title: l10n.reservedExperiencesTitle,
                      emptyText: l10n.emptyReservedExperiencesText,
                      isExperienceSection: true,
                      items: provider.reservedExperiences,
                      onOrderTap: (orderId) =>
                          _showOrderDetail(context, orderId),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: AppBottomNavBar.contentBottomPadding(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showOrderDetail(BuildContext context, String orderId) {
    final provider = context.read<ProfileProvider>();

    showAppOrderDetailModal(
      context: context,
      detailFuture: provider.loadOrderDetail(orderId),
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return AppSkeleton(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.pagePadding,
              responsive.value(AppSpacing.sm),
              responsive.pagePadding,
              0,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.14),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
                child: Column(
                  children: [
                    AppSkeletonBox(
                      width: responsive.value(58, minScale: 0.94),
                      height: responsive.value(58, minScale: 0.94),
                      shape: BoxShape.circle,
                    ),
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    const AppSkeletonLine(
                      widthFactor: 0.58,
                      height: 14,
                      alignment: Alignment.center,
                    ),
                    SizedBox(height: responsive.value(AppSpacing.md)),
                    Row(
                      children: [
                        Expanded(
                          child: AppSkeletonBox(
                            height: responsive.value(48, minScale: 0.94),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        SizedBox(width: responsive.value(AppSpacing.sm)),
                        Expanded(
                          child: AppSkeletonBox(
                            height: responsive.value(48, minScale: 0.94),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Expanded(
            child: AppScrollbar(
              right: responsive.pagePadding * 0.35,
              top: 0,
              bottom: AppBottomNavBar.contentBottomPadding(context),
              child: CustomScrollView(
                primary: false,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                slivers: [
                  const SliverToBoxAdapter(
                    child: _ProfileHistorySectionSkeleton(isExperience: false),
                  ),
                  const SliverToBoxAdapter(
                    child: _ProfileHistorySectionSkeleton(isExperience: true),
                  ),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: AppBottomNavBar.contentBottomPadding(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileHistorySectionSkeleton extends StatelessWidget {
  const _ProfileHistorySectionSkeleton({required this.isExperience});

  final bool isExperience;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        0,
        responsive.pagePadding,
        responsive.value(AppSpacing.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.primary.withValues(alpha: 0.16),
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.xs)),
              child: Row(
                children: [
                  AppSkeletonBox(
                    width: responsive.value(34, minScale: 0.94),
                    height: responsive.value(34, minScale: 0.94),
                    shape: BoxShape.circle,
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: AppSkeletonLine(
                      widthFactor: isExperience ? 0.78 : 0.64,
                      height: 16,
                    ),
                  ),
                  AppSkeletonBox(
                    width: responsive.value(34, minScale: 0.94),
                    height: responsive.value(24, minScale: 0.94),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          for (var index = 0; index < 2; index++) ...[
            AppSkeletonBox(
              height: responsive.value(112, minScale: 0.92),
              borderRadius: BorderRadius.circular(8),
            ),
            if (index != 1) SizedBox(height: responsive.value(AppSpacing.xs)),
          ],
        ],
      ),
    );
  }
}
