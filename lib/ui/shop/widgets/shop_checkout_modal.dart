import 'dart:async';

import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/app_deep_link_service.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/shop/widgets/shop_formatters.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:aove360/utils/validators.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ShopCheckoutModal extends StatefulWidget {
  const ShopCheckoutModal({super.key});

  @override
  State<ShopCheckoutModal> createState() => _ShopCheckoutModalState();
}

class _ShopCheckoutModalState extends State<ShopCheckoutModal>
    with WidgetsBindingObserver {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _fullNameController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _provinceController;
  late final TextEditingController _countryController;
  late final TextEditingController _phoneController;
  bool _isSubmitting = false;
  bool _isLeavingForPayment = false;
  String? _error;
  StreamSubscription<Uri>? _paymentLinkSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final provider = context.read<ShopProvider>();
    _fullNameController = TextEditingController();
    _emailController = TextEditingController(text: provider.userEmail ?? '');
    _addressController = TextEditingController();
    _cityController = TextEditingController();
    _postalCodeController = TextEditingController();
    _provinceController = TextEditingController();
    _countryController = TextEditingController(
      text: ShopProvider.defaultOrderCountry,
    );
    _phoneController = TextEditingController();
    _paymentLinkSubscription = AppDeepLinkService.instance.links.listen(
      _handlePaymentDeepLink,
      onError: (_) {},
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fullNameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _postalCodeController.dispose();
    _provinceController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    _paymentLinkSubscription?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isLeavingForPayment || state != AppLifecycleState.resumed) return;

    _isLeavingForPayment = false;
    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLocked = provider.isCreatingOrder || _isSubmitting;
    final cartAvailabilityError = provider.cartAvailabilityError;
    final visibleError = _error ?? cartAvailabilityError;
    final l10n = context.l10n;

    return PopScope(
      canPop: !isLocked,
      child: AppLoadingOverlay(
        isVisible: _isSubmitting,
        variant: AppLoadingOverlayVariant.heroBrand,
        child: Dialog(
          insetPadding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.md),
            vertical: responsive.value(AppSpacing.lg),
          ),
          backgroundColor: AppColors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: responsive.contentMaxWidth(370),
              maxHeight: responsive.height * 0.88,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: theme.modalBorderColor,
                  width: responsive.value(4, minScale: 0.94, maxScale: 1.04),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.md),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _CheckoutHeader(isLocked: isLocked),
                      SizedBox(height: responsive.value(AppSpacing.md)),
                      _CheckoutTotal(provider: provider),
                      SizedBox(height: responsive.value(AppSpacing.md)),
                      _CheckoutTextField(
                        controller: _fullNameController,
                        labelText: l10n.fullName,
                        validator: Validator.validateCheckoutFullName,
                        textInputAction: TextInputAction.next,
                      ),
                      _CheckoutTextField(
                        controller: _emailController,
                        labelText: l10n.email,
                        keyboardType: TextInputType.emailAddress,
                        validator: Validator.validateEmail,
                        textInputAction: TextInputAction.next,
                      ),
                      _CheckoutTextField(
                        controller: _addressController,
                        labelText: l10n.address,
                        validator: Validator.validateCheckoutAddress,
                        textInputAction: TextInputAction.next,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _CheckoutTextField(
                              controller: _cityController,
                              labelText: l10n.city,
                              validator: Validator.validateCheckoutCity,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                          SizedBox(width: responsive.value(AppSpacing.sm)),
                          Expanded(
                            child: _CheckoutTextField(
                              controller: _postalCodeController,
                              labelText: l10n.postalCodeShort,
                              keyboardType: TextInputType.number,
                              validator: Validator.validateCheckoutPostalCode,
                              textInputAction: TextInputAction.next,
                            ),
                          ),
                        ],
                      ),
                      _CheckoutTextField(
                        controller: _provinceController,
                        labelText: l10n.province,
                        validator: Validator.validateCheckoutProvince,
                        textInputAction: TextInputAction.next,
                      ),
                      _CheckoutTextField(
                        controller: _countryController,
                        labelText: l10n.country,
                        validator: Validator.validateCheckoutCountry,
                        textInputAction: TextInputAction.next,
                      ),
                      _CheckoutTextField(
                        controller: _phoneController,
                        labelText: l10n.phone,
                        keyboardType: TextInputType.phone,
                        validator: Validator.validateCheckoutPhone,
                        textInputAction: TextInputAction.done,
                      ),
                      if (visibleError != null) ...[
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                        Text(
                          context.localizedErrorText(visibleError),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.error,
                            fontVariations: AppTheme.medium,
                          ),
                        ),
                      ],
                      SizedBox(height: responsive.value(AppSpacing.md)),
                      AppGlassButton(
                        onPressed: isLocked || cartAvailabilityError != null
                            ? null
                            : _submit,
                        width: 230,
                        height: 44,
                        borderRadius: 99,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        child: isLocked
                            ? AppLoadingOverlay(
                                size: responsive.icon(22),
                                fullScreen: false,
                              )
                            : FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.confirmOrder,
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: colorScheme.onSurface,
                                            fontVariations: AppTheme.medium,
                                          ),
                                    ),
                                    SizedBox(
                                      width: responsive.value(AppSpacing.xs),
                                    ),
                                    Icon(
                                      EvaIcons.checkmarkCircle2,
                                      size: responsive.icon(19),
                                      color: colorScheme.primary,
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _error = null;
      _isSubmitting = true;
    });
    final provider = context.read<ShopProvider>();
    final result = await provider.createOrder(
      ShopCheckoutFormData(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        province: _provinceController.text.trim(),
        country: _countryController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
      ),
    );

    if (!mounted) return;

    switch (result) {
      case BaseResultSuccess(data: final paymentSession):
        final checkoutUri = Uri.tryParse(paymentSession.checkoutUrl);
        if (checkoutUri == null) {
          setState(() {
            _error = context.l10n.paymentGatewayError;
            _isSubmitting = false;
          });
          AppNavigator.showSnackBar(
            context.l10n.paymentGatewayError,
            type: AppSnackBarType.error,
          );
          return;
        }

        _isLeavingForPayment = true;
        final didLaunch = await launchUrl(
          checkoutUri,
          mode: LaunchMode.externalApplication,
        );
        if (!mounted) return;
        if (!didLaunch) {
          _isLeavingForPayment = false;
          setState(() {
            _error = context.l10n.paymentGatewayError;
            _isSubmitting = false;
          });
          AppNavigator.showSnackBar(
            context.l10n.paymentGatewayError,
            type: AppSnackBarType.error,
          );
          return;
        }
      case BaseResultError(:final message):
        setState(() {
          _error = message;
          _isSubmitting = false;
        });
        AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
    }
  }

  void _handlePaymentDeepLink(Uri uri) {
    if (uri.scheme != 'aove360' || uri.host != 'payment') return;

    final path = uri.pathSegments.isEmpty ? '' : uri.pathSegments.first;
    if (path != 'success' && path != 'cancel') return;

    _isLeavingForPayment = false;
    _closeCheckoutStack();
  }

  void _closeCheckoutStack() {
    if (!mounted) return;

    AppNavigator.closePopupRoutes();
  }
}

