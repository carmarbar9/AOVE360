import 'dart:math' as math;

import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppResponsivePage extends StatelessWidget {
  const AppResponsivePage({
    super.key,
    required this.child,
    this.maxContentWidth = 420,
    this.padding,
    this.safeAreaTop = true,
    this.safeAreaBottom = true,
  });

  final Widget child;
  final double maxContentWidth;
  final EdgeInsetsGeometry? padding;
  final bool safeAreaTop;
  final bool safeAreaBottom;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final resolvedPadding =
        padding?.resolve(Directionality.of(context)) ??
        EdgeInsets.symmetric(
          horizontal: responsive.pagePadding,
          vertical: responsive.value(AppSpacing.sm),
        );

    return Scaffold(
      body: SafeArea(
        top: safeAreaTop,
        bottom: safeAreaBottom,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final minHeight = math.max(
              0.0,
              constraints.maxHeight -
                  resolvedPadding.vertical -
                  responsive.viewInsets.bottom,
            );

            return AppScrollbar(
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('app-responsive-page-scroll'),
                primary: false,
                physics: const ClampingScrollPhysics(),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: resolvedPadding.add(
                  EdgeInsets.only(bottom: responsive.viewInsets.bottom),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: responsive.contentMaxWidth(maxContentWidth),
                      minHeight: minHeight,
                    ),
                    child: child,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
