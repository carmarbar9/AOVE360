import 'dart:ui';

import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppGlassButton extends StatelessWidget {
  const AppGlassButton({
    super.key,
    required this.onPressed,
    this.label,
    this.child,
    this.width = 258,
    this.height = 56,
    this.borderRadius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    this.isPrimary = true,
  }) : assert(label != null || child != null);

  final VoidCallback? onPressed;
  final String? label;
  final Widget? child;
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return _GlassButtonContent(
          onPressed: onPressed,
          label: label,
          width: width,
          height: height,
          borderRadius: borderRadius,
          padding: padding,
          isPrimary: isPrimary,
          maxWidth: constraints.hasBoundedWidth ? constraints.maxWidth : null,
          child: child,
        );
      },
    );
  }
}

class _GlassButtonContent extends StatelessWidget {
  const _GlassButtonContent({
    required this.onPressed,
    required this.label,
    required this.width,
    required this.height,
    required this.borderRadius,
    required this.padding,
    required this.isPrimary,
    required this.maxWidth,
    required this.child,
  });

  final VoidCallback? onPressed;
  final String? label;
  final Widget? child;
  final double width;
  final double height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;
  final bool isPrimary;
  final double? maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isEnabled = onPressed != null;
    final accentColor = isPrimary ? colorScheme.primary : colorScheme.onSurface;
    final foregroundColor = isEnabled
        ? accentColor
        : colorScheme.onSurface.withValues(alpha: 0.36);
    final glassColor = isEnabled
        ? accentColor.withValues(alpha: isDark ? 0.18 : 0.14)
        : colorScheme.onSurface.withValues(alpha: isDark ? 0.08 : 0.05);
    final borderColor = isEnabled
        ? accentColor.withValues(alpha: isDark ? 0.46 : 0.36)
        : colorScheme.onSurface.withValues(alpha: 0.16);
    final highlightColor = colorScheme.surface.withValues(
      alpha: isDark ? 0.14 : 0.46,
    );

    final desiredWidth = responsive.buttonWidth(width);
    final effectiveWidth = maxWidth == null
        ? desiredWidth
        : desiredWidth.clamp(0.0, maxWidth!).toDouble();
    final effectiveHeight = responsive.value(
      height,
      minScale: 0.92,
      maxScale: 1.04,
    );
    final effectiveBorderRadius = responsive.value(
      borderRadius,
      minScale: 0.96,
      maxScale: 1.04,
    );
    final resolvedPadding = padding.resolve(Directionality.of(context));
    final maxHorizontalPadding = (effectiveWidth * 0.18).clamp(0.0, 24.0);
    final effectivePadding = EdgeInsets.fromLTRB(
      responsive
          .value(resolvedPadding.left)
          .clamp(0.0, maxHorizontalPadding)
          .toDouble(),
      responsive.value(resolvedPadding.top),
      responsive
          .value(resolvedPadding.right)
          .clamp(0.0, maxHorizontalPadding)
          .toDouble(),
      responsive.value(resolvedPadding.bottom),
    );
    final buttonChild =
        child ??
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(label!, maxLines: 1, textAlign: TextAlign.center),
        );

    return SizedBox(
      width: effectiveWidth,
      height: effectiveHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(effectiveBorderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: glassColor,
              borderRadius: BorderRadius.circular(effectiveBorderRadius),
              border: Border.all(color: borderColor, width: 1.8),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.22),
                  blurRadius: 22,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.10),
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
                BoxShadow(
                  color: highlightColor,
                  blurRadius: 2,
                  offset: const Offset(0, -1),
                ),
              ],
            ),
            child: Material(
              color: colorScheme.surface.withValues(alpha: 0),
              child: InkWell(
                onTap: onPressed,
                borderRadius: BorderRadius.circular(effectiveBorderRadius),
                splashColor: accentColor.withValues(alpha: 0.10),
                highlightColor: accentColor.withValues(alpha: 0.06),
                child: Padding(
                  padding: effectivePadding,
                  child: Center(
                    child: DefaultTextStyle.merge(
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: responsive.text(20),
                        color: foregroundColor,
                        fontVariations: AppTheme.expandedRegular,
                      ),
                      child: IconTheme.merge(
                        data: IconThemeData(color: foregroundColor),
                        child: buttonChild,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
