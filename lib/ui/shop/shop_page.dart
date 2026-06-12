import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/shop/admin_shop_page.dart';
import 'package:aove360/ui/shop/client_shop_page.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  bool _hasRequestedInitialization = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_hasRequestedInitialization) return;

    _hasRequestedInitialization = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ShopProvider>().initialize(context.read<SessionProvider>());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (!provider.isInitialized || provider.isLoading) {
      return const Center(
        child: AppLoadingOverlay(size: 90, fullScreen: false),
      );
    }

    if (provider.error != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(responsive.pagePadding),
          child: Text(
            context.localizedErrorText(provider.error!),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
      );
    }

    if (provider.isAdmin) {
      return const AdminShopPage();
    }

    return const ClientShopPage();
  }
}
