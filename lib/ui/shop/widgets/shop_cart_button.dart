import 'dart:async';

import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_empty_state.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/shop/widgets/shop_checkout_modal.dart';
import 'package:aove360/ui/shop/widgets/shop_formatters.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopCartButton extends StatelessWidget {
  const ShopCartButton({super.key, required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppGlassCircleButton(
          semanticLabel: context.l10n.openCart,
          onTap: () => _showCartDialog(context),
          size: 50,
          showShadow: false,
          child: Icon(EvaIcons.shoppingCartOutline, size: responsive.icon(27)),
        ),
        if (provider.productCartItemCount > 0)
          Positioned(
            right: -1,
            top: -3,
            child: Container(
              width: responsive.value(22, minScale: 0.94, maxScale: 1.04),
              height: responsive.value(22, minScale: 0.94, maxScale: 1.04),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: Text(
                provider.productCartItemCount > 9
                    ? '9+'
                    : '${provider.productCartItemCount}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.white,
                  fontSize: responsive.text(9.5),
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _showCartDialog(BuildContext context) {
    final provider = context.read<ShopProvider>();
    final profileProvider = context.read<ProfileProvider>();
    final sessionProvider = context.read<SessionProvider>();
    final preferencesProvider = context.read<UserPreferencesProvider>();

    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: provider),
            ChangeNotifierProvider.value(value: profileProvider),
            ChangeNotifierProvider.value(value: sessionProvider),
            ChangeNotifierProvider.value(value: preferencesProvider),
          ],
          child: const _CartDialog(),
        ),
      ),
    );
  }
}

class _CartDialog extends StatelessWidget {
  const _CartDialog();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.md),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsive.contentMaxWidth(360),
          maxHeight: responsive.height * 0.82,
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
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  responsive.value(AppSpacing.md),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.xs),
                ),
                child: _CartHeader(itemCount: provider.productCartItemCount),
              ),
              Expanded(child: _CartItemsList(provider: provider)),
              _CartSummary(provider: provider),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.itemCount});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            context.l10n.cartTitle(itemCount),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: responsive.text(22),
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            EvaIcons.closeCircleOutline,
            color: colorScheme.primary,
            size: responsive.icon(34),
          ),
        ),
      ],
    );
  }
}

class _CartItemsList extends StatelessWidget {
  const _CartItemsList({required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    if (provider.isLoadingCart) {
      return const Center(
        child: AppLoadingOverlay(size: 70, fullScreen: false),
      );
    }

    if (provider.productCartItems.isEmpty) {
      return AppEmptyState(
        icon: EvaIcons.shoppingCartOutline,
        title: context.l10n.emptyCartTitle,
        message: context.l10n.emptyCartMessage,
        compact: true,
      );
    }

    return AppScrollbar(
      right: 2,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.md),
          vertical: responsive.value(AppSpacing.sm),
        ),
        itemCount: provider.productCartItems.length,
        separatorBuilder: (_, __) => Divider(
          height: responsive.value(AppSpacing.md),
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
        ),
        itemBuilder: (context, index) {
          return _CartItemRow(item: provider.productCartItems[index]);
        },
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final ProductCartItemModel item;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final availabilityMessage = provider.productCartItemAvailabilityMessage(
      item,
    );
    final isUnavailable = availabilityMessage != null;

    return Opacity(
      opacity: isUnavailable ? 0.72 : 1,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox.square(
              dimension: responsive.value(52, minScale: 0.94, maxScale: 1.04),
              child: AppCachedImage(
                url: item.product.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SizedBox(width: responsive.value(AppSpacing.sm)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.localizedName(isEnglish),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontVariations: AppTheme.medium,
                  ),
                ),
                if (item.options.isNotEmpty)
                  Text(
                    item.localizedConfigurationSummary(isEnglish),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.62),
                      fontSize: responsive.text(11),
                      height: 1.08,
                      fontVariations: AppTheme.expandedRegular,
                    ),
                  ),
                if (availabilityMessage != null)
                  Text(
                    context.l10n.unavailable,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                      fontSize: responsive.text(11),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                Text(
                  formatShopCurrency(item.totalPrice),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isUnavailable
                        ? colorScheme.onSurface.withValues(alpha: 0.54)
                        : colorScheme.primary,
                    fontVariations: AppTheme.expandedRegular,
                  ),
                ),
              ],
            ),
          ),
          _QuantityButton(
            icon: EvaIcons.minus,
            onTap: provider.isUpdatingCart
                ? null
                : () => unawaited(
                    provider.updateProductCartItemQuantity(
                      item,
                      item.quantity - 1,
                    ),
                  ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.value(AppSpacing.xs),
            ),
            child: Text(
              '${item.quantity}',
              style: theme.textTheme.labelLarge?.copyWith(
                fontVariations: AppTheme.medium,
              ),
            ),
          ),
          _QuantityButton(
            icon: EvaIcons.plus,
            onTap: provider.isUpdatingCart || isUnavailable
                ? null
                : () => unawaited(
                    provider.updateProductCartItemQuantity(
                      item,
                      item.quantity + 1,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return SizedBox.square(
      dimension: responsive.value(30, minScale: 0.94, maxScale: 1.04),
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: responsive.icon(18)),
      ),
    );
  }
}

