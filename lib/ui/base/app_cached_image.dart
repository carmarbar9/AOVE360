import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit,
    this.alignment = Alignment.center,
    this.errorIconSize,
    this.placeholderColor,
    this.errorBuilder,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Alignment alignment;
  final double? errorIconSize;
  final Color? placeholderColor;
  final WidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      fadeInDuration: const Duration(milliseconds: 180),
      fadeOutDuration: const Duration(milliseconds: 120),
      placeholder: (context, _) => _ImagePlaceholder(color: placeholderColor),
      errorWidget: (context, _, _) {
        final builder = errorBuilder;
        if (builder != null) return builder(context);

        return _ImageError(iconSize: errorIconSize);
      },
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder({required this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: color ?? colorScheme.secondary.withValues(alpha: 0.28),
      child: Center(
        child: AppLoadingOverlay(
          size: responsive.value(34, minScale: 0.90, maxScale: 1.04),
          fullScreen: false,
        ),
      ),
    );
  }
}

class _ImageError extends StatelessWidget {
  const _ImageError({required this.iconSize});

  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colorScheme.secondary.withValues(alpha: 0.34),
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: colorScheme.primary,
          size: iconSize ?? responsive.icon(28),
        ),
      ),
    );
  }
}
