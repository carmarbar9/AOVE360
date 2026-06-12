import 'dart:async';

import 'package:aove360/data/models/entities/experience_cart_item_model.dart';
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
import 'package:aove360/ui/shop/widgets/shop_experience_checkout_modal.dart';
import 'package:aove360/ui/shop/widgets/shop_formatters.dart';
import 'package:aove360/ui/shop/widgets/shop_modal_select_dialog.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ShopExperienceCartButton extends StatelessWidget {
  const ShopExperienceCartButton({super.key, required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppGlassCircleButton(
          semanticLabel: context.l10n.openExperienceCart,
          onTap: () => _showCartDialog(context),
          size: 50,
          showShadow: false,
          child: Icon(EvaIcons.shoppingCartOutline, size: responsive.icon(27)),
        ),
        if (provider.experienceCartItemCount > 0)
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
                provider.experienceCartItemCount > 9
                    ? '9+'
                    : '${provider.experienceCartItemCount}',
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
          child: const _ExperienceCartDialog(),
        ),
      ),
    );
  }
}

class _ExperienceCartDialog extends StatelessWidget {
  const _ExperienceCartDialog();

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
                child: _CartHeader(count: provider.experienceCartItemCount),
              ),
              Expanded(child: _CartItems(provider: provider)),
              _CartSummary(provider: provider),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartHeader extends StatelessWidget {
  const _CartHeader({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: Text(
            l10n.reservationsTitle(count),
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

class _CartItems extends StatelessWidget {
  const _CartItems({required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    if (provider.isLoadingCart) {
      return const Center(
        child: AppLoadingOverlay(size: 70, fullScreen: false),
      );
    }

    if (provider.experienceCartItems.isEmpty) {
      final l10n = context.l10n;
      return AppEmptyState(
        icon: EvaIcons.shoppingCartOutline,
        title: l10n.emptyReservationsTitle,
        message: l10n.emptyReservationsMessage,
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
        itemCount: provider.experienceCartItems.length,
        separatorBuilder: (_, __) => Divider(
          height: responsive.value(AppSpacing.md),
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
        ),
        itemBuilder: (context, index) {
          return _CartItemRow(item: provider.experienceCartItems[index]);
        },
      ),
    );
  }
}

class _CartItemRow extends StatelessWidget {
  const _CartItemRow({required this.item});

  final ExperienceCartItemModel item;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final availabilityMessage = provider.experienceCartItemAvailabilityMessage(
      item,
    );
    final peopleValues = provider.selectablePeopleCounts(
      experience: item.experience,
      experienceDateId: item.experienceDateId,
      excludeCartItemId: item.id,
    );

    return Opacity(
      opacity: availabilityMessage == null ? 1 : 0.72,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AppCachedImage(
              url: item.experience.imageUrls.isEmpty
                  ? ''
                  : item.experience.imageUrls.first,
              width: responsive.value(52, minScale: 0.94, maxScale: 1.04),
              height: responsive.value(52, minScale: 0.94, maxScale: 1.04),
              fit: BoxFit.cover,
            ),
          ),
          SizedBox(width: responsive.value(AppSpacing.sm)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.experience.localizedName(isEnglish),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontVariations: AppTheme.medium,
                  ),
                ),
                Text(
                  DateFormat(
                    'dd/MM/yyyy HH:mm',
                  ).format(item.experienceDate.dateTime),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.62),
                  ),
                ),
                if (availabilityMessage != null)
                  Text(
                    context.localizedErrorText(availabilityMessage),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                      fontSize: responsive.text(10.5),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                Text(
                  formatShopCurrency(item.subtotal),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.primary,
                    fontVariations: AppTheme.medium,
                  ),
                ),
              ],
            ),
          ),
          _PeopleCountSelect(
            values: peopleValues,
            selectedValue: peopleValues.contains(item.peopleCount)
                ? item.peopleCount
                : null,
            isEnabled: !provider.isUpdatingCart && peopleValues.isNotEmpty,
            onSelected: (value) => unawaited(
              provider.updateExperienceCartItemPeopleCount(item, value),
            ),
          ),
          IconButton(
            onPressed: provider.isUpdatingCart
                ? null
                : () => unawaited(provider.removeExperienceCartItem(item)),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: colorScheme.primary,
              size: responsive.icon(22),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeopleCountSelect extends StatelessWidget {
  const _PeopleCountSelect({
    required this.values,
    required this.selectedValue,
    required this.isEnabled,
    required this.onSelected,
  });

  final List<int> values;
  final int? selectedValue;
  final bool isEnabled;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final value = selectedValue;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: isEnabled && value != null
            ? () => _showPeopleDialog(context, value)
            : null,
        child: Container(
          height: responsive.value(38, minScale: 0.94),
          constraints: BoxConstraints(
            minWidth: responsive.value(56, minScale: 0.94),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.xs),
          ),
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.24),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value?.toString() ?? '-',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(width: responsive.value(2, minScale: 0.90)),
              Icon(
                EvaIcons.chevronDown,
                color: colorScheme.primary,
                size: responsive.icon(18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPeopleDialog(BuildContext context, int value) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => ShopModalSelectDialog<int>(
        title: l10n.selectPeople,
        selectedValue: value,
        options: [
          for (final people in values)
            ShopModalSelectOption(
              value: people,
              label: l10n.peopleCount(people),
            ),
        ],
        onSelected: (selectedValue) {
          onSelected(selectedValue);
          Navigator.of(dialogContext).pop();
        },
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
    final l10n = context.l10n;
    final availabilityError = provider.experienceCartAvailabilityError;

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
              label: l10n.subtotal,
              value: formatShopCurrency(provider.experienceSubtotal),
            ),
            _SummaryRow(label: l10n.shipping, value: l10n.notApplicable),
            _BonusRow(provider: provider),
            if (provider.experienceDiscountAmount > 0)
              _SummaryRow(
                label: l10n.bonusPercent(ShopProvider.discountBonusPercent),
                value:
                    '-${formatShopCurrency(provider.experienceDiscountAmount)}',
              ),
            _SummaryRow(
              label: l10n.points,
              value: l10n.pointsValue(provider.experiencePointsToEarn),
            ),
            Divider(color: colorScheme.primary.withValues(alpha: 0.18)),
            _SummaryRow(
              label: l10n.total,
              value: formatShopCurrency(provider.experienceFinalPrice),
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
              onPressed: !provider.canCheckoutExperiences
                  ? null
                  : () => _showCheckoutModal(context),
              width: 220,
              height: 42,
              borderRadius: 99,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.finishReservation,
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
          ],
        ),
      ),
    );
  }

  void _showCheckoutModal(BuildContext context) {
    final provider = context.read<ShopProvider>();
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
          child: const ShopExperienceCheckoutModal(),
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
    final l10n = context.l10n;
    if (provider.availableDiscountBonuses <= 0) {
      return _SummaryRow(
        label: l10n.bonusPercent(ShopProvider.discountBonusPercent),
        value: provider.experienceCartItems.isEmpty ? '-' : l10n.unavailable,
      );
    }

    final remainingBonuses =
        provider.availableDiscountBonuses - (provider.useDiscountBonus ? 1 : 0);

    return Row(
      children: [
        Expanded(
          child: Text(l10n.useBonusPercent(ShopProvider.discountBonusPercent)),
        ),
        Text('$remainingBonuses'),
        Switch.adaptive(
          value: provider.useDiscountBonus,
          onChanged: provider.canUseExperienceDiscountBonus
              ? provider.setUseDiscountBonus
              : null,
        ),
      ],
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
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontVariations: isStrong
                    ? AppTheme.medium
                    : AppTheme.expandedRegular,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontVariations: isStrong
                  ? AppTheme.medium
                  : AppTheme.expandedRegular,
            ),
          ),
        ],
      ),
    );
  }
}
