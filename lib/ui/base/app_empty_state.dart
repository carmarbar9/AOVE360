import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.compact = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final bubbleColor = isDark
        ? colorScheme.primary.withValues(alpha: 0.18)
        : colorScheme.secondary.withValues(alpha: 0.50);
    final borderColor = isDark
        ? colorScheme.primary.withValues(alpha: 0.42)
        : colorScheme.primary.withValues(alpha: 0.18);
    final iconColor = isDark ? colorScheme.onSurface : colorScheme.primary;
    final bubbleSize = responsive.value(
      compact ? 48 : 62,
      minScale: 0.92,
      maxScale: 1.04,
    );

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.lg),
          vertical: responsive.value(compact ? AppSpacing.sm : AppSpacing.md),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: bubbleSize,
              height: bubbleSize,
              decoration: BoxDecoration(
                color: bubbleColor,
                shape: BoxShape.circle,
                border: Border.all(color: borderColor),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: responsive.icon(compact ? 26 : 34),
              ),
            ),
            SizedBox(height: responsive.value(compact ? AppSpacing.xs : 10)),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colorScheme.primary,
                fontSize: responsive.text(compact ? 13 : 15),
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(height: responsive.value(4, minScale: 0.94)),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: compact ? 2 : 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.68),
                fontSize: responsive.text(compact ? 11 : 12),
                height: 1.12,
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
