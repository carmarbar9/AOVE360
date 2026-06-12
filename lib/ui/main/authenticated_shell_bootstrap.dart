import 'dart:async';

import 'package:aove360/data/services/app_deep_link_service.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/main/app_main_shell_provider.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthenticatedShellBootstrap extends StatefulWidget {
  const AuthenticatedShellBootstrap({super.key, required this.child});

  final Widget child;

  @override
  State<AuthenticatedShellBootstrap> createState() =>
      _AuthenticatedShellBootstrapState();
}

class _AuthenticatedShellBootstrapState
    extends State<AuthenticatedShellBootstrap> {
  StreamSubscription<Uri>? _deepLinkSubscription;
  String? _lastHandledPaymentLink;
  String? _pendingPaymentRedirectPath;
  bool _isHandlingPaymentRedirect = false;
  bool _isInitializingPreferences = false;

  @override
  void initState() {
    super.initState();
    _deepLinkSubscription = AppDeepLinkService.instance.links.listen(
      _handleDeepLink,
      onError: (_) {},
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final pendingLink = AppDeepLinkService.instance.takePendingPaymentLink();
      if (pendingLink != null) _handleDeepLink(pendingLink);
    });
  }

  @override
  void dispose() {
    _deepLinkSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUserPreferencesIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final sessionProvider = context.watch<SessionProvider>();
    final themeProvider = context.watch<ThemeProvider>();
    final preferencesProvider = context.watch<UserPreferencesProvider>();
    final userId = sessionProvider.profile?.id;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_processPendingPaymentRedirect());
    });

    if (sessionProvider.isLoading ||
        preferencesProvider.isLoading ||
        _isInitializingPreferences ||
        _pendingPaymentRedirectPath != null ||
        _isHandlingPaymentRedirect ||
        !preferencesProvider.hasLoadedFor(userId) ||
        !_hasAppliedTheme(context, themeProvider.themeMode)) {
      return const Scaffold(
        body: AppLoadingOverlay(variant: AppLoadingOverlayVariant.heroBrand),
      );
    }

    return widget.child;
  }

  bool _hasAppliedTheme(BuildContext context, ThemeMode themeMode) {
    final brightness = Theme.of(context).brightness;

    switch (themeMode) {
      case ThemeMode.dark:
        return brightness == Brightness.dark;
      case ThemeMode.light:
        return brightness == Brightness.light;
      case ThemeMode.system:
        return true;
    }
  }

  void _loadUserPreferencesIfNeeded() {
    final sessionProvider = context.read<SessionProvider>();
    final preferencesProvider = context.read<UserPreferencesProvider>();
    final themeProvider = context.read<ThemeProvider>();
    final userId = sessionProvider.profile?.id;

    if (_isInitializingPreferences ||
        preferencesProvider.hasLoadedFor(userId)) {
      return;
    }

    _isInitializingPreferences = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(_loadUserPreferences(sessionProvider, themeProvider));
    });
  }

  Future<void> _loadUserPreferences(
    SessionProvider sessionProvider,
    ThemeProvider themeProvider,
  ) async {
    try {
      await context.read<UserPreferencesProvider>().initialize(
        sessionProvider,
        themeProvider,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isInitializingPreferences = false;
        });
      }
    }
  }

  void _handleDeepLink(Uri uri) {
    if (uri.scheme != 'aove360' || uri.host != 'payment') return;

    final path = uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;
    if (path != 'success' && path != 'cancel') return;

    final normalizedLink = uri.toString();
    if (_lastHandledPaymentLink == normalizedLink) return;
    _lastHandledPaymentLink = normalizedLink;

    setState(() {
      _pendingPaymentRedirectPath = path;
    });
    unawaited(_processPendingPaymentRedirect());
  }

  Future<void> _processPendingPaymentRedirect() async {
    if (!mounted || _isHandlingPaymentRedirect) return;

    final path = _pendingPaymentRedirectPath;
    if (path == null) return;

    final sessionProvider = context.read<SessionProvider>();
    final preferencesProvider = context.read<UserPreferencesProvider>();
    if (sessionProvider.isLoading ||
        preferencesProvider.isLoading ||
        _isInitializingPreferences ||
        !preferencesProvider.hasLoadedFor(sessionProvider.profile?.id)) {
      return;
    }

    setState(() {
      _pendingPaymentRedirectPath = null;
      _isHandlingPaymentRedirect = true;
    });
    AppNavigator.closePopupRoutes();
    final l10n = context.l10n;

    try {
      if (path == 'cancel') {
        context.read<AppMainShellProvider>().setCurrentItem(AppNavItem.shop);
        AppNavigator.showSnackBar(l10n.paymentCanceled);
        return;
      }

      AppNavigator.showSnackBar(
        l10n.paymentConfirmedUpdatingOrder,
        type: AppSnackBarType.success,
      );

      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (!mounted) return;

      await Future.wait([
        context.read<ShopProvider>().refresh(),
        context.read<ProfileProvider>().refreshForSession(sessionProvider),
      ]);

      if (!mounted) return;
      context.read<AppMainShellProvider>().setCurrentItem(AppNavItem.profile);
      AppNavigator.showSnackBar(
        l10n.orderCompletedSuccessfully,
        type: AppSnackBarType.success,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isHandlingPaymentRedirect = false;
        });
      } else {
        _isHandlingPaymentRedirect = false;
      }
    }
  }
}
