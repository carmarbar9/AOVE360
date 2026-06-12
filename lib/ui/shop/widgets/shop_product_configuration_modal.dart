import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopProductConfigurationModal extends StatefulWidget {
  const ShopProductConfigurationModal({
    super.key,
    required this.product,
    required this.onConfirm,
  });

  final ProductModel product;
  final Future<bool> Function(Map<String, int> selectedVarietyQuantities)
  onConfirm;

  @override
  State<ShopProductConfigurationModal> createState() =>
      _ShopProductConfigurationModalState();
}

class _ShopProductConfigurationModalState
    extends State<ShopProductConfigurationModal> {
  final Map<String, int> _quantities = {};
  bool _isSubmitting = false;
  String? _error;

  int get _slots => widget.product.configurationSlots ?? 0;

  int get _selectedCount {
    return _quantities.values.fold(0, (total, quantity) => total + quantity);
  }

  int get _remaining => _slots - _selectedCount;

  bool get _canConfirm => _selectedCount == _slots && !_isSubmitting;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final l10n = context.l10n;
    final varieties = widget.product.availableVarieties;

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
          child: Padding(
            padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ConfigurationHeader(
                  productName: widget.product.localizedName(isEnglish),
                ),
                SizedBox(height: responsive.value(AppSpacing.sm)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _remaining == 0
                        ? l10n.selectionComplete
                        : '${l10n.chooseRemainingUnits(_remaining)} de $_slots',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ),
                SizedBox(height: responsive.value(AppSpacing.sm)),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: varieties.length,
                    separatorBuilder: (_, __) =>
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                    itemBuilder: (context, index) {
                      final variety = varieties[index];
                      return _VarietyQuantityRow(
                        name: variety.localizedName(isEnglish),
                        quantity: _quantities[variety.id] ?? 0,
                        canIncrease: _remaining > 0,
                        onDecrease: () => _setQuantity(
                          variety.id,
                          (_quantities[variety.id] ?? 0) - 1,
                        ),
                        onIncrease: () => _setQuantity(
                          variety.id,
                          (_quantities[variety.id] ?? 0) + 1,
                        ),
                      );
                    },
                  ),
                ),
                if (_error != null) ...[
                  SizedBox(height: responsive.value(AppSpacing.sm)),
                  Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.error,
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ],
                SizedBox(height: responsive.value(AppSpacing.md)),
                AppGlassButton(
                  onPressed: _canConfirm ? _confirm : null,
                  width: 220,
                  height: 42,
                  borderRadius: 99,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: _isSubmitting
                      ? AppLoadingOverlay(
                          size: responsive.icon(22),
                          fullScreen: false,
                        )
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              l10n.addProduct,
                              style: theme.textTheme.labelLarge?.copyWith(
                                color: colorScheme.onSurface,
                                fontVariations: AppTheme.medium,
                              ),
                            ),
                            SizedBox(width: responsive.value(AppSpacing.xs)),
                            Icon(
                              EvaIcons.shoppingCartOutline,
                              color: colorScheme.primary,
                              size: responsive.icon(18),
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _setQuantity(String varietyId, int quantity) {
    if (_isSubmitting) return;
    if (quantity < 0) return;
    if (quantity > (_quantities[varietyId] ?? 0) && _remaining <= 0) return;

    setState(() {
      if (quantity == 0) {
        _quantities.remove(varietyId);
      } else {
        _quantities[varietyId] = quantity;
      }
      _error = null;
    });
  }

  Future<void> _confirm() async {
    if (!_canConfirm) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final shouldClose = await widget.onConfirm(Map.unmodifiable(_quantities));

    if (!mounted) return;

    if (shouldClose) {
      Navigator.of(context).pop();
      return;
    }

    setState(() {
      _isSubmitting = false;
      _error = context.l10n.couldNotAddProduct;
    });
  }
}

class _ConfigurationHeader extends StatelessWidget {
  const _ConfigurationHeader({required this.productName});

  final String productName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            productName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: responsive.text(21),
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: Icon(
            EvaIcons.closeCircleOutline,
            color: colorScheme.primary,
            size: responsive.icon(30),
          ),
        ),
      ],
    );
  }
}

class _VarietyQuantityRow extends StatelessWidget {
  const _VarietyQuantityRow({
    required this.name,
    required this.quantity,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final String name;
  final int quantity;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.sm),
          vertical: responsive.value(AppSpacing.xs),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
            _QuantityIconButton(
              icon: EvaIcons.minus,
              onTap: quantity > 0 ? onDecrease : null,
            ),
            SizedBox(
              width: responsive.value(30, minScale: 0.94),
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
            _QuantityIconButton(
              icon: EvaIcons.plus,
              onTap: canIncrease ? onIncrease : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuantityIconButton extends StatelessWidget {
  const _QuantityIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return SizedBox.square(
      dimension: responsive.value(32, minScale: 0.94),
      child: IconButton(
        onPressed: onTap,
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: responsive.icon(18)),
      ),
    );
  }
}
