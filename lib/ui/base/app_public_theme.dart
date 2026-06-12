import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppPublicTheme extends StatelessWidget {
  const AppPublicTheme({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Theme(data: AppTheme.lightTheme, child: child);
  }
}