class _CheckoutHeader extends StatelessWidget {
  const _CheckoutHeader({required this.isLocked});

  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.shippingData,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: responsive.text(22),
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
        IconButton(
          onPressed: isLocked ? null : () => Navigator.of(context).pop(),
          icon: Icon(
            EvaIcons.closeCircleOutline,
            color: colorScheme.primary,
            size: responsive.icon(32),
          ),
        ),
      ],
    );
  }
}

class _CheckoutTotal extends StatelessWidget {
  const _CheckoutTotal({required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                context.l10n.totalToPay,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
            ),
            Text(
              formatShopCurrency(provider.finalPrice),
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
                fontVariations: AppTheme.medium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckoutTextField extends StatelessWidget {
  const _CheckoutTextField({
    required this.controller,
    required this.labelText,
    required this.validator,
    this.keyboardType,
    this.textInputAction,
  });

  final TextEditingController controller;
  final String labelText;
  final String? Function(String?) validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.sm)),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        style: theme.textTheme.bodyMedium?.copyWith(
          fontVariations: AppTheme.expandedRegular,
        ),
        decoration: InputDecoration(
          labelText: labelText,
          fillColor: colorScheme.secondary.withValues(alpha: 0.30),
          filled: true,
          contentPadding: EdgeInsets.all(responsive.value(AppSpacing.md)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.24),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: colorScheme.primary.withValues(alpha: 0.16),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
          ),
        ),
      ),
    );
  }
}
