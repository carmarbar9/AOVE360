import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class DashboardSectionHeader extends StatelessWidget {
  const DashboardSectionHeader({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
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
            Container(
              width: responsive.value(34, minScale: 0.94),
              height: responsive.value(34, minScale: 0.94),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: colorScheme.primary,
                size: responsive.icon(19),
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(16),
                  letterSpacing: 0,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(
                minWidth: responsive.value(34, minScale: 0.94),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: responsive.value(AppSpacing.xs),
                vertical: responsive.value(4, minScale: 0.94),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.secondary.withValues(alpha: 0.56),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                ),
              ),
              child: Text(
                '$count',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontSize: responsive.text(11),
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
