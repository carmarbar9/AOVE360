import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/base/app_animated_switcher.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/home/admin_home_page.dart';
import 'package:aove360/ui/home/client_home_page.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _hasRequestedInitialization = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_hasRequestedInitialization) return;

    _hasRequestedInitialization = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<HomeProvider>().initialize(context.read<SessionProvider>());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AppAnimatedSwitcher(
      child: _homeContent(provider, responsive, colorScheme, textTheme),
    );
  }

  Widget _homeContent(
    HomeProvider provider,
    AppResponsiveData responsive,
    ColorScheme colorScheme,
    TextTheme textTheme,
  ) {
    if (!provider.isInitialized || provider.isLoading) {
      return const Center(
        key: ValueKey('home-loading'),
        child: AppLoadingOverlay(size: 90, fullScreen: false),
      );
    }

    if (provider.error != null) {
      return Center(
        key: const ValueKey('home-error'),
        child: Padding(
          padding: EdgeInsets.all(responsive.pagePadding),
          child: Text(
            context.localizedErrorText(provider.error!),
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
      );
    }

    if (provider.isAdmin) {
      return const AdminHomePage(key: ValueKey('home-admin'));
    }

    return const ClientHomePage(key: ValueKey('home-client'));
  }
}
