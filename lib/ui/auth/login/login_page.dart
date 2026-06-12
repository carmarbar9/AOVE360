import 'dart:async';

import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/ui/auth/login/login_provider.dart';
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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with WidgetsBindingObserver {
  LoginProvider? _provider;
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    _isInitialized = true;
    _provider = context.read<LoginProvider>();
    WidgetsBinding.instance.addObserver(this);

    _provider!.initialize(context.read<SessionProvider>());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      unawaited(_provider!.checkInitialSession());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state != AppLifecycleState.resumed || _provider == null) return;

    unawaited(_provider!.handleAppResume());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LoginProvider>();
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final l10n = context.l10n;

    if (provider.isCheckingSession || provider.isLoading) {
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
                  validator: Validator.validateLoginPassword,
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
          SizedBox(height: responsive.value(AppSpacing.sm)),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.forgotPasswordQuestion,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: responsive.text(15),
                  fontVariations: AppTheme.medium,
                ),
              ),
              GestureDetector(
                onTap: provider.sendPasswordResetEmail,
                child: Text(
                  l10n.tapHere,
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: responsive.text(15),
                    color: colorScheme.primary,
                    fontVariations: AppTheme.medium,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.value(AppSpacing.xl)),
          AppGlassButton(
            width: 206,
            height: 44,
            borderRadius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            onPressed: provider.loginWithGoogle,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/google.png',
                  width: responsive.icon(22),
                  height: responsive.icon(22),
                  fit: BoxFit.contain,
                ),
                SizedBox(width: responsive.value(AppSpacing.sm)),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.continueWithGoogle,
                      maxLines: 1,
                      style: textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(13),
                        color: colorScheme.onSurface,
                        fontVariations: AppTheme.expandedRegular,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.lg)),
          AppGlassButton(
            onPressed: provider.login,
            child: Text(
              l10n.login,
              style: TextStyle(color: colorScheme.onSurface),
            ),
          ),
          SizedBox(height: responsive.value(30)),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                l10n.noAccountQuestion,
                style: textTheme.bodyMedium?.copyWith(
                  fontSize: responsive.text(15),
                  fontVariations: AppTheme.medium,
                ),
              ),
              GestureDetector(
                onTap: provider.goToRegister,
                child: Text(
                  l10n.registerCta,
                  style: textTheme.bodyMedium?.copyWith(
                    fontSize: responsive.text(15),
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
