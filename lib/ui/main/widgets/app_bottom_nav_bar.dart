import 'dart:ui';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

enum AppNavItem { home, shop, chatbot, academy, profile, dashboard }

class AppBottomNavBar extends StatelessWidget {
  const AppBottomNavBar({
    super.key,
    required this.currentItem,
    required this.items,
    required this.onItemSelected,
  });

  factory AppBottomNavBar.client({
    Key? key,
    required AppNavItem currentItem,
    required ValueChanged<AppNavItem> onItemSelected,
  }) {
    return AppBottomNavBar(
      key: key,
      currentItem: currentItem,
      onItemSelected: onItemSelected,
      items: const [
        AppNavItem.home,
        AppNavItem.shop,
        AppNavItem.chatbot,
        AppNavItem.academy,
        AppNavItem.profile,
      ],
    );
  }

  factory AppBottomNavBar.admin({
    Key? key,
    required AppNavItem currentItem,
    required ValueChanged<AppNavItem> onItemSelected,
  }) {
    return AppBottomNavBar(
      key: key,
      currentItem: currentItem,
      onItemSelected: onItemSelected,
      items: const [
        AppNavItem.home,
        AppNavItem.shop,
        AppNavItem.academy,
        AppNavItem.dashboard,
      ],
    );
  }

  final AppNavItem currentItem;
  final List<AppNavItem> items;
  final ValueChanged<AppNavItem> onItemSelected;

  static double overlapHeight(BuildContext context) {
    final responsive = context.responsive;
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewPadding.bottom;
    final bottomGap = responsive.value(AppSpacing.sm);
    final navHeight = responsive.value(62, minScale: 0.94, maxScale: 1.04);

    return navHeight + (bottomInset > bottomGap ? bottomInset : bottomGap);
  }

  static double contentBottomPadding(BuildContext context) {
    final responsive = context.responsive;
    return overlapHeight(context) + responsive.value(AppSpacing.md);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final glassColor = colorScheme.surface.withValues(
      alpha: isDark ? 0.70 : 0.78,
    );
    final borderColor = colorScheme.onSurface.withValues(
      alpha: isDark ? 0.14 : 0.10,
    );
    final selectedColor = colorScheme.primary;
    final selectedIndex = items.indexOf(currentItem);
    final effectiveSelectedIndex = selectedIndex < 0 ? 0 : selectedIndex;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(
        left: responsive.value(AppSpacing.md),
        right: responsive.value(AppSpacing.md),
        bottom: responsive.value(AppSpacing.sm),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: glassColor,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.16),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: SizedBox(
              height: responsive.value(62, minScale: 0.94, maxScale: 1.04),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final indicatorSize = responsive.value(
                    48,
                    minScale: 0.94,
                    maxScale: 1.04,
                  );
                  final itemWidth = constraints.maxWidth / items.length;
                  final indicatorLeft =
                      itemWidth * effectiveSelectedIndex +
                      (itemWidth - indicatorSize) / 2;
                  final indicatorTop =
                      (constraints.maxHeight - indicatorSize) / 2;

                  return Stack(
                    children: [
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        left: indicatorLeft,
                        top: indicatorTop,
                        child: _NavSelectionIndicator(
                          size: indicatorSize,
                          color: selectedColor,
                        ),
                      ),
                      Positioned.fill(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            for (final item in items)
                              Expanded(
                                child: _NavButton(
                                  item: item,
                                  isSelected: item == currentItem,
                                  onPressed: () => onItemSelected(item),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavSelectionIndicator extends StatelessWidget {
  const _NavSelectionIndicator({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withValues(alpha: 0.16),
          border: Border.all(color: color.withValues(alpha: 0.20), width: 1),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.isSelected,
    required this.onPressed,
  });

  final AppNavItem item;
  final bool isSelected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final responsive = context.responsive;
    final selectedColor = colorScheme.primary;
    final unselectedColor = colorScheme.onSurface.withValues(alpha: 0.82);

    return Semantics(
      button: true,
      selected: isSelected,
      label: item.label(context),
      child: Center(
        child: Material(
          color: Colors.transparent,
          child: InkResponse(
            onTap: onPressed,
            radius: 26,
            customBorder: const CircleBorder(),
            splashFactory: NoSplash.splashFactory,
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: SizedBox(
              width: responsive.value(48, minScale: 0.94, maxScale: 1.04),
              height: responsive.value(48, minScale: 0.94, maxScale: 1.04),
              child: Center(
                child: _NavIcon(
                  item: item,
                  isSelected: isSelected,
                  selectedColor: selectedColor,
                  unselectedColor: unselectedColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatelessWidget {
  const _NavIcon({
    required this.item,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
  });

  final AppNavItem item;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    if (item == AppNavItem.home) {
      final assetPath = isSelected
          ? 'assets/icons/app_icon1.png'
          : 'assets/icons/app_icon2.png';

      return Image.asset(
        assetPath,
        width: responsive.icon(item.homeIconSize(isSelected)),
        height: responsive.icon(item.homeIconSize(isSelected)),
        fit: BoxFit.contain,
        color: isSelected ? null : unselectedColor,
        colorBlendMode: isSelected ? null : BlendMode.srcIn,
      );
    }

    return Icon(
      isSelected ? item.activeIcon : item.inactiveIcon,
      size: responsive.icon(item.iconSize),
      color: isSelected ? selectedColor : unselectedColor,
    );
  }
}

extension AppNavItemData on AppNavItem {
  String label(BuildContext context) {
    final l10n = context.l10n;
    switch (this) {
      case AppNavItem.home:
        return l10n.navHome;
      case AppNavItem.shop:
        return l10n.navShop;
      case AppNavItem.chatbot:
        return l10n.navChatbot;
      case AppNavItem.academy:
        return l10n.navAcademy;
      case AppNavItem.profile:
        return l10n.navProfile;
      case AppNavItem.dashboard:
        return l10n.navDashboard;
    }
  }

  IconData get activeIcon {
    switch (this) {
      case AppNavItem.home:
        return Icons.home_rounded;
      case AppNavItem.shop:
        return EvaIcons.shoppingBag;
      case AppNavItem.chatbot:
        return EvaIcons.messageCircle;
      case AppNavItem.academy:
        return MdiIcons.bookOpenPageVariant;
      case AppNavItem.profile:
        return EvaIcons.person;
      case AppNavItem.dashboard:
        return MdiIcons.viewDashboard;
    }
  }

  IconData get inactiveIcon {
    switch (this) {
      case AppNavItem.home:
        return Icons.home_outlined;
      case AppNavItem.shop:
        return EvaIcons.shoppingBagOutline;
      case AppNavItem.chatbot:
        return EvaIcons.messageCircleOutline;
      case AppNavItem.academy:
        return MdiIcons.bookOpenPageVariantOutline;
      case AppNavItem.profile:
        return EvaIcons.personOutline;
      case AppNavItem.dashboard:
        return MdiIcons.viewDashboardOutline;
    }
  }

  double get iconSize {
    switch (this) {
      case AppNavItem.home:
        return 32;
      case AppNavItem.shop:
        return 29;
      case AppNavItem.chatbot:
        return 28;
      case AppNavItem.academy:
        return 26;
      case AppNavItem.profile:
        return 28;
      case AppNavItem.dashboard:
        return 28;
    }
  }

  double homeIconSize(bool isSelected) => isSelected ? 32 : 31;
}
