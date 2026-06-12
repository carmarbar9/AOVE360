import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:flutter/material.dart';

class AppMainShellProvider extends ChangeNotifier {
  AppNavItem _currentItem = AppNavItem.home;

  AppNavItem get currentItem => _currentItem;

  void setCurrentItem(AppNavItem item) {
    if (_currentItem == item) return;

    _currentItem = item;
    notifyListeners();
  }
}
