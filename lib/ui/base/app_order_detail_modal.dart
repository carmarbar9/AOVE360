import 'dart:async';

import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/l10n/localized_error_text.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';

void showAppOrderDetailModal({
  required BuildContext context,
  required Future<BaseResult<ProfileOrderDetailModel>> detailFuture,
}) {
  unawaited(
    showDialog<void>(
      context: context,
      builder: (_) => AppOrderDetailModal(detailFuture: detailFuture),
    ),
  );
}

class AppOrderDetailModal extends StatelessWidget {
  const AppOrderDetailModal({super.key, required this.detailFuture});

  final Future<BaseResult<ProfileOrderDetailModel>> detailFuture;

  @override
  Widget build(BuildContext context) {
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
          maxWidth: responsive.contentMaxWidth(370),
          maxHeight: responsive.height * 0.86,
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
          child: FutureBuilder<BaseResult<ProfileOrderDetailModel>>(
            future: detailFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: AppLoadingOverlay(size: 82, fullScreen: false),
                );
              }

              return switch (snapshot.data!) {
                BaseResultSuccess(data: final order) => _OrderDetailContent(
                  order: order,
                ),
                BaseResultError(:final message) => _OrderDetailError(
                  message: message,
                ),
              };
            },
          ),
        ),
      ),
    );
  }
}

class _OrderDetailContent extends StatelessWidget {
  const _OrderDetailContent({required this.order});

  final ProfileOrderDetailModel order;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        responsive.value(AppSpacing.sm),
        responsive.value(AppSpacing.sm),
        responsive.value(AppSpacing.sm),
        responsive.value(AppSpacing.md),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _OrderDetailHeader(order: order),
          SizedBox(height: responsive.value(AppSpacing.md)),
          _OrderSummary(order: order),
          SizedBox(height: responsive.value(AppSpacing.md)),
          for (var index = 0; index < order.items.length; index++) ...[
            _OrderDetailItem(item: order.items[index]),
            if (index != order.items.length - 1)
              SizedBox(height: responsive.value(AppSpacing.xs)),
          ],
          if (order.reservationCustomers.isNotEmpty) ...[
            SizedBox(height: responsive.value(AppSpacing.md)),
            _ReservationCustomers(customers: order.reservationCustomers),
          ],
          if (order.reservationCustomers.isEmpty) ...[
            SizedBox(height: responsive.value(AppSpacing.md)),
            _ShippingInfo(order: order),
          ],
          if (order.notes.trim().isNotEmpty) ...[
            SizedBox(height: responsive.value(AppSpacing.md)),
            _OrderNotes(notes: order.notes),
          ],
        ],
      ),
    );
  }
}

class _OrderDetailHeader extends StatelessWidget {
  const _OrderDetailHeader({required this.order});

  final ProfileOrderDetailModel order;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final title = order.reservationCustomers.isEmpty
        ? context.l10n.orderDetailOrderTitle
        : context.l10n.orderDetailReservationTitle;

    return Stack(
      alignment: Alignment.center,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(22),
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(4, minScale: 0.94)),
              Text(
                _formatDate(order.createdAt),
                maxLines: 1,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.62),
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
              SizedBox(height: responsive.value(5, minScale: 0.94)),
              Container(
                width: responsive.value(138, minScale: 0.90, maxScale: 1.04),
                height: responsive.value(5, minScale: 0.94, maxScale: 1.04),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.70),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          right: 0,
          child: SizedBox(
            width: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            height: responsive.value(36, minScale: 0.94, maxScale: 1.04),
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              padding: EdgeInsets.zero,
              alignment: Alignment.topRight,
              icon: Icon(
                EvaIcons.closeCircleOutline,
                color: colorScheme.primary,
                size: responsive.icon(34),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.order});

