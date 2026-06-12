import 'package:flutter/material.dart';

enum AppTransitionAxis { horizontal, vertical }

class AppAnimatedSwitcher extends StatelessWidget {
  const AppAnimatedSwitcher({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 240),
    this.axis = AppTransitionAxis.vertical,
    this.offset = 0.035,
    this.scaleBegin = 0.985,
  });

  final Widget child;
  final Duration duration;
  final AppTransitionAxis axis;
  final double offset;
  final double scaleBegin;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      reverseDuration: Duration(milliseconds: duration.inMilliseconds - 40),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      transitionBuilder: (child, animation) {
        final slideOffset = switch (axis) {
          AppTransitionAxis.horizontal => Offset(offset, 0),
          AppTransitionAxis.vertical => Offset(0, offset),
        };
        final slideAnimation = Tween<Offset>(
          begin: slideOffset,
          end: Offset.zero,
        ).animate(animation);
        final scaleAnimation = Tween<double>(
          begin: scaleBegin,
          end: 1,
        ).animate(animation);

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: slideAnimation,
            child: ScaleTransition(scale: scaleAnimation, child: child),
          ),
        );
      },
      child: child,
    );
  }
}
