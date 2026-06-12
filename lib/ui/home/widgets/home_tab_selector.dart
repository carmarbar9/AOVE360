import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_segmented_toggle.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeTabSelector extends StatelessWidget {
  const HomeTabSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final l10n = context.l10n;

    return AppSegmentedToggle(
      labels: [l10n.story, l10n.awards],
      selectedIndex: provider.selectedHomeTab.index,
      width: 292,
      height: 30,
      onSelected: (index) => provider.setHomeTab(HomeTab.values[index]),
    );
  }
}
