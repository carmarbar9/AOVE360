import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/auth/reset_password/reset_password_provider.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_responsive_page.dart';
import 'package:aove360/ui/base/app_text_form_field.dart';
import 'package:aove360/ui/auth/widgets/auth_brand_header.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(context.read<ResetPasswordProvider>().initialize());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ResetPasswordProvider>();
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
            l10n.changePassword,
            textAlign: TextAlign.center,
            style: textTheme.titleLarge?.copyWith(
              fontSize: responsive.text(24),
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.xl)),
          if (provider.hasInvalidRecoveryLink) ...[
            Text(
              context.localizedErrorText(provider.error ?? ''),
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.error,
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.lg)),
            AppGlassButton(
              onPressed: provider.goToLogin,
              child: Text(
                l10n.backToLogin,
                style: TextStyle(color: colorScheme.onSurface),
              ),
            ),
          ] else ...[
            Form(
              key: provider.formKey,
              child: Column(
                children: [
                  AppTextFormField(
                    controller: provider.passwordController,
                    labelText: l10n.newPassword,
                    isPassword: true,
                    validator: Validator.validatePassword,
                    textInputAction: TextInputAction.next,
                    maxWidth: 326,
                    horizontalMargin: 0,
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                  ),
                  AppTextFormField(
                    controller: provider.confirmPasswordController,
                    labelText: l10n.confirmPassword,
                    isPassword: true,
                    validator: (value) => Validator.validateConfirmPassword(
                      value,
                      provider.passwordController.text,
                    ),
                    textInputAction: TextInputAction.done,
                    maxWidth: 326,
                    horizontalMargin: 0,
                    floatingLabelBehavior: FloatingLabelBehavior.auto,
                  ),
                ],
              ),
            ),
            if (provider.error != null) ...[
              SizedBox(height: responsive.value(AppSpacing.xs)),
              Text(
                context.localizedErrorText(provider.error!),
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.error,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ],
            SizedBox(height: responsive.value(AppSpacing.lg)),
            AppGlassButton(
              onPressed: provider.canSubmit ? provider.updatePassword : null,
              child: provider.isSubmitting
                  ? const AppLoadingOverlay(size: 24, fullScreen: false)
                  : Text(
                      l10n.update,
                      style: TextStyle(color: colorScheme.onSurface),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}
