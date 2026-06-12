import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:flutter/material.dart';

class AppShellHeader extends StatelessWidget {
  const AppShellHeader({super.key});

  static const double _headerHeight = 100;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final backgroundColor =
        theme.appBarTheme.backgroundColor ?? colorScheme.surface;
    final headerHeight = responsive.value(_headerHeight, minScale: 0.90);
    final iconSize = responsive.icon(54);
    final titleFontSize = responsive.text(34);
    final subtitleFontSize = responsive.text(12);

    return ColoredBox(
      color: backgroundColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: headerHeight,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: responsive.pagePadding),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Image.asset(
                    'assets/icons/app_icon1.png',
                    width: iconSize,
                    height: iconSize,
                    fit: BoxFit.contain,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'AOVE',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: titleFontSize,
                        color: colorScheme.onSurface,
                        fontVariations: AppTheme.expandedLight,
                      ),
                    ),
                    Text(
                      'by Martin de Prado',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: subtitleFontSize,
                        color: colorScheme.primary,
                        fontVariations: AppTheme.expandedRegular,
                      ),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '360\u00B0',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: titleFontSize,
                      color: colorScheme.primary,
                      fontVariations: AppTheme.expandedRegular,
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
