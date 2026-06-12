import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/shop/widgets/shop_experiences_tab.dart';
import 'package:aove360/ui/shop/widgets/shop_products_tab.dart';
import 'package:aove360/ui/shop/widgets/shop_tab_selector.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClientShopPage extends StatelessWidget {
  const ClientShopPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final responsive = context.responsive;
    if (provider.isEnglish != isEnglish) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<ShopProvider>().setLanguage(isEnglish: isEnglish);
      });
    }

    return Column(
      children: [
        const ShopTabSelector(),
        SizedBox(height: responsive.value(AppSpacing.md)),
        Expanded(
          child: AppAnimatedSwitcher(
            axis: AppTransitionAxis.horizontal,
            child: provider.selectedShopTab == ShopTab.products
                ? const ShopProductsTab(
                    key: ValueKey('client-shop-products'),
                    isAdminMode: false,
                  )
                : const ShopExperiencesTab(
                    key: ValueKey('client-shop-experiences'),
                    isAdminMode: false,
                  ),
          ),
        ),
      ],
    );
  }
}
