import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/dashboard/dashboard_provider.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_settings_dialog.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class DashboardHeader extends StatelessWidget {
  const DashboardHeader({super.key, required this.preferencesProvider});

  final UserPreferencesProvider preferencesProvider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.xs),
        responsive.pagePadding,
        0,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.navDashboard,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontSize: responsive.text(26),
                height: 1,
                fontVariations: AppTheme.medium,
              ),
            ),
          ),
          SizedBox(width: responsive.value(AppSpacing.sm)),
          AppGlassCircleButton(
            size: 48,
            semanticLabel: context.l10n.openSettings,
            onTap: () => _showSettingsModal(context),
            child: Icon(Icons.settings_outlined, size: responsive.icon(27)),
          ),
        ],
      ),
    );
  }

  void _showSettingsModal(BuildContext context) {
    final sessionProvider = context.read<SessionProvider>();
    final dashboardProvider = context.read<DashboardProvider>();

    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => DashboardSettingsDialog(
          preferencesProvider: preferencesProvider,
          sessionProvider: sessionProvider,
          dashboardProvider: dashboardProvider,
        ),
      ),
    );
  }
}
