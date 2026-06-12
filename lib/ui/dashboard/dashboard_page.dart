import 'dart:async';

import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_order_detail_modal.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/dashboard/dashboard_provider.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_error.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_experiences_section.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_header.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_orders_section.dart';
import 'package:aove360/ui/main/app_main_shell_provider.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ScrollController _scrollController = ScrollController();
  bool _isInitialized = false;
  bool _wasActive = false;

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
      unawaited(context.read<DashboardProvider>().initialize());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DashboardProvider>();
    final preferencesProvider = context.watch<UserPreferencesProvider>();
    final shellProvider = context.watch<AppMainShellProvider>();
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final isActive = shellProvider.currentItem == AppNavItem.dashboard;

    if (isActive && !_wasActive && _isInitialized) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(
          context.read<DashboardProvider>().initialize(forceRefresh: true),
        );
      });
    }
    _wasActive = isActive;

    if (provider.isLoggingOut) {
      return const AppLoadingOverlay();
    }

    if (preferencesProvider.isLoading || provider.isInitialLoading) {
      return const _DashboardSkeleton();
    }

    return Column(
      children: [
        DashboardHeader(preferencesProvider: preferencesProvider),
        SizedBox(height: responsive.value(AppSpacing.md)),
        Expanded(
          child: RefreshIndicator(
            color: colorScheme.primary,
            onRefresh: provider.refresh,
            child: AppScrollbar(
              right: responsive.pagePadding * 0.35,
              bottom: AppBottomNavBar.contentBottomPadding(context),
              child: CustomScrollView(
                key: const PageStorageKey<String>('dashboard-scroll'),
                controller: _scrollController,
                primary: false,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                slivers: [
                  if (provider.error != null)
                    SliverToBoxAdapter(
                      child: DashboardError(message: provider.error!),
                    )
                  else ...[
                    SliverToBoxAdapter(
                      child: DashboardOrdersSection(
                        orders: provider.paginatedProductOrders,
                        totalCount: provider.productOrders.length,
                        currentPage: provider.productOrdersPage,
                        pageCount: provider.productOrdersPageCount,
                        markingOrderIds: provider.markingOrderIds,
                        onOrderTap: (orderId) =>
                            _showOrderDetail(context, orderId),
                        onPageChanged: provider.setProductOrdersPage,
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: DashboardExperiencesSection(
                        reservations: provider.paginatedReservedExperiences,
                        totalCount: provider.reservedExperiences.length,
                        currentPage: provider.reservedExperiencesPage,
                        pageCount: provider.reservedExperiencesPageCount,
                        onReservationTap: (reservationId) =>
                            _showOrderDetail(context, reservationId),
                        onPageChanged: provider.setReservedExperiencesPage,
                      ),
                    ),
                  ],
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
    final provider = context.read<DashboardProvider>();

    showAppOrderDetailModal(
      context: context,
      detailFuture: provider.loadOrderDetail(orderId),
    );
  }
}

class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return AppSkeleton(
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.pagePadding,
              responsive.value(AppSpacing.xs),
              responsive.pagePadding,
              0,
            ),
            child: Row(
              children: [
                const Expanded(
                  child: AppSkeletonLine(widthFactor: 0.42, height: 26),
                ),
                SizedBox(width: responsive.value(AppSpacing.sm)),
                AppSkeletonBox(
                  width: responsive.value(48, minScale: 0.94),
                  height: responsive.value(48, minScale: 0.94),
                  shape: BoxShape.circle,
                ),
              ],
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Expanded(
            child: AppScrollbar(
              right: responsive.pagePadding * 0.35,
              bottom: AppBottomNavBar.contentBottomPadding(context),
              child: CustomScrollView(
                primary: false,
                physics: const AlwaysScrollableScrollPhysics(
                  parent: ClampingScrollPhysics(),
                ),
                slivers: [
                  const SliverToBoxAdapter(
                    child: _DashboardSectionSkeleton(itemCount: 2),
                  ),
                  const SliverToBoxAdapter(
                    child: _DashboardSectionSkeleton(itemCount: 2),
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

class _DashboardSectionSkeleton extends StatelessWidget {
  const _DashboardSectionSkeleton({required this.itemCount});

  final int itemCount;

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
                  const Expanded(
                    child: AppSkeletonLine(widthFactor: 0.68, height: 16),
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
          for (var index = 0; index < itemCount; index++) ...[
            const _DashboardCardSkeleton(),
            if (index != itemCount - 1)
              SizedBox(height: responsive.value(AppSpacing.xs)),
          ],
        ],
      ),
    );
  }
}

class _DashboardCardSkeleton extends StatelessWidget {
  const _DashboardCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.16)),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: responsive.value(4, minScale: 0.94),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.52),
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(8),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: responsive.value(5, minScale: 0.94),
                      runSpacing: responsive.value(4, minScale: 0.94),
                      children: [
                        for (final width in const [92.0, 84.0, 104.0])
                          AppSkeletonBox(
                            width: responsive.value(width, minScale: 0.92),
                            height: responsive.value(22, minScale: 0.94),
                            borderRadius: BorderRadius.circular(99),
                          ),
                      ],
                    ),
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    const AppSkeletonLine(widthFactor: 0.58, height: 14),
                    SizedBox(height: responsive.value(5, minScale: 0.90)),
                    const AppSkeletonLine(widthFactor: 0.78, height: 11),
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    Row(
                      children: [
                        const Expanded(
                          child: AppSkeletonLine(widthFactor: 0.34, height: 15),
                        ),
                        AppSkeletonBox(
                          width: responsive.value(112, minScale: 0.88),
                          height: responsive.value(36, minScale: 0.94),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
