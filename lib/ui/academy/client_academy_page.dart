import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/academy/academy_provider.dart';
import 'package:aove360/ui/academy/widgets/academy_map_tab.dart';
import 'package:aove360/ui/academy/widgets/academy_recipes_tab.dart';
import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/base/app_segmented_toggle.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ClientAcademyPage extends StatelessWidget {
  const ClientAcademyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AcademyProvider>();
    final responsive = context.responsive;
    final l10n = context.l10n;

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(top: responsive.value(AppSpacing.xs)),
          child: AppSegmentedToggle(
            labels: [l10n.map, l10n.recipes],
            selectedIndex: provider.selectedAcademyTab.index,
            width: 292,
            height: 30,
            onSelected: (index) {
              provider.setAcademyTab(AcademyTab.values[index]);
            },
          ),
        ),
        SizedBox(height: responsive.value(AppSpacing.md)),
        Expanded(
          child: AppAnimatedSwitcher(
            axis: AppTransitionAxis.horizontal,
            child: provider.selectedAcademyTab == AcademyTab.map
                ? const AcademyMapTab(key: ValueKey('academy-map'))
                : const AcademyRecipesTab(
                    key: ValueKey('academy-recipes'),
                    isAdminMode: false,
                  ),
          ),
        ),
      ],
    );
  }
}
