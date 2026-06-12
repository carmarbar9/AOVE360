import 'dart:async';

import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_confirm_delete_dialog.dart';
import 'package:aove360/ui/base/app_empty_state.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/base/app_skeleton.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/shop/widgets/shop_action_button.dart';
import 'package:aove360/ui/shop/widgets/shop_cart_button.dart';
import 'package:aove360/ui/shop/widgets/shop_product_card.dart';
import 'package:aove360/ui/shop/widgets/shop_product_configuration_modal.dart';
import 'package:aove360/ui/shop/widgets/shop_product_edit_modal.dart';
import 'package:aove360/ui/shop/widgets/shop_product_type_filter.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopProductsTab extends StatefulWidget {
  const ShopProductsTab({super.key, required this.isAdminMode});

  final bool isAdminMode;

  @override
  State<ShopProductsTab> createState() => _ShopProductsTabState();
}

class _ShopProductsTabState extends State<ShopProductsTab> {
  final ScrollController _productsScrollController = ScrollController();
  String? _lastSelectedProductType;

  @override
  void dispose() {
    _productsScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final l10n = context.l10n;
    _resetProductScrollIfTypeChanged(provider.selectedProductType);

    return Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            responsive.pagePadding,
            0,
            responsive.pagePadding,
            responsive.value(AppSpacing.sm),
          ),
          child: Row(
            children: [
              Expanded(child: ShopProductTypeFilter(provider: provider)),
              SizedBox(width: responsive.value(AppSpacing.sm)),
              if (widget.isAdminMode)
                ShopActionButton(
                  label: l10n.add,
                  icon: EvaIcons.plusCircleOutline,
                  onTap: () => _showCreateProductModal(context, provider),
                )
              else
                ShopCartButton(provider: provider),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: Theme.of(context).colorScheme.primary,
            onRefresh: provider.refresh,
            child: _ProductsContent(
              products: provider.filteredProducts,
              isLoading: provider.isLoadingProducts,
              error: provider.productsError,
              scrollController: _productsScrollController,
              emptyTitle: l10n.emptyProductsTitle,
              emptyMessage: widget.isAdminMode
                  ? l10n.emptyProductsAdminMessage
                  : l10n.emptyProductsClientMessage,
              onRetry: () =>
                  unawaited(provider.loadProducts(forceRefresh: true)),
              itemBuilder: (product) => ShopProductCard(
                product: product,
                trailing: widget.isAdminMode
                    ? _AdminProductActions(product: product)
                    : _AddToCartButton(product: product),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _resetProductScrollIfTypeChanged(String? selectedProductType) {
    if (_lastSelectedProductType == selectedProductType) return;

    _lastSelectedProductType = selectedProductType;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_productsScrollController.hasClients) return;

      _productsScrollController.jumpTo(0);
    });
  }

  void _showCreateProductModal(BuildContext context, ShopProvider provider) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ShopProductEditModal(
          title: l10n.newProduct,
          onConfirm: (data) async {
            final result = await provider.createProduct(
              name: data.name,
              description: data.description,
              price: data.price,
              imageBytes: data.imageBytes!,
              imageFileName: data.imageFileName!,
              type: data.type,
              available: data.available,
              isConfigurable: data.isConfigurable,
              configurationSlots: data.configurationSlots,
              varietyNames: data.varietyNames,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.productCreated,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }
}

class _ProductsContent extends StatelessWidget {
  const _ProductsContent({
    required this.products,
    required this.isLoading,
    required this.error,
    required this.scrollController,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onRetry,
    required this.itemBuilder,
  });

  final List<ProductModel> products;
  final bool isLoading;
  final String? error;
  final ScrollController scrollController;
  final String emptyTitle;
  final String emptyMessage;
  final VoidCallback onRetry;
  final Widget Function(ProductModel product) itemBuilder;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    if (isLoading) {
      return _ProductsSkeletonList(scrollController: scrollController);
    }

    if (error != null) {
      return ListView(
        key: const PageStorageKey<String>('shop-products-error-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          responsive.pagePadding,
          responsive.value(AppSpacing.xl),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        children: [
          Text(
            context.localizedErrorText(error!),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Center(
            child: ShopActionButton(
              label: l10n.retry,
              icon: EvaIcons.refreshOutline,
              onTap: onRetry,
            ),
          ),
        ],
      );
    }

    if (products.isEmpty) {
      return ListView(
        key: const PageStorageKey<String>('shop-products-empty-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.only(
          bottom: AppBottomNavBar.contentBottomPadding(context),
        ),
        children: [
          SizedBox(height: responsive.value(72)),
          AppEmptyState(
            icon: Icons.liquor_outlined,
            title: emptyTitle,
            message: emptyMessage,
          ),
        ],
      );
    }

    return AppScrollbar(
      right: 5,
      child: ListView.separated(
        key: const PageStorageKey<String>('shop-products-list-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          responsive.value(AppSpacing.xs),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: products.length,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.md)),
        itemBuilder: (context, index) => itemBuilder(products[index]),
      ),
    );
  }
}

class _ProductsSkeletonList extends StatelessWidget {
  const _ProductsSkeletonList({required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return AppSkeleton(
      child: ListView.separated(
        key: const PageStorageKey<String>('shop-products-loading-scroll'),
        controller: scrollController,
        primary: false,
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          0,
          responsive.value(AppSpacing.xs),
          responsive.pagePadding,
          AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: 3,
        separatorBuilder: (_, __) =>
            SizedBox(height: responsive.value(AppSpacing.md)),
        itemBuilder: (_, __) => const _ProductCardSkeleton(),
      ),
    );
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final contentHeight = responsive.value(208, minScale: 0.78, maxScale: 1.08);
    final imageWidth = responsive.value(160, minScale: 0.78, maxScale: 1.08);
    final imageHeight = responsive.value(164, minScale: 0.78, maxScale: 1.08);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.16),
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          0,
          responsive.value(AppSpacing.sm),
          responsive.value(AppSpacing.xs),
          responsive.value(AppSpacing.md),
        ),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.only(left: responsive.pagePadding),
              child: const AppSkeletonLine(
                widthFactor: 0.52,
                height: 20,
                alignment: Alignment.center,
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.sm)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: imageWidth,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSkeletonBox(
                        width: imageWidth,
                        height: imageHeight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      SizedBox(height: responsive.value(4, minScale: 0.90)),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: AppSkeletonBox(
                          width: responsive.value(106, minScale: 0.82),
                          height: responsive.value(34, minScale: 0.86),
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: responsive.value(AppSpacing.lg)),
                Expanded(
                  child: SizedBox(
                    height: contentHeight,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        const AppSkeletonLine(widthFactor: 0.94, height: 12),
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                        const AppSkeletonLine(widthFactor: 0.82, height: 12),
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                        const AppSkeletonLine(widthFactor: 0.68, height: 12),
                        const Spacer(),
                        AppSkeletonBox(
                          width: responsive.buttonWidth(112),
                          height: responsive.value(38, minScale: 0.94),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  const _AddToCartButton({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final l10n = context.l10n;

    return ShopActionButton(
      label: product.available ? l10n.add : l10n.soldOut,
      icon: product.available
          ? EvaIcons.shoppingCartOutline
          : EvaIcons.closeCircleOutline,
      isLoading: product.available && provider.isAddingToCart,
      onTap: provider.isAddingToCart || !product.available
          ? null
          : () => product.isConfigurable
                ? _showConfigurationModal(context, provider)
                : unawaited(_addProduct(context, provider)),
    );
  }

  void _showConfigurationModal(BuildContext context, ShopProvider provider) {
    final preferencesProvider = context.read<UserPreferencesProvider>();
    final productAddedMessage = context.l10n.productAdded;

    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ChangeNotifierProvider.value(
          value: preferencesProvider,
          child: ShopProductConfigurationModal(
            product: product,
            onConfirm: (selectedVarietyQuantities) async {
              final result = await provider.addProductToCart(
                product,
                selectedVarietyQuantities: selectedVarietyQuantities,
              );

              switch (result) {
                case BaseResultSuccess():
                  AppNavigator.showSnackBar(
                    productAddedMessage,
                    type: AppSnackBarType.success,
                  );
                  return true;
                case BaseResultError(:final message):
                  AppNavigator.showSnackBar(
                    message,
                    type: AppSnackBarType.error,
                  );
                  return false;
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> _addProduct(BuildContext context, ShopProvider provider) async {
    final productAddedMessage = context.l10n.productAdded;
    final result = await provider.addProductToCart(product);

    switch (result) {
      case BaseResultSuccess():
        AppNavigator.showSnackBar(
          productAddedMessage,
          type: AppSnackBarType.success,
        );
      case BaseResultError(:final message):
        AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
    }
  }
}

class _AdminProductActions extends StatelessWidget {
  const _AdminProductActions({required this.product});

  final ProductModel product;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final provider = context.read<ShopProvider>();
    final l10n = context.l10n;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlassCircleButton(
          semanticLabel: l10n.editProduct,
          onTap: () => _showEditProductModal(context, provider),
          size: 44,
          showShadow: false,
          child: Icon(EvaIcons.edit2Outline, size: responsive.icon(22)),
        ),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        AppGlassCircleButton(
          semanticLabel: l10n.deleteProduct,
          onTap: () => _showDeleteProductDialog(context, provider),
          size: 44,
          showShadow: false,
          child: Icon(Icons.delete_outline_rounded, size: responsive.icon(23)),
        ),
      ],
    );
  }

  void _showEditProductModal(BuildContext context, ShopProvider provider) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => ShopProductEditModal(
          title: l10n.editProduct,
          product: product,
          onConfirm: (data) async {
            final result = await provider.updateProduct(
              product: product,
              name: data.name,
              description: data.description,
              price: data.price,
              imageBytes: data.imageBytes,
              imageFileName: data.imageFileName,
              type: data.type,
              available: data.available,
              isConfigurable: data.isConfigurable,
              configurationSlots: data.configurationSlots,
              varietyNames: data.varietyNames,
            );

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.productUpdated,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }

  void _showDeleteProductDialog(BuildContext context, ShopProvider provider) {
    final l10n = context.l10n;
    unawaited(
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AppConfirmDeleteDialog(
          title: l10n.deleteProduct,
          message: l10n.deleteProductMessage,
          onConfirm: () async {
            final result = await provider.deleteProduct(product);

            switch (result) {
              case BaseResultSuccess():
                AppNavigator.showSnackBar(
                  l10n.productDeletedOrDisabled,
                  type: AppSnackBarType.success,
                );
                return true;
              case BaseResultError(:final message):
                AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
                return false;
            }
          },
        ),
      ),
    );
  }
}
