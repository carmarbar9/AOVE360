import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.email,
    required this.points,
    required this.availableDiscountBonuses,
    required this.preferencesProvider,
  });

  final String? email;
  final int points;
  final int availableDiscountBonuses;
  final UserPreferencesProvider preferencesProvider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.xs),
        responsive.pagePadding,
        0,
      ),
      child: Column(
        children: [
          _ProfileTopBar(
            email: email,
            preferencesProvider: preferencesProvider,
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          _RewardsPanel(
            points: points,
            availableDiscountBonuses: availableDiscountBonuses,
          ),
        ],
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({
    required this.email,
    required this.preferencesProvider,
  });

  final String? email;
  final UserPreferencesProvider preferencesProvider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.profileOf,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: responsive.text(26),
                  height: 1,
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(3, minScale: 0.92)),
              Text(
                email ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.66),
                  fontSize: responsive.text(13),
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        AppGlassCircleButton(
          size: 48,
          semanticLabel: context.l10n.openSettings,
          onTap: () => _showSettingsModal(context, preferencesProvider),
          child: Icon(Icons.settings_outlined, size: responsive.icon(27)),
        ),
      ],
    );
  }

  void _showSettingsModal(
    BuildContext context,
    UserPreferencesProvider preferencesProvider,
  ) {
    final sessionProvider = context.read<SessionProvider>();
    final profileProvider = context.read<ProfileProvider>();

    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => _ProfileSettingsDialog(
          preferencesProvider: preferencesProvider,
          sessionProvider: sessionProvider,
          profileProvider: profileProvider,
        ),
      ),
    );
  }
}

class _RewardsPanel extends StatelessWidget {
  const _RewardsPanel({
    required this.points,
    required this.availableDiscountBonuses,
  });

