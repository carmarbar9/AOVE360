import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/auth/verify/verify_provider.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_responsive_page.dart';
import 'package:aove360/ui/auth/widgets/auth_brand_header.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class VerifyPage extends StatefulWidget {
  const VerifyPage({super.key});

  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<VerifyProvider>().initialize());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<VerifyProvider>();
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    if (provider.isLoading) {
      return const Scaffold(
        body: AppLoadingOverlay(variant: AppLoadingOverlayVariant.heroBrand),
      );
    }

    return AppResponsivePage(
      child: Column(
        children: [
          const AuthBrandHeader(),
          Text(
            l10n.verificationEmailSent,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              fontSize: responsive.text(24),
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.xl)),
          Text(
            l10n.verificationInstructions,
            textAlign: TextAlign.center,
            style: textTheme.bodyLarge?.copyWith(
              fontSize: responsive.text(17),
              color: colorScheme.primary,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(60, maxScale: 1.0)),
          Text(
            l10n.verificationResendHelp,
            textAlign: TextAlign.center,
            style: textTheme.bodyMedium?.copyWith(
              fontSize: responsive.text(17),
              color: colorScheme.primary,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(28)),
          AppGlassButton(
            onPressed: provider.canResendEmail ? provider.resendEmail : null,
            child: Text(
              provider.resendCooldown > 0
                  ? l10n.resendIn(provider.resendCooldown)
                  : l10n.resendEmail,
              style: TextStyle(color: colorScheme.onSurface),
            ),
          ),
          if (provider.error != null) ...[
            SizedBox(height: responsive.value(AppSpacing.md)),
            Text(
              context.localizedErrorText(provider.error!),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.error,
                fontVariations: AppTheme.medium,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
