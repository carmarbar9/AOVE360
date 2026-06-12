import 'dart:async';

import 'package:aove360/providers/app_bootstrap_provider.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:aove360/ui/splash/splash_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, this.waitForAuthCallback = false});

  final bool waitForAuthCallback;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  SplashProvider? _splashProvider;
  bool _hasStartedSplashInitialization = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_splashProvider == null) {
      _splashProvider = context.read<SplashProvider>();
      _splashProvider!.addListener(_handleSplashStateChanged);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _initializeSplashWhenAppIsReady();
    });
  }

  @override
  void dispose() {
    _splashProvider?.removeListener(_handleSplashStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bootstrap = context.watch<AppBootstrapProvider>();
    final bootstrapError = bootstrap.error;

    if (bootstrapError != null) {
      final theme = Theme.of(context);
      final responsive = context.responsive;

      return Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(responsive.pagePadding),
            child: Text(
              bootstrapError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontVariations: AppTheme.medium,
              ),
            ),
          ),
        ),
      );
    }

    return const Scaffold(
      body: AppLoadingOverlay(variant: AppLoadingOverlayVariant.heroBrand),
    );
  }

  void _initializeSplashWhenAppIsReady() {
    if (_hasStartedSplashInitialization || _splashProvider == null) return;

    _hasStartedSplashInitialization = true;

    unawaited(_initializeSplashAfterBootstrap());
  }

  Future<void> _initializeSplashAfterBootstrap() async {
    await context.read<AppBootstrapProvider>().initialize();
    if (!mounted) return;

    final bootstrap = context.read<AppBootstrapProvider>();
    if (!bootstrap.isReady) return;

    await _splashProvider!.initialize(
      sessionProvider: context.read<SessionProvider>(),
      waitForAuthCallback: widget.waitForAuthCallback,
    );
  }

  void _handleSplashStateChanged() {
    if (!mounted || _splashProvider == null) return;

    final destination = _splashProvider!.destination;
    if (destination == null) return;

    final routeName = switch (destination) {
      SplashDestination.login => AppRoutes.login,
      SplashDestination.home => AppRoutes.home,
      SplashDestination.resetPassword => AppRoutes.resetPassword,
    };

    Navigator.pushNamedAndRemoveUntil(context, routeName, (route) => false);
  }
}