  final int points;
  final int availableDiscountBonuses;
  static const int _bonusThreshold = 100;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final safePoints = points < 0 ? 0 : points;
    final safeBonuses = availableDiscountBonuses < 0
        ? 0
        : availableDiscountBonuses;
    final progressAmount = safePoints.clamp(0, _bonusThreshold);
    final missingAmount = _bonusThreshold - progressAmount;
    final progress = progressAmount / _bonusThreshold;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _RewardValue(
                    label: l10n.currentPoints,
                    value: '$safePoints',
                    suffix: 'pts',
                  ),
                ),
                Container(
                  width: 1,
                  height: responsive.value(44, minScale: 0.90),
                  color: colorScheme.primary.withValues(alpha: 0.18),
                ),
                SizedBox(width: responsive.value(AppSpacing.md)),
                Expanded(
                  child: _RewardValue(
                    label: l10n.discountBonuses,
                    value: '$safeBonuses',
                    suffix: safeBonuses == 1 ? 'bono' : 'bonos',
                  ),
                ),
              ],
            ),
            SizedBox(height: responsive.value(AppSpacing.md)),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: responsive.value(7, minScale: 0.94),
                backgroundColor: colorScheme.surface.withValues(alpha: 0.72),
                valueColor: AlwaysStoppedAnimation<Color>(colorScheme.primary),
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.xs)),
            Text(
              safeBonuses > 0
                  ? l10n.availableBonusMessage(safeBonuses)
                  : l10n.missingPointsBonusMessage(missingAmount),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.78),
                fontSize: responsive.text(11.5),
                height: 1.12,
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardValue extends StatelessWidget {
  const _RewardValue({
    required this.label,
    required this.value,
    required this.suffix,
  });

  final String label;
  final String value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.62),
            fontSize: responsive.text(10.5),
            fontVariations: AppTheme.expandedRegular,
          ),
        ),
        SizedBox(height: responsive.value(2, minScale: 0.90)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Flexible(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colorScheme.onSurface,
                  fontSize: responsive.text(28),
                  height: 0.95,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
            SizedBox(width: responsive.value(4, minScale: 0.90)),
            Text(
              suffix,
              maxLines: 1,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.primary,
                fontSize: responsive.text(11),
                fontVariations: AppTheme.medium,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileSettingsDialog extends StatelessWidget {
  const _ProfileSettingsDialog({
    required this.preferencesProvider,
    required this.sessionProvider,
    required this.profileProvider,
  });

  final UserPreferencesProvider preferencesProvider;
  final SessionProvider sessionProvider;
  final ProfileProvider profileProvider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final themeProvider = context.watch<ThemeProvider>();
    final l10n = context.l10n;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.md),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsive.contentMaxWidth(342),
          maxHeight: responsive.height * 0.88,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: theme.modalBorderColor,
              width: responsive.value(4, minScale: 0.94, maxScale: 1.04),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              responsive.value(AppSpacing.sm),
              responsive.value(AppSpacing.sm),
              responsive.value(AppSpacing.sm),
              responsive.value(AppSpacing.md),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _SettingsModalHeader(title: l10n.settings),
                SizedBox(height: responsive.value(AppSpacing.lg)),
                AnimatedBuilder(
                  animation: preferencesProvider,
                  builder: (context, _) {
                    return Center(
                      child: _ProfileSettingsActions(
                        preferencesProvider: preferencesProvider,
                        themeProvider: themeProvider,
                        sessionProvider: sessionProvider,
                        profileProvider: profileProvider,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsModalHeader extends StatelessWidget {
  const _SettingsModalHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(22),
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(4, minScale: 0.94)),
              Container(
                width: responsive.value(138, minScale: 0.90, maxScale: 1.04),
                height: responsive.value(5, minScale: 0.94, maxScale: 1.04),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.70),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          child: SizedBox(
            width: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            height: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              alignment: Alignment.topRight,
              icon: Icon(
                EvaIcons.closeCircleOutline,
                color: colorScheme.primary,
                size: responsive.icon(34),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileSettingsActions extends StatelessWidget {
  const _ProfileSettingsActions({
    required this.preferencesProvider,
    required this.themeProvider,
    required this.sessionProvider,
    required this.profileProvider,
  });

  final UserPreferencesProvider preferencesProvider;
  final ThemeProvider themeProvider;
  final SessionProvider sessionProvider;
  final ProfileProvider profileProvider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    const buttonSize = 52.0;
    final l10n = context.l10n;
    final isUpdatingLanguage = preferencesProvider.isUpdatingLanguage;
    final isUpdatingTheme = preferencesProvider.isUpdatingTheme;
    final hasPendingPreferenceUpdate =
        preferencesProvider.hasPendingPreferenceUpdate;

    void toggleLanguage() {
      unawaited(preferencesProvider.toggleLanguage());
    }

    void toggleTheme() {
      unawaited(preferencesProvider.toggleTheme(themeProvider));
    }

    void logout() {
      Navigator.of(context).pop();
      unawaited(
        profileProvider.logout(
          sessionProvider: sessionProvider,
          preferencesProvider: preferencesProvider,
          themeProvider: themeProvider,
        ),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(260)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _SettingsButtonRow(
            onTap: hasPendingPreferenceUpdate ? null : toggleLanguage,
            button: AppGlassCircleButton(
              size: buttonSize,
              semanticLabel: l10n.changeLanguage,
              onTap: hasPendingPreferenceUpdate ? null : toggleLanguage,
              child: isUpdatingLanguage
                  ? _SettingsProgressIndicator(size: responsive.icon(22))
                  : Image.asset(
                      preferencesProvider.isSpanish
                          ? 'assets/icons/spanish.png'
                          : 'assets/icons/english.png',
                      width: responsive.icon(32),
                      height: responsive.icon(32),
                      fit: BoxFit.contain,
                    ),
            ),
            title: l10n.language,
            subtitle: preferencesProvider.isSpanish
                ? l10n.spanish
                : l10n.english,
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          _SettingsButtonRow(
            onTap: hasPendingPreferenceUpdate ? null : toggleTheme,
            button: AppGlassCircleButton(
              size: buttonSize,
              semanticLabel: l10n.changeTheme,
              onTap: hasPendingPreferenceUpdate ? null : toggleTheme,
              child: isUpdatingTheme
                  ? _SettingsProgressIndicator(size: responsive.icon(22))
                  : Icon(
                      themeProvider.isDarkMode
                          ? Icons.dark_mode_rounded
                          : Icons.wb_sunny_rounded,
                      size: responsive.icon(30),
                    ),
            ),
            title: l10n.theme,
            subtitle: themeProvider.isDarkMode
                ? l10n.darkTheme
                : l10n.lightTheme,
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          _SettingsButtonRow(
            onTap: hasPendingPreferenceUpdate ? null : logout,
            button: AppGlassCircleButton(
              size: buttonSize,
              semanticLabel: l10n.logout,
              onTap: hasPendingPreferenceUpdate ? null : logout,
              child: Icon(Icons.logout_rounded, size: responsive.icon(30)),
            ),
            title: l10n.logout,
            subtitle: l10n.logoutSubtitle,
            textColor: colorScheme.error,
          ),
        ],
      ),
    );
  }
}

class _SettingsButtonRow extends StatelessWidget {
  const _SettingsButtonRow({
    required this.button,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.textColor,
  });

  final Widget button;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnabled = onTap != null;
    final titleColor = isEnabled
        ? textColor ?? colorScheme.onSurface
        : colorScheme.onSurface.withValues(alpha: 0.40);

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.xs),
            vertical: responsive.value(AppSpacing.xs),
          ),
          child: Row(
            children: [
              button,
              SizedBox(width: responsive.value(AppSpacing.md)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: titleColor,
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                    SizedBox(height: responsive.value(2, minScale: 0.90)),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(
                          alpha: isEnabled ? 0.62 : 0.34,
                        ),
                        fontVariations: AppTheme.expandedRegular,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsProgressIndicator extends StatelessWidget {
  const _SettingsProgressIndicator({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return AppLoadingOverlay(size: size, fullScreen: false);
  }
}
