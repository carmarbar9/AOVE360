import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/dashboard/dashboard_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class DashboardPaginationControls extends StatelessWidget {
  const DashboardPaginationControls({
    super.key,
    required this.currentPage,
    required this.pageCount,
    required this.totalCount,
    required this.onPageChanged,
  });

  final int currentPage;
  final int pageCount;
  final int totalCount;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    if (pageCount <= 1) return const SizedBox.shrink();

    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final firstItem = (currentPage * DashboardProvider.dashboardPageSize) + 1;
    final lastItem = (firstItem + DashboardProvider.dashboardPageSize - 1)
        .clamp(0, totalCount);
    final canGoBack = currentPage > 0;
    final canGoForward = currentPage < pageCount - 1;
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(top: responsive.value(AppSpacing.sm)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '$firstItem-$lastItem / $totalCount',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.62),
              fontSize: responsive.text(11),
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(width: responsive.value(AppSpacing.xs)),
          _PaginationButton(
            icon: Icons.chevron_left_rounded,
            tooltip: l10n.previous,
            onPressed: canGoBack ? () => onPageChanged(currentPage - 1) : null,
          ),
          SizedBox(width: responsive.value(4, minScale: 0.94)),
          _PaginationButton(
            icon: Icons.chevron_right_rounded,
            tooltip: l10n.next,
            onPressed: canGoForward
                ? () => onPageChanged(currentPage + 1)
                : null,
          ),
        ],
      ),
    );
  }
}

class _PaginationButton extends StatelessWidget {
  const _PaginationButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final isEnabled = onPressed != null;

    return SizedBox(
      width: responsive.value(34, minScale: 0.94),
      height: responsive.value(34, minScale: 0.94),
      child: IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: colorScheme.secondary.withValues(alpha: 0.48),
          disabledBackgroundColor: colorScheme.secondary.withValues(
            alpha: 0.22,
          ),
          foregroundColor: colorScheme.primary,
          disabledForegroundColor: colorScheme.onSurface.withValues(
            alpha: 0.28,
          ),
          shape: CircleBorder(
            side: BorderSide(
              color: colorScheme.primary.withValues(
                alpha: isEnabled ? 0.14 : 0.06,
              ),
            ),
          ),
        ),
        icon: Icon(icon, size: responsive.icon(19)),
      ),
    );
  }
}
