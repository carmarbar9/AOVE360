import 'dart:math' as math;

import 'package:flutter/material.dart';

class AppResponsiveData {
  const AppResponsiveData({
    required this.size,
    required this.viewInsets,
  });

  static const double _designWidth = 393;

  final Size size;
  final EdgeInsets viewInsets;

  double get width => size.width;
  double get height => size.height;

  bool get isSmallPhone => width < 360;
  bool get isTablet => width >= 600;

  double value(
    num base, {
    double minScale = 0.88,
    double maxScale = 1.08,
  }) {
    final scale = (width / _designWidth).clamp(minScale, maxScale).toDouble();
    return base * scale;
  }

  double text(
    num base, {
    double minScale = 0.92,
    double maxScale = 1.06,
  }) {
    final scale = (width / _designWidth).clamp(minScale, maxScale).toDouble();
    return base * scale;
  }

  double icon(num base) => value(base, minScale: 0.92, maxScale: 1.06);

  double get pagePadding {
    if (isTablet) return 32;
    if (isSmallPhone) return 14;
    return 20;
  }

  double contentMaxWidth([double base = 420]) {
    if (isTablet) return math.min(base + 80, width - pagePadding * 2);
    return math.min(base, width - pagePadding * 2);
  }

  double buttonWidth([double base = 258]) {
    return math.min(value(base, minScale: 0.90, maxScale: 1.0), contentMaxWidth());
  }
}

extension AppResponsiveContext on BuildContext {
  AppResponsiveData get responsive {
    final mediaQuery = MediaQuery.of(this);
    return AppResponsiveData(
      size: mediaQuery.size,
      viewInsets: mediaQuery.viewInsets,
    );
  }
}
