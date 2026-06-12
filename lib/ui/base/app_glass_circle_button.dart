import 'dart:ui';

import 'package:aove360/utils/responsive.dart';
import 'package:flutter/material.dart';

class AppGlassCircleButton extends StatelessWidget {
  const AppGlassCircleButton({
    super.key,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
    this.size = 104,
    this.showShadow = true,
  });

  final String semanticLabel;
  final VoidCallback? onTap;
  final Widget child;
  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxSize =
            [
              if (constraints.hasBoundedWidth) constraints.maxWidth,
              if (constraints.hasBoundedHeight) constraints.maxHeight,
            ].fold<double?>(null, (current, value) {
              if (current == null || value < current) return value;
              return current;
            });

        return _GlassCircleButtonContent(
          semanticLabel: semanticLabel,
          onTap: onTap,
          size: size,
          showShadow: showShadow,
          maxSize: maxSize,
          child: child,
        );
      },
    );
  }
}

class _GlassCircleButtonContent extends StatelessWidget {
  const _GlassCircleButtonContent({
    required this.semanticLabel,
    required this.onTap,
    required this.child,
    required this.size,
    required this.showShadow,
    required this.maxSize,
  });

  final String semanticLabel;
  final VoidCallback? onTap;
  final Widget child;
  final double size;
  final bool showShadow;
  final double? maxSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isEnabled = onTap != null;
    final desiredSize = responsive.value(size, minScale: 0.90, maxScale: 1.08);
    final effectiveSize = maxSize == null
        ? desiredSize
        : desiredSize.clamp(0.0, maxSize!).toDouble();

    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: effectiveSize,
        height: effectiveSize,
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.surface.withValues(
                  alpha: isDark ? 0.54 : 0.74,
                ),
                border: Border.all(
                  color: colorScheme.primary.withValues(
                    alpha: isDark ? 0.40 : 0.28,
                  ),
                  width: 1.8,
                ),
                boxShadow: showShadow
                    ? [
                        BoxShadow(
                          color: colorScheme.shadow.withValues(alpha: 0.24),
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                        BoxShadow(
                          color: colorScheme.surface.withValues(
                            alpha: isDark ? 0.10 : 0.44,
                          ),
                          blurRadius: 2,
                          offset: const Offset(0, -1),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: colorScheme.surface.withValues(alpha: 0),
                child: InkWell(
                  onTap: onTap,
                  customBorder: const CircleBorder(),
                  splashColor: colorScheme.primary.withValues(alpha: 0.10),
                  highlightColor: colorScheme.primary.withValues(alpha: 0.06),
                  child: IconTheme.merge(
                    data: IconThemeData(
                      color: isEnabled
                          ? colorScheme.primary
                          : colorScheme.onSurface.withValues(alpha: 0.34),
                    ),
                    child: Center(child: child),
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
