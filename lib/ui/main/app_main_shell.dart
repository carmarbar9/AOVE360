import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/ui/academy/academy_page.dart';
import 'package:aove360/ui/base/app_lazy_indexed_stack.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/chatbot/chatbot_page.dart';
import 'package:aove360/ui/dashboard/dashboard_page.dart';
import 'package:aove360/ui/home/home_page.dart';
import 'package:aove360/ui/main/app_main_shell_provider.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/ui/main/widgets/app_shell_header.dart';
import 'package:aove360/ui/profile/profile_page.dart';
import 'package:aove360/ui/shop/shop_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppMainShell extends StatelessWidget {
  const AppMainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final shellProvider = context.watch<AppMainShellProvider>();
    final session = context.watch<SessionProvider>();

    if (session.isLoggingOut) {
      return const Scaffold(
        body: AppLoadingOverlay(variant: AppLoadingOverlayVariant.heroBrand),
      );
    }

    final isAdmin = session.role?.toLowerCase() == 'admin';
    final navItems = isAdmin ? _adminItems : _clientItems;
    final currentItem = navItems.contains(shellProvider.currentItem)
        ? shellProvider.currentItem
        : AppNavItem.home;
    final currentIndex = navItems.indexOf(currentItem);

    final bottomNavBar = isAdmin
        ? AppBottomNavBar.admin(
            currentItem: currentItem,
            onItemSelected: shellProvider.setCurrentItem,
          )
        : AppBottomNavBar.client(
            currentItem: currentItem,
            onItemSelected: shellProvider.setCurrentItem,
          );

    return Scaffold(
      body: Stack(
        children: [
          Column(
            children: [
              const AppShellHeader(),
              Expanded(
                child: AppLazyIndexedStack(
                  key: ValueKey(isAdmin ? 'admin-shell' : 'client-shell'),
                  index: currentIndex,
                  itemCount: navItems.length,
                  itemBuilder: (context, index) =>
                      _pageForItem(navItems[index]),
                ),
              ),
            ],
          ),
          Positioned(left: 0, right: 0, bottom: 0, child: bottomNavBar),
        ],
      ),
    );
  }

  Widget _pageForItem(AppNavItem item) {
    switch (item) {
      case AppNavItem.home:
        return const HomePage();
      case AppNavItem.shop:
        return const ShopPage();
      case AppNavItem.chatbot:
        return const ChatbotPage();
      case AppNavItem.academy:
        return const AcademyPage();
      case AppNavItem.profile:
        return const ProfilePage();
      case AppNavItem.dashboard:
        return const DashboardPage();
    }
  }

  static const List<AppNavItem> _clientItems = [
    AppNavItem.home,
    AppNavItem.shop,
    AppNavItem.chatbot,
    AppNavItem.academy,
    AppNavItem.profile,
  ];

  static const List<AppNavItem> _adminItems = [
    AppNavItem.home,
    AppNavItem.shop,
    AppNavItem.academy,
    AppNavItem.dashboard,
  ];
}
