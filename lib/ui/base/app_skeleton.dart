import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppSkeleton extends StatefulWidget {
  const AppSkeleton({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 1450),
  });

  final Widget child;
  final Duration duration;

  @override
  State<AppSkeleton> createState() => _AppSkeletonState();
}

class _AppSkeletonState extends State<AppSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration)
      ..repeat();
  }

  @override
  void didUpdateWidget(covariant AppSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.duration == widget.duration) return;

    _controller
      ..duration = widget.duration
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final highlight = Color.lerp(
      colorScheme.surface,
      colorScheme.primary,
      isDark ? 0.36 : 0.18,
    )!;

    return Semantics(
      label: context.l10n.loading,
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _controller,
          child: widget.child,
          builder: (context, child) {
            final progress = _controller.value;

            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (rect) {
                final width = rect.width == 0 ? 1.0 : rect.width;
                final start = -1.0 + progress * 2.4;
                final end = start + 0.92;

                return LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppColors.transparent,
                    highlight.withValues(alpha: isDark ? 0.18 : 0.22),
                    AppColors.transparent,
                  ],
                  stops: const [0.18, 0.50, 0.82],
                  transform: _SkeletonGradientTransform(
                    start: start * width,
                    end: end * width,
                  ),
                ).createShader(rect);
              },
              child: child,
            );
          },
        ),
      ),
    );
  }
}

class AppSkeletonBox extends StatelessWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    this.height,
    this.borderRadius,
    this.shape = BoxShape.rectangle,
  });

  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final BoxShape shape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final color = Color.lerp(
      colorScheme.surface,
      colorScheme.onSurface,
      isDark ? 0.16 : 0.08,
    )!;

    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            borderRadius: shape == BoxShape.circle
                ? null
                : borderRadius ?? BorderRadius.circular(8),
            shape: shape,
          ),
        ),
      ),
    );
  }
}

class AppSkeletonLine extends StatelessWidget {
  const AppSkeletonLine({
    super.key,
    required this.widthFactor,
    this.height = 12,
    this.alignment = Alignment.centerLeft,
  });

  final double widthFactor;
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: FractionallySizedBox(
        widthFactor: widthFactor,
        child: AppSkeletonBox(
          height: context.responsive.value(height, minScale: 0.92),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

class _SkeletonGradientTransform extends GradientTransform {
  const _SkeletonGradientTransform({required this.start, required this.end});

  final double start;
  final double end;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    final scale = (end - start) / bounds.width;

    return Matrix4.identity()
      ..translateByDouble(start, 0, 0, 1)
      ..scaleByDouble(scale, 1, 1, 1);
  }
}