  final ProfileOrderDetailModel order;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.14)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Column(
          children: [
            _SummaryRow(
              label: l10n.subtotal,
              value: _formatPrice(order.subtotal),
            ),
            _SummaryRow(
              label: l10n.shipping,
              value: order.shippingCost > 0
                  ? _formatPrice(order.shippingCost)
                  : l10n.free,
            ),
            if (order.discountAmount > 0)
              _SummaryRow(
                label: l10n.bonusPercent(10),
                value: '-${_formatPrice(order.discountAmount)}',
              ),
            _SummaryRow(
              label: l10n.points,
              value: l10n.pointsValue(order.pointsGiven),
            ),
            Divider(color: colorScheme.primary.withValues(alpha: 0.16)),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.total,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ),
                Text(
                  _formatPrice(order.finalPrice),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.primary,
                    fontVariations: AppTheme.medium,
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.68),
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              fontVariations: AppTheme.medium,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderDetailItem extends StatelessWidget {
  const _OrderDetailItem({required this.item});

  final ProfileOrderDetailItemModel item;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final title = switch (item.title) {
      'Producto eliminado' => l10n.deletedProductFallback,
      'Experiencia eliminada' => l10n.deletedExperienceFallback,
      _ => item.title,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.10)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ItemImage(imageUrl: item.imageUrl),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.05,
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  if (item.optionsSummary.isNotEmpty) ...[
                    SizedBox(height: responsive.value(4, minScale: 0.94)),
                    Text(
                      item.optionsSummary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontSize: responsive.text(10.5),
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                  ],
                  if (item.reservedDate != null) ...[
                    SizedBox(height: responsive.value(4, minScale: 0.94)),
                    Text(
                      'Turno ${_formatDateTime(item.reservedDate!)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.primary,
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  _formatPrice(item.totalPrice),
                  maxLines: 1,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontVariations: AppTheme.medium,
                  ),
                ),
                SizedBox(height: responsive.value(3, minScale: 0.94)),
                Text(
                  'x${item.quantity}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.62),
                    fontVariations: AppTheme.expandedRegular,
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

class _ShippingInfo extends StatelessWidget {
  const _ShippingInfo({required this.order});

  final ProfileOrderDetailModel order;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Align(
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.address.trim().isEmpty
                ? l10n.contactData
                : l10n.shippingDetails,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(height: responsive.value(4, minScale: 0.94)),
          Text(
            order.address.trim().isEmpty
                ? '${order.fullName}\n${order.phoneNumber} · ${order.email}'
                : '${order.fullName}\n${order.address}\n'
                      '${order.postalCode} ${order.city}, ${order.province}\n'
                      '${order.country}\n'
                      '${order.phoneNumber} · ${order.email}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.68),
              height: 1.18,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReservationCustomers extends StatelessWidget {
  const _ReservationCustomers({required this.customers});

  final List<ProfileReservationCustomerModel> customers;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.10)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.customers,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.xs)),
            for (var index = 0; index < customers.length; index++) ...[
              _ReservationCustomerTile(customer: customers[index]),
              if (index != customers.length - 1)
                Divider(color: colorScheme.primary.withValues(alpha: 0.12)),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReservationCustomerTile extends StatelessWidget {
  const _ReservationCustomerTile({required this.customer});

  final ProfileReservationCustomerModel customer;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final notes = customer.notes.trim();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: responsive.value(2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  customer.fullName.isEmpty
                      ? l10n.unnamedCustomer
                      : customer.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontVariations: AppTheme.medium,
                  ),
                ),
              ),
              Text(
                '${customer.peopleCount} pers.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ],
          ),
          SizedBox(height: responsive.value(3, minScale: 0.94)),
          Text(
            '${customer.phoneNumber} · ${customer.email}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.68),
              height: 1.18,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(3, minScale: 0.94)),
          Text(
            _formatPrice(customer.finalPrice),
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.primary,
              fontVariations: AppTheme.medium,
            ),
          ),
          if (notes.isNotEmpty) ...[
            SizedBox(height: responsive.value(5, minScale: 0.94)),
            Text(
              l10n.notesWithValue(notes),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.72),
                height: 1.18,
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OrderNotes extends StatelessWidget {
  const _OrderNotes({required this.notes});

  final String notes;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.secondary.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.10),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.notes,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontVariations: AppTheme.medium,
                ),
              ),
              SizedBox(height: responsive.value(4, minScale: 0.94)),
              Text(
                notes.trim(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.68),
                  height: 1.18,
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderDetailError extends StatelessWidget {
  const _OrderDetailError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _OrderErrorHeader(),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Text(
            context.localizedErrorText(message),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.error,
              fontVariations: AppTheme.medium,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderErrorHeader extends StatelessWidget {
  const _OrderErrorHeader();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: IconButton(
        onPressed: () => Navigator.of(context).pop(),
        icon: Icon(
          EvaIcons.closeCircleOutline,
          color: colorScheme.primary,
          size: responsive.icon(34),
        ),
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  const _ItemImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final size = responsive.value(52, minScale: 0.90, maxScale: 1.05);
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: AppCachedImage(
        url: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context) => Container(
          width: size,
          height: size,
          color: colorScheme.secondary.withValues(alpha: 0.34),
          alignment: Alignment.center,
          child: Icon(
            Icons.image_not_supported_outlined,
            color: colorScheme.primary,
            size: responsive.icon(22),
          ),
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final localDate = date.toLocal();
  final day = localDate.day.toString().padLeft(2, '0');
  final month = localDate.month.toString().padLeft(2, '0');

  return '$day/$month/${localDate.year}';
}

String _formatDateTime(DateTime date) {
  final localDate = date.toLocal();
  final hour = localDate.hour.toString().padLeft(2, '0');
  final minute = localDate.minute.toString().padLeft(2, '0');

  return '${_formatDate(localDate)} · $hour:$minute';
}

String _formatPrice(double price) {
  return '${price.toStringAsFixed(2)} EUR';
}
