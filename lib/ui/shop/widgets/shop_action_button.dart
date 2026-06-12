import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class ShopActionButton extends StatelessWidget {
  const ShopActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.isLoading = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return AppGlassButton(
      onPressed: onTap,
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
                    label,
                    maxLines: 1,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontSize: responsive.text(14),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.xs)),
                  Icon(
                    icon,
                    color: colorScheme.primary,
                    size: responsive.icon(21),
                  ),
                ],
              ),
            ),
    );
  }
}
