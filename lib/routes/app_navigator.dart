import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

enum AppSnackBarType { info, success, error }

class AppNavigator {
  AppNavigator._();

  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static Future<void> pushNamedAndRemoveUntil(
    String routeName, {
    RoutePredicate predicate = _removeAllRoutes,
  }) async {
    final navigator = key.currentState;
    if (navigator == null) return;

    await navigator.pushNamedAndRemoveUntil(routeName, predicate);
  }

  static Future<void> pushNamed(String routeName) async {
    final navigator = key.currentState;
    if (navigator == null) return;

    await navigator.pushNamed(routeName);
  }

  static void showSnackBar(
    String message, {
    AppSnackBarType type = AppSnackBarType.info,
  }) {
    final messenger = scaffoldMessengerKey.currentState;
    if (messenger == null) return;
    final context = messenger.context;
    final localizedMessage = context.localizedErrorText(message);
    final bottomPadding = MediaQuery.paddingOf(context).bottom;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          backgroundColor: AppColors.transparent,
          padding: EdgeInsets.zero,
          margin: EdgeInsets.fromLTRB(
            AppSpacing.md,
            0,
            AppSpacing.md,
            bottomPadding + AppSpacing.md,
          ),
          duration: type == AppSnackBarType.error
              ? const Duration(seconds: 5)
              : const Duration(seconds: 3),
          dismissDirection: DismissDirection.horizontal,
          content: _AppSnackBarContent(
            message: localizedMessage,
            type: type,
            onClose: messenger.hideCurrentSnackBar,
          ),
        ),
      );
  }

  static void closePopupRoutes() {
    final navigator = key.currentState;
    if (navigator == null) return;

    navigator.popUntil((route) => route is! PopupRoute);
  }

  static bool _removeAllRoutes(Route<dynamic> route) => false;
}

class _AppSnackBarContent extends StatelessWidget {
  const _AppSnackBarContent({
    required this.message,
    required this.type,
    required this.onClose,
  });

  final String message;
  final AppSnackBarType type;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = _accentColor(theme, colorScheme);
    final surfaceColor = Color.alphaBlend(
      accentColor.withValues(
        alpha: theme.brightness == Brightness.dark ? 0.12 : 0.06,
      ),
      colorScheme.surface,
    );
    final borderColor = accentColor.withValues(
      alpha: theme.brightness == Brightness.dark ? 0.42 : 0.26,
    );

    return Material(
      color: AppColors.transparent,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: surfaceColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.38 : 0.16,
              ),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(color: accentColor),
                  child: const SizedBox(width: 5),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
                  ),
                  child: _StatusIcon(color: accentColor, icon: _icon),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.sm,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        message,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface,
                          height: 1.25,
                          fontVariations: type == AppSnackBarType.error
                              ? AppTheme.medium
                              : AppTheme.expandedRegular,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  constraints: const BoxConstraints.tightFor(
                    width: 40,
                    height: 40,
                  ),
                  padding: EdgeInsets.zero,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 19,
                    color: colorScheme.onSurface.withValues(alpha: 0.68),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData get _icon {
    return switch (type) {
      AppSnackBarType.success => Icons.check_rounded,
      AppSnackBarType.error => Icons.priority_high_rounded,
      AppSnackBarType.info => Icons.info_outline_rounded,
    };
  }

  Color _accentColor(ThemeData theme, ColorScheme colorScheme) {
    return switch (type) {
      AppSnackBarType.success => theme.successColor,
      AppSnackBarType.error => colorScheme.error,
      AppSnackBarType.info => colorScheme.primary,
    };
  }
}

class _StatusIcon extends StatelessWidget {
  const _StatusIcon({required this.color, required this.icon});

  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }
}
