import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

class ShopModalSelectOption<T> {
  const ShopModalSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

class ShopModalSelectDialog<T> extends StatelessWidget {
  const ShopModalSelectDialog({
    super.key,
    required this.title,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final String title;
  final List<ShopModalSelectOption<T>> options;
  final T selectedValue;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.lg),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(330)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: responsive.text(21),
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        EvaIcons.closeCircleOutline,
                        color: colorScheme.primary,
                        size: responsive.icon(30),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: responsive.value(AppSpacing.xs)),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final option in options)
                          _ShopModalSelectOptionTile<T>(
                            option: option,
                            isSelected: option.value == selectedValue,
                            onTap: () => onSelected(option.value),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopModalSelectOptionTile<T> extends StatelessWidget {
  const _ShopModalSelectOptionTile({
    required this.option,
    required this.isSelected,
    required this.onTap,
  });

  final ShopModalSelectOption<T> option;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.xs)),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.12)
                  : colorScheme.secondary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.44)
                    : colorScheme.primary.withValues(alpha: 0.10),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.value(AppSpacing.sm),
                vertical: responsive.value(9, minScale: 0.92),
              ),
              child: Row(
                children: [
                  ClipPath(
                    clipper: const _ShopSelectOptionMarkerClipper(),
                    child: SizedBox(
                      width: responsive.value(18, minScale: 0.92),
                      height: responsive.value(28, minScale: 0.92),
                      child: ColoredBox(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.primary.withValues(alpha: 0.30),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: Text(
                      option.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(14),
                        fontVariations: isSelected
                            ? AppTheme.medium
                            : AppTheme.expandedRegular,
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  AnimatedOpacity(
                    opacity: isSelected ? 1 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      EvaIcons.checkmarkCircle2,
                      color: colorScheme.primary,
                      size: responsive.icon(22),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopSelectOptionMarkerClipper extends CustomClipper<Path> {
  const _ShopSelectOptionMarkerClipper();

  @override
  Path getClip(Size size) {
    final slant = size.width * 0.48;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - slant, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ShopSelectOptionMarkerClipper oldClipper) {
    return false;
  }
}
