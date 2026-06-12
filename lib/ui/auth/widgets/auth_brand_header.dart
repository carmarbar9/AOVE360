import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:flutter/material.dart';

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  static const double topSpacing = 40;
  static const double titleFontSize = 42;
  static const double logoSize = 156;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final textTheme = Theme.of(context).textTheme;
    final effectiveTopSpacing = responsive.value(topSpacing, maxScale: 1.0);
    final effectiveTitleFontSize = responsive.text(titleFontSize);
    final effectiveLogoSize = responsive.value(logoSize, maxScale: 1.0);
    final effectiveGap = responsive.value(AppSpacing.xl);

    return Column(
      children: [
        SizedBox(height: effectiveTopSpacing),
        Text(
          'Descubre\nMartín de Prado',
          textAlign: TextAlign.center,
          style: textTheme.displayLarge?.copyWith(
            fontSize: effectiveTitleFontSize,
            height: 0.92,
            fontVariations: AppTheme.expandedLight,
          ),
        ),
        SizedBox(height: effectiveGap),
        Image.asset(
          'assets/icons/app_icon1.png',
          width: effectiveLogoSize,
          height: effectiveLogoSize,
          fit: BoxFit.contain,
        ),
        SizedBox(height: effectiveGap),
      ],
    );
  }
}
