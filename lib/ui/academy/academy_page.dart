import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/academy/admin_academy_page.dart';
import 'package:aove360/ui/academy/academy_provider.dart';
import 'package:aove360/ui/academy/client_academy_page.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AcademyPage extends StatefulWidget {
  const AcademyPage({super.key});

  @override
  State<AcademyPage> createState() => _AcademyPageState();
}

class _AcademyPageState extends State<AcademyPage> {
  bool _hasRequestedInitialization = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_hasRequestedInitialization) return;

    _hasRequestedInitialization = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<AcademyProvider>().initialize(
        context.read<SessionProvider>(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AcademyProvider>();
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
      return const AdminAcademyPage();
    }

    return const ClientAcademyPage();
  }
}
