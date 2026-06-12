import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_empty_state.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_order_card.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_pagination_controls.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_section_header.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class DashboardOrdersSection extends StatelessWidget {
  const DashboardOrdersSection({
    super.key,
    required this.orders,
    required this.totalCount,
    required this.currentPage,
    required this.pageCount,
    required this.markingOrderIds,
    required this.onOrderTap,
    required this.onPageChanged,
  });

  final List<AdminDashboardOrderModel> orders;
  final int totalCount;
  final int currentPage;
  final int pageCount;
  final Set<String> markingOrderIds;
  final ValueChanged<String> onOrderTap;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final l10n = context.l10n;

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
          DashboardSectionHeader(
            title: l10n.ordersCompletedTitle,
            count: totalCount,
            icon: Icons.local_shipping_outlined,
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          if (totalCount == 0)
            DashboardEmptyState(
              title: l10n.emptyOrdersTitle,
              text: l10n.emptyCompletedOrdersText,
              icon: Icons.local_mall_outlined,
            )
          else
            Column(
              children: [
                for (var index = 0; index < orders.length; index++) ...[
                  DashboardOrderCard(
                    order: orders[index],
                    isMarking: markingOrderIds.contains(orders[index].id),
                    onTap: () => onOrderTap(orders[index].id),
                  ),
                  if (index != orders.length - 1)
                    SizedBox(height: responsive.value(AppSpacing.xs)),
                ],
                DashboardPaginationControls(
                  currentPage: currentPage,
                  pageCount: pageCount,
                  totalCount: totalCount,
                  onPageChanged: onPageChanged,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