class _CartSummary extends StatelessWidget {
  const _CartSummary({required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final availabilityError = provider.cartAvailabilityError;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: colorScheme.primary.withValues(alpha: 0.18)),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          responsive.value(AppSpacing.md),
          responsive.value(AppSpacing.sm),
          responsive.value(AppSpacing.md),
          responsive.value(AppSpacing.md),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SummaryRow(
              label: context.l10n.subtotal,
              value: formatShopCurrency(provider.subtotal),
            ),
            _SummaryRow(
              label: context.l10n.shipping,
              value: provider.hasShippingCost
                  ? formatShopCurrency(provider.currentShippingCost)
                  : context.l10n.free,
            ),
            _BonusRow(provider: provider),
            if (provider.discountAmount > 0)
              _SummaryRow(
                label: context.l10n.bonusPercent(
                  ShopProvider.discountBonusPercent,
                ),
                value: '-${formatShopCurrency(provider.discountAmount)}',
              ),
            _SummaryRow(
              label: context.l10n.points,
              value: context.l10n.pointsValue(provider.pointsToEarn),
            ),
            Divider(color: colorScheme.primary.withValues(alpha: 0.18)),
            _SummaryRow(
              label: context.l10n.total,
              value: formatShopCurrency(provider.finalPrice),
              isStrong: true,
            ),
            if (availabilityError != null) ...[
              SizedBox(height: responsive.value(AppSpacing.xs)),
              Text(
                context.localizedErrorText(availabilityError),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.error,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ],
            SizedBox(height: responsive.value(AppSpacing.sm)),
            AppGlassButton(
              onPressed: !provider.canCheckout
                  ? null
                  : () => _showCheckoutModal(context, provider),
              width: 220,
              height: 42,
              borderRadius: 99,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      context.l10n.finishOrder,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurface,
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                    SizedBox(width: responsive.value(AppSpacing.xs)),
                    Icon(
                      EvaIcons.arrowForwardOutline,
                      size: responsive.icon(18),
                      color: colorScheme.primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCheckoutModal(BuildContext context, ShopProvider provider) {
    final profileProvider = context.read<ProfileProvider>();
    final sessionProvider = context.read<SessionProvider>();
    final preferencesProvider = context.read<UserPreferencesProvider>();

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: provider),
            ChangeNotifierProvider.value(value: profileProvider),
            ChangeNotifierProvider.value(value: sessionProvider),
            ChangeNotifierProvider.value(value: preferencesProvider),
          ],
          child: const ShopCheckoutModal(),
        ),
      ),
    );
  }
}

class _BonusRow extends StatelessWidget {
  const _BonusRow({required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (provider.availableDiscountBonuses <= 0) {
      return _SummaryRow(
        label: context.l10n.bonusPercent(ShopProvider.discountBonusPercent),
        value: provider.productCartItems.isEmpty
            ? '-'
            : context.l10n.unavailable,
      );
    }

    final remainingBonuses =
        provider.availableDiscountBonuses - (provider.useDiscountBonus ? 1 : 0);

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(4)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.l10n.useBonusPercent(ShopProvider.discountBonusPercent),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: responsive.text(13),
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ),
          Text(
            '$remainingBonuses',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(width: responsive.value(AppSpacing.xs)),
          Switch.adaptive(
            value: provider.useDiscountBonus,
            onChanged: provider.canUseDiscountBonus
                ? provider.setUseDiscountBonus
                : null,
            activeThumbColor: colorScheme.primary,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isStrong = false,
  });

  final String label;
  final String value;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);

    final style = theme.textTheme.bodyMedium?.copyWith(
      fontSize: responsive.text(isStrong ? 15 : 13),
      fontVariations: isStrong ? AppTheme.medium : AppTheme.expandedRegular,
    );

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(4)),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style),
        ],
      ),
    );
  }
}
