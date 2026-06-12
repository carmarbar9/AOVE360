import 'dart:async';
import 'dart:math' as math;

import 'package:aove360/utils/responsive.dart';
import 'package:flutter/material.dart';

class AppScrollbar extends StatefulWidget {
  const AppScrollbar({
    super.key,
    required this.child,
    this.right = 4,
    this.top = 8,
    this.bottom = 8,
    this.thickness = 4,
    this.minThumbHeight = 48,
    this.hideDelay = const Duration(milliseconds: 650),
  });

  final Widget child;
  final double right;
  final double top;
  final double bottom;
  final double thickness;
  final double minThumbHeight;
  final Duration hideDelay;

  @override
  State<AppScrollbar> createState() => _AppScrollbarState();
}

class _AppScrollbarState extends State<AppScrollbar> {
  Timer? _hideTimer;
  double _pixels = 0;
  double _maxScrollExtent = 0;
  double _viewportDimension = 0;
  bool _isVisible = false;

  bool get _canScroll => _maxScrollExtent > 0 && _viewportDimension > 0;

  @override
  void dispose() {
    _hideTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return NotificationListener<ScrollNotification>(
      onNotification: _handleScrollNotification,
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          Positioned(
            top: responsive.value(widget.top, minScale: 0.94, maxScale: 1.04),
            right: responsive.value(
              widget.right,
              minScale: 0.94,
              maxScale: 1.04,
            ),
            bottom: responsive.value(
              widget.bottom,
              minScale: 0.94,
              maxScale: 1.04,
            ),
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: _isVisible && _canScroll ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                child: _ScrollbarTrack(
                  pixels: _pixels,
                  maxScrollExtent: _maxScrollExtent,
                  viewportDimension: _viewportDimension,
                  thickness: responsive.value(
                    widget.thickness,
                    minScale: 0.94,
                    maxScale: 1.04,
                  ),
                  minThumbHeight: responsive.value(
                    widget.minThumbHeight,
                    minScale: 0.94,
                    maxScale: 1.04,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (notification.depth != 0) return false;

    final metrics = notification.metrics;
    if (metrics.axis != Axis.vertical) return false;

    _pixels = metrics.pixels.clamp(0, metrics.maxScrollExtent).toDouble();
    _maxScrollExtent = metrics.maxScrollExtent;
    _viewportDimension = metrics.viewportDimension;

    if (notification is ScrollStartNotification ||
        notification is ScrollUpdateNotification ||
        notification is OverscrollNotification) {
      _show();
      return false;
    }

    if (notification is ScrollEndNotification) {
      _scheduleHide();
    }

    return false;
  }

  void _show() {
    _hideTimer?.cancel();
    if (_isVisible) {
      setState(() {});
      return;
    }

    setState(() => _isVisible = true);
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(widget.hideDelay, () {
      if (!mounted) return;

      setState(() => _isVisible = false);
    });
  }
}

class _ScrollbarTrack extends StatelessWidget {
  const _ScrollbarTrack({
    required this.pixels,
    required this.maxScrollExtent,
    required this.viewportDimension,
    required this.thickness,
    required this.minThumbHeight,
  });

  final double pixels;
  final double maxScrollExtent;
  final double viewportDimension;
  final double thickness;
  final double minThumbHeight;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: thickness,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final trackHeight = constraints.maxHeight;
          final contentExtent = viewportDimension + maxScrollExtent;
          final proportionalThumbHeight =
              trackHeight *
              (viewportDimension / math.max(contentExtent, viewportDimension));
          final thumbHeight = proportionalThumbHeight
              .clamp(math.min(minThumbHeight, trackHeight), trackHeight)
              .toDouble();
          final scrollableTrack = math.max(0.0, trackHeight - thumbHeight);
          final thumbTop = maxScrollExtent <= 0
              ? 0.0
              : (pixels / maxScrollExtent) * scrollableTrack;

          return Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.secondary.withValues(alpha: 0.64),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Positioned(
                top: thumbTop,
                left: 0,
                right: 0,
                height: thumbHeight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
