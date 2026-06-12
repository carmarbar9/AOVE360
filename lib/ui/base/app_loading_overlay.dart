import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

enum AppLoadingOverlayVariant { crossingDots, heroBrand }

class AppLoadingOverlay extends StatefulWidget {
  const AppLoadingOverlay({
    super.key,
    this.isVisible = true,
    this.child,
    this.size = 120,
    this.fullScreen = true,
    this.variant = AppLoadingOverlayVariant.crossingDots,
    this.assetPath = 'assets/icons/app_icon1.png',
    this.primaryColor,
    this.shineColor,
    this.backgroundColor,
    this.effectsDelay = const Duration(milliseconds: 350),
    this.introDuration = const Duration(milliseconds: 900),
    this.loopDuration = const Duration(milliseconds: 1150),
  });

  final bool isVisible;
  final Widget? child;
  final double size;
  final bool fullScreen;
  final AppLoadingOverlayVariant variant;
  final String assetPath;
  final Color? primaryColor;
  final Color? shineColor;
  final Color? backgroundColor;
  final Duration effectsDelay;
  final Duration introDuration;
  final Duration loopDuration;

  @override
  State<AppLoadingOverlay> createState() => _AppLoadingOverlayState();
}

class _AppLoadingOverlayState extends State<AppLoadingOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _loopController;
  late final Animation<double> _reveal;
  late final Animation<double> _pulse;
  late final Animation<double> _logoSweep;
  Timer? _effectsStartTimer;
  bool _effectsEnabled = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: widget.introDuration,
    );

    _loopController = AnimationController(
      vsync: this,
      duration: widget.loopDuration,
    );

    _reveal = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutCubic,
    );

    _pulse = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(
          begin: 0.985,
          end: 1.0,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 50,
      ),
      TweenSequenceItem(
        tween: Tween(
          begin: 1.0,
          end: 0.985,
        ).chain(CurveTween(curve: Curves.easeInOut)),
        weight: 50,
      ),
    ]).animate(_loopController);

    _logoSweep = Tween(
      begin: -1.15,
      end: 2.15,
    ).animate(CurvedAnimation(parent: _loopController, curve: Curves.linear));

    _scheduleEffectsStart();
  }

  @override
  void didUpdateWidget(covariant AppLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isVisible && !oldWidget.isVisible) {
      _scheduleEffectsStart();
    }

    if (!widget.isVisible && oldWidget.isVisible) {
      _effectsStartTimer?.cancel();
      _loopController.stop();
      _introController.stop();
      _effectsEnabled = false;
    }
  }

  @override
  void dispose() {
    _effectsStartTimer?.cancel();
    _introController.dispose();
    _loopController.dispose();
    super.dispose();
  }

  void _scheduleEffectsStart() {
    _effectsStartTimer?.cancel();
    _loopController.stop();
    _introController.reset();
    _effectsEnabled = false;

    if (!widget.isVisible) return;

    if (widget.variant == AppLoadingOverlayVariant.crossingDots) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.isVisible) return;

        _startEffects();
      });
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.isVisible) return;

      _effectsStartTimer = Timer(widget.effectsDelay, _startEffects);
    });
  }

  void _startEffects() {
    if (!mounted || !widget.isVisible) return;

    setState(() {
      _effectsEnabled = true;
    });

    if (widget.variant == AppLoadingOverlayVariant.crossingDots) {
      _loopController.repeat();
      return;
    }

    _introController.forward(from: 0).whenComplete(() {
      if (mounted && widget.isVisible) {
        _loopController.repeat();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.child != null) {
      return Stack(
        children: [
          widget.child!,
          if (widget.isVisible) Positioned.fill(child: _buildOverlay(context)),
        ],
      );
    }

    if (!widget.isVisible) {
      return const SizedBox.shrink();
    }

    return _buildOverlay(context);
  }

  Widget _buildOverlay(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor =
        widget.backgroundColor ?? theme.scaffoldBackgroundColor;

    final loader = Center(child: _buildLoader());

    if (!widget.fullScreen) {
      return SizedBox(width: widget.size, height: widget.size, child: loader);
    }

    return ColoredBox(color: backgroundColor, child: loader);
  }

  Widget _buildLoader() {
    if (widget.variant == AppLoadingOverlayVariant.crossingDots) {
      return _CrossingDotsLoader(
        config: widget,
        loopController: _loopController,
      );
    }

    if (!_effectsEnabled) return _StaticLogo(config: widget);

    return _AnimatedLogo(
      config: widget,
      introController: _introController,
      loopController: _loopController,
      reveal: _reveal,
      pulse: _pulse,
      logoSweep: _logoSweep,
    );
  }
}

class _CrossingDotsLoader extends StatelessWidget {
  const _CrossingDotsLoader({
    required this.config,
    required this.loopController,
  });

  final AppLoadingOverlay config;
  final AnimationController loopController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final firstColor = config.primaryColor ?? colorScheme.primary;
    final secondColor = config.shineColor ?? colorScheme.secondary;
    final dotSize = (config.size * 0.30).clamp(9.0, 24.0);
    final travel = config.size * 0.18;

    return AnimatedBuilder(
      animation: loopController,
      builder: (context, _) {
        final phase = Curves.easeInOut.transform(loopController.value);
        final firstX = -travel + travel * 2 * phase;
        final secondX = travel - travel * 2 * phase;
        final centerWeight = 1 - (phase - 0.5).abs() * 2;
        final firstScale = 0.92 + 0.18 * centerWeight;
        final secondScale = 1.1 - 0.18 * centerWeight;

        return RepaintBoundary(
          child: SizedBox(
            width: config.size,
            height: config.size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Transform.translate(
                  offset: Offset(firstX, 0),
                  child: Transform.scale(
                    scale: firstScale,
                    child: _LoadingDot(size: dotSize, color: firstColor),
                  ),
                ),
                Transform.translate(
                  offset: Offset(secondX, 0),
                  child: Transform.scale(
                    scale: secondScale,
                    child: _LoadingDot(size: dotSize, color: secondColor),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LoadingDot extends StatelessWidget {
  const _LoadingDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.22),
            blurRadius: size * 0.75,
            spreadRadius: size * 0.05,
          ),
        ],
      ),
      child: SizedBox.square(dimension: size),
    );
  }
}

class _StaticLogo extends StatelessWidget {
  const _StaticLogo({required this.config});

  final AppLoadingOverlay config;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: config.size,
      height: config.size,
      child: Image.asset(
        config.assetPath,
        width: config.size,
        height: config.size,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _AnimatedLogo extends StatelessWidget {
  const _AnimatedLogo({
    required this.config,
    required this.introController,
    required this.loopController,
    required this.reveal,
    required this.pulse,
    required this.logoSweep,
  });

  final AppLoadingOverlay config;
  final AnimationController introController;
  final AnimationController loopController;
  final Animation<double> reveal;
  final Animation<double> pulse;
  final Animation<double> logoSweep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = config.primaryColor ?? colorScheme.primary;
    final surfaceColor = colorScheme.surface;
    final onSurfaceColor = colorScheme.onSurface;
    final brightColor = isDark ? onSurfaceColor : surfaceColor;
    final shineColor = config.shineColor ?? brightColor;
    final transparentColor = surfaceColor.withValues(alpha: 0);

    return AnimatedBuilder(
      animation: Listenable.merge([introController, loopController]),
      builder: (context, _) {
        return Opacity(
          opacity: reveal.value,
          child: Transform.scale(
            scale: pulse.value,
            child: SizedBox(
              width: config.size,
              height: config.size,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                    child: Container(
                      width: config.size * 0.56,
                      height: config.size * 0.56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            (isDark ? primaryColor : onSurfaceColor).withValues(
                              alpha: isDark ? 0.12 : 0.08,
                            ),
                            transparentColor,
                          ],
                        ),
                      ),
                    ),
                  ),
                  ShaderMask(
                    shaderCallback: (rect) {
                      final center = logoSweep.value;
                      final leadEdge = (center - 0.62)
                          .clamp(0.0, 1.0)
                          .toDouble();
                      final brightStart = (center - 0.14)
                          .clamp(0.0, 1.0)
                          .toDouble();
                      final brightCenter = center.clamp(0.0, 1.0).toDouble();
                      final brightEnd = (center + 0.14)
                          .clamp(0.0, 1.0)
                          .toDouble();
                      final tailEdge = (center + 0.62)
                          .clamp(0.0, 1.0)
                          .toDouble();

                      final colors = isDark
                          ? [
                              brightColor.withValues(alpha: 0.30),
                              primaryColor.withValues(alpha: 0.40),
                              shineColor.withValues(alpha: 0.96),
                              brightColor,
                              shineColor.withValues(alpha: 0.96),
                              primaryColor.withValues(alpha: 0.40),
                              brightColor.withValues(alpha: 0.30),
                            ]
                          : [
                              brightColor,
                              brightColor.withValues(alpha: 0.96),
                              onSurfaceColor.withValues(alpha: 0.52),
                              onSurfaceColor.withValues(alpha: 0.24),
                              onSurfaceColor.withValues(alpha: 0.52),
                              brightColor.withValues(alpha: 0.96),
                              brightColor,
                            ];

                      return LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: colors,
                        stops: [
                          0.0,
                          leadEdge,
                          brightStart,
                          brightCenter,
                          brightEnd,
                          tailEdge,
                          1.0,
                        ],
                      ).createShader(rect);
                    },
                    blendMode: BlendMode.modulate,
                    child: Image.asset(
                      config.assetPath,
                      width: config.size,
                      height: config.size,
                      fit: BoxFit.contain,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
