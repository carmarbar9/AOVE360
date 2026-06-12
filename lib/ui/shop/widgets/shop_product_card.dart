import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/shop/widgets/shop_formatters.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopProductCard extends StatelessWidget {
  const ShopProductCard({
    super.key,
    required this.product,
    required this.trailing,
  });

  final ProductModel product;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final l10n = context.l10n;
    final name = product.localizedName(isEnglish);
    final description = product.localizedDescription(isEnglish);
    final minContentHeight = responsive.value(
      208,
      minScale: 0.78,
      maxScale: 1.08,
    );
    final descriptionStyle = theme.textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurface.withValues(alpha: 0.88),
      fontSize: responsive.text(13),
      height: 1.04,
      fontVariations: AppTheme.expandedRegular,
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.16),
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          0,
          responsive.value(AppSpacing.sm),
          responsive.value(AppSpacing.xs),
          responsive.value(AppSpacing.md),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: responsive.pagePadding),
              child: Text(
                name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(19),
                  height: 1.05,
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.sm)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _ProductImageShowcase(product: product),
                SizedBox(width: responsive.value(AppSpacing.lg)),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final contentHeight = _calculateContentHeight(
                        context: context,
                        responsive: responsive,
                        minContentHeight: minContentHeight,
                        maxTextWidth: constraints.maxWidth,
                        descriptionStyle: descriptionStyle,
                      );

                      return SizedBox(
                        height: contentHeight,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: Center(
                                child: Text(
                                  description,
                                  textAlign: TextAlign.center,
                                  style: descriptionStyle,
                                ),
                              ),
                            ),
                            if (!product.available) ...[
                              SizedBox(height: responsive.value(AppSpacing.xs)),
                              Align(
                                alignment: Alignment.center,
                                child: _StatusPill(label: l10n.soldOut),
                              ),
                            ],
                            SizedBox(height: responsive.value(AppSpacing.sm)),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: trailing,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _calculateContentHeight({
    required BuildContext context,
    required AppResponsiveData responsive,
    required double minContentHeight,
    required double maxTextWidth,
    required TextStyle? descriptionStyle,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: product.localizedDescription(
          context.read<UserPreferencesProvider>().isEnglish,
        ),
        style: descriptionStyle,
      ),
      textAlign: TextAlign.center,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: maxTextWidth);

    final trailingHeight = responsive.value(44, minScale: 0.92, maxScale: 1.04);
    final statusHeight = product.available
        ? 0.0
        : responsive.text(10) * 1.2 +
              responsive.value(6, minScale: 0.90) +
              responsive.value(AppSpacing.xs);
    final requiredHeight =
        textPainter.height +
        statusHeight +
        responsive.value(AppSpacing.sm) +
        trailingHeight +
        4;

    return requiredHeight > minContentHeight
        ? requiredHeight
        : minContentHeight;
  }
}

class _ProductImageShowcase extends StatelessWidget {
  const _ProductImageShowcase({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final width = responsive.value(160, minScale: 0.78, maxScale: 1.08);
    final imageHeight = responsive.value(164, minScale: 0.78, maxScale: 1.08);
    final priceGap = responsive.value(4, minScale: 0.90);

    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: imageHeight,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  left: 0,
                  right: responsive.value(6, minScale: 0.88),
                  bottom: responsive.value(10, minScale: 0.88),
                  height: responsive.value(70, minScale: 0.78, maxScale: 1.08),
                  child: const _ProductDiagonalPlate(),
                ),
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      0,
                      0,
                      responsive.value(6, minScale: 0.88),
                      0,
                    ),
                    child: AppCachedImage(
                      url: product.imageUrl,
                      fit: BoxFit.contain,
                      placeholderColor: AppColors.transparent,
                      errorIconSize: responsive.icon(28),
                    ),
                  ),
                ),
                if (!product.available)
                  Positioned(
                    left: responsive.value(6, minScale: 0.88),
                    right: responsive.value(12, minScale: 0.88),
                    top: responsive.value(8, minScale: 0.88),
                    child: const _SoldOutBanner(),
                  ),
              ],
            ),
          ),
          SizedBox(height: priceGap),
          Align(
            alignment: Alignment.centerLeft,
            child: _PricePill(price: product.price),
          ),
        ],
      ),
    );
  }
}

