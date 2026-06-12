import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthGuard extends StatefulWidget {
  const AuthGuard({
    super.key,
    required this.builder,
    required this.redirectRouteName,
  });

  final WidgetBuilder builder;
  final String redirectRouteName;

  @override
  State<AuthGuard> createState() => _AuthGuardState();
}

class _AuthGuardState extends State<AuthGuard> {
  late final Future<bool> _accessCheck;
  bool _redirectScheduled = false;

  @override
  void initState() {
    super.initState();
    _accessCheck = context.read<SessionProvider>().initSession(
      notifyListenersOnStateChange: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _accessCheck,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const _GuardLoadingPage();
        }

        final canAccess =
            snapshot.data == true && context.read<SessionProvider>().isLoggedIn;

        if (!canAccess) {
          _redirectToLoginOnce();
          return const _GuardLoadingPage();
        }

        return widget.builder(context);
      },
    );
  }

  void _redirectToLoginOnce() {
    if (_redirectScheduled) return;

    _redirectScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      Navigator.pushNamedAndRemoveUntil(
        context,
        widget.redirectRouteName,
        (route) => false,
      );
    });
  }
}

class _GuardLoadingPage extends StatelessWidget {
  const _GuardLoadingPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: AppLoadingOverlay(variant: AppLoadingOverlayVariant.heroBrand),
    );
  }
}
