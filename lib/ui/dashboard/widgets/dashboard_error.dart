import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class DashboardError extends StatelessWidget {
  const DashboardError({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(responsive.pagePadding),
      child: Text(
        context.localizedErrorText(message),
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: colorScheme.error,
          fontVariations: AppTheme.medium,
        ),
      ),
    );
  }
}
