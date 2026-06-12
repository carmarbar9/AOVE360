import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/auth/register/register_provider.dart';
import 'package:aove360/ui/auth/widgets/auth_brand_header.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_responsive_page.dart';
import 'package:aove360/ui/base/app_text_form_field.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RegisterProvider>();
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
          Form(
            key: provider.formKey,
            child: Column(
              children: [
                AppTextFormField(
                  controller: provider.emailController,
                  labelText: l10n.email,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validator.validateEmail,
                  textInputAction: TextInputAction.next,
                  maxWidth: 326,
                  horizontalMargin: 0,
                  floatingLabelBehavior: FloatingLabelBehavior.auto,
                ),
                AppTextFormField(
                  controller: provider.passwordController,
                  labelText: l10n.password,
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
              ],
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.lg)),
          AppGlassButton(
            onPressed: provider.register,
            child: Text(
              l10n.register,
              style: TextStyle(color: colorScheme.onSurface),
            ),
          ),
          SizedBox(height: responsive.value(30)),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.alreadyHaveAccountQuestion,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: responsive.text(16),
                  fontVariations: AppTheme.medium,
                ),
              ),
              GestureDetector(
                onTap: provider.goToLogin,
                child: Text(
                  l10n.loginCta,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: responsive.text(16),
                    color: colorScheme.primary,
                    fontVariations: AppTheme.medium,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
