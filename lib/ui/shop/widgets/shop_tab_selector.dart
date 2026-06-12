import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_segmented_toggle.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopTabSelector extends StatelessWidget {
  const ShopTabSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(top: responsive.value(AppSpacing.xs)),
      child: AppSegmentedToggle(
        labels: [l10n.products, l10n.experiences],
        selectedIndex: provider.selectedShopTab.index,
        width: 360,
        height: 30,
        onSelected: (index) => provider.setShopTab(ShopTab.values[index]),
      ),
    );
  }
}