class _ProductDiagonalPlate extends StatelessWidget {
  const _ProductDiagonalPlate();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = Color.lerp(
      colorScheme.surface,
      colorScheme.primary,
      isDark ? 0.24 : 0.32,
    )!;
    final highlightColor = Color.lerp(
      colorScheme.surface,
      colorScheme.primary,
      isDark ? 0.12 : 0.16,
    )!;

    return ClipPath(
      clipper: const _ProductDiagonalPlateClipper(),
      child: CustomPaint(
        foregroundPainter: _ProductDiagonalPlateBorderPainter(
          borderColor: colorScheme.primary.withValues(
            alpha: isDark ? 0.48 : 0.36,
          ),
          highlightColor: AppColors.white.withValues(
            alpha: isDark ? 0.10 : 0.30,
          ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [highlightColor, baseColor],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _ProductDiagonalPlateClipper extends CustomClipper<Path> {
  const _ProductDiagonalPlateClipper();

  @override
  Path getClip(Size size) {
    final inset = size.height * 0.34;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - inset, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ProductDiagonalPlateClipper oldClipper) {
    return false;
  }
}

class _ProductDiagonalPlateBorderPainter extends CustomPainter {
  const _ProductDiagonalPlateBorderPainter({
    required this.borderColor,
    required this.highlightColor,
  });

  final Color borderColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = const _ProductDiagonalPlateClipper().getClip(size);

    canvas
      ..drawPath(
        path,
        Paint()
          ..color = borderColor.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawLine(
        const Offset(1, 1),
        Offset(size.width - 1, 1),
        Paint()
          ..color = highlightColor
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _ProductDiagonalPlateBorderPainter oldDelegate) {
    return oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}

class _PricePill extends StatelessWidget {
  const _PricePill({required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final parts = formatShopPriceParts(price);

    return Semantics(
      label: formatShopCurrency(price),
      child: SizedBox(
        width: responsive.value(106, minScale: 0.82),
        height: responsive.value(34, minScale: 0.86),
        child: ClipPath(
          clipper: const _ProductDiagonalPlateClipper(),
          child: CustomPaint(
            foregroundPainter: _ProductDiagonalPlateBorderPainter(
              borderColor: theme.priceTagBorderColor,
              highlightColor: AppColors.white.withValues(
                alpha: isDark ? 0.10 : 0.18,
              ),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [theme.priceTagStartColor, theme.priceTagEndColor],
                ),
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  left: responsive.value(AppSpacing.sm),
                  right: responsive.value(AppSpacing.lg),
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          parts.amount,
                          maxLines: 1,
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.priceTagTextColor,
                            fontSize: responsive.text(20),
                            height: 0.92,
                            fontVariations: AppTheme.medium,
                          ),
                        ),
                        SizedBox(width: responsive.value(4, minScale: 0.88)),
                        Text(
                          parts.currency,
                          maxLines: 1,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.priceTagCurrencyColor,
                            fontSize: responsive.text(9),
                            height: 1,
                            fontVariations: AppTheme.medium,
                          ),
                        ),
                      ],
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.sm),
        vertical: responsive.value(3, minScale: 0.90),
      ),
      decoration: BoxDecoration(
        color: colorScheme.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colorScheme.error.withValues(alpha: 0.26)),
      ),
      child: Text(
        label.toUpperCase(),
        maxLines: 1,
        style: theme.textTheme.bodySmall?.copyWith(
          color: colorScheme.error,
          fontSize: responsive.text(10),
          fontVariations: AppTheme.medium,
        ),
      ),
    );
  }
}

class _SoldOutBanner extends StatelessWidget {
  const _SoldOutBanner();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Align(
      alignment: Alignment.topCenter,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: responsive.value(4)),
        color: colorScheme.error.withValues(alpha: 0.88),
        child: Text(
          l10n.soldOut.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 1,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.white,
            fontSize: responsive.text(10),
            fontVariations: AppTheme.medium,
          ),
        ),
      ),
    );
  }
}
