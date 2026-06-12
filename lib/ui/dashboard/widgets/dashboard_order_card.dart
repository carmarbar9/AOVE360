import 'dart:async';

import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/dashboard/dashboard_provider.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_formatters.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardOrderCard extends StatelessWidget {
  const DashboardOrderCard({
    super.key,
    required this.order,
    required this.isMarking,
    required this.onTap,
  });

  final AdminDashboardOrderModel order;
  final bool isMarking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = order.isShipped ? Colors.teal : colorScheme.primary;
    final l10n = context.l10n;
    final itemLabel = order.itemCount == 1
        ? l10n.itemSingular
        : l10n.itemPlural;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: order.isShipped
                ? Colors.teal.withValues(alpha: 0.08)
                : colorScheme.secondary.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: accentColor.withValues(alpha: 0.18)),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: responsive.value(4, minScale: 0.94),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.82),
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  responsive.value(AppSpacing.sm) +
                      responsive.value(4, minScale: 0.94),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Wrap(
                            spacing: responsive.value(5, minScale: 0.94),
                            runSpacing: responsive.value(4, minScale: 0.94),
                            children: [
                              _DashboardMetaPill(
                                icon: Icons.receipt_long_outlined,
                                text: l10n.orderShortId(order.shortId),
                                highlighted: true,
                                color: accentColor,
                              ),
                              _DashboardMetaPill(
                                icon: Icons.calendar_today_outlined,
                                text: formatDashboardDate(order.createdAt),
                                color: accentColor,
                              ),
                              _DashboardMetaPill(
                                icon: Icons.local_mall_outlined,
                                text: '${order.itemCount} $itemLabel',
                                color: accentColor,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: responsive.value(AppSpacing.sm)),
                        _DashboardStatusChip(order: order, color: accentColor),
                      ],
                    ),
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    Text(
                      order.fullName.isEmpty
                          ? l10n.unnamedCustomer
                          : order.fullName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(14),
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                    SizedBox(height: responsive.value(3, minScale: 0.90)),
                    Text(
                      order.email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.62),
                        fontVariations: AppTheme.expandedRegular,
                      ),
                    ),
                    if (order.shippingSummary.isNotEmpty) ...[
                      SizedBox(height: responsive.value(5, minScale: 0.90)),
                      Text(
                        order.shippingSummary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.68),
                          height: 1.18,
                          fontVariations: AppTheme.expandedRegular,
                        ),
                      ),
                    ],
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatDashboardPrice(order.finalPrice),
                            maxLines: 1,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: accentColor,
                              fontSize: responsive.text(15),
                              fontVariations: AppTheme.medium,
                            ),
                          ),
                        ),
                        if (!order.isShipped)
                          _MarkShippedButton(
                            orderId: order.id,
                            isLoading: isMarking,
                          )
                        else
                          _ShippedIndicator(color: accentColor),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MarkShippedButton extends StatelessWidget {
  const _MarkShippedButton({required this.orderId, required this.isLoading});

  final String orderId;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return AppGlassButton(
      onPressed: isLoading
          ? null
          : () => unawaited(
              context.read<DashboardProvider>().markOrderAsShipped(
                orderId,
                successMessage: l10n.orderMarkedShipped,
              ),
            ),
      width: 124,
      height: 40,
      borderRadius: 99,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: isLoading
          ? AppLoadingOverlay(size: responsive.icon(22), fullScreen: false)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.send,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontSize: responsive.text(14),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.xs)),
                  Icon(
                    Icons.local_shipping_outlined,
                    color: colorScheme.primary,
                    size: responsive.icon(21),
                  ),
                ],
              ),
            ),
    );
  }
}

class _ShippedIndicator extends StatelessWidget {
  const _ShippedIndicator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle_outline,
          color: color,
          size: responsive.icon(18),
        ),
        SizedBox(width: responsive.value(4, minScale: 0.94)),
        Text(
          l10n.shipped,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontVariations: AppTheme.medium,
          ),
        ),
      ],
    );
  }
}

class _DashboardStatusChip extends StatelessWidget {
  const _DashboardStatusChip({required this.order, required this.color});

  final AdminDashboardOrderModel order;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(8, minScale: 0.94),
        vertical: responsive.value(4, minScale: 0.94),
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Text(
        order.statusLabel,
        maxLines: 1,
        style: theme.textTheme.bodySmall?.copyWith(
          color: color,
          fontSize: responsive.text(10.5),
          fontVariations: AppTheme.medium,
        ),
      ),
    );
  }
}

class _DashboardMetaPill extends StatelessWidget {
  const _DashboardMetaPill({
    required this.icon,
    required this.text,
    required this.color,
    this.highlighted = false,
  });

  final IconData icon;
  final String text;
  final Color color;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveColor = highlighted
        ? color
        : colorScheme.onSurface.withValues(alpha: 0.62);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(6, minScale: 0.94),
        vertical: responsive.value(3, minScale: 0.94),
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? color.withValues(alpha: 0.08)
            : colorScheme.surface.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: responsive.icon(12), color: effectiveColor),
          SizedBox(width: responsive.value(3, minScale: 0.94)),
          Text(
            text,
            maxLines: 1,
            style: theme.textTheme.bodySmall?.copyWith(
              color: effectiveColor,
              fontSize: responsive.text(10),
              fontVariations: highlighted
                  ? AppTheme.medium
                  : AppTheme.expandedRegular,
            ),
          ),
        ],
      ),
    );
  }
}
