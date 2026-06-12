import 'package:aove360/data/models/aggregates/profile_history_item_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';

class ProfileHistorySection extends StatelessWidget {
  const ProfileHistorySection({
    super.key,
    required this.title,
    required this.emptyText,
    required this.isExperienceSection,
    required this.items,
    this.onOrderTap,
  });

  final String title;
  final String emptyText;
  final bool isExperienceSection;
  final List<ProfileHistoryItemModel> items;
  final ValueChanged<String>? onOrderTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final groups = _groupItemsByOrder(items);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        0,
        responsive.pagePadding,
        responsive.value(AppSpacing.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HistorySectionHeader(
            title: title,
            count: groups.length,
            icon: isExperienceSection
                ? Icons.event_available_outlined
                : Icons.local_mall_outlined,
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          if (items.isEmpty)
            _ProfileHistoryEmptyState(
              isExperience: isExperienceSection,
              emptyText: emptyText,
            )
          else
            Column(
              children: [
                for (var index = 0; index < groups.length; index++) ...[
                  _HistoryOrderGroup(
                    group: groups[index],
                    onTap: onOrderTap == null
                        ? null
                        : () => onOrderTap!(groups[index].orderId),
                  ),
                  if (index != groups.length - 1)
                    SizedBox(height: responsive.value(AppSpacing.xs)),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

List<_HistoryOrderGroupData> _groupItemsByOrder(
  List<ProfileHistoryItemModel> items,
) {
  final groups = <_HistoryOrderGroupData>[];

  for (final item in items) {
    final index = groups.indexWhere((group) => group.orderId == item.orderId);
    if (index == -1) {
      groups.add(
        _HistoryOrderGroupData(
          orderId: item.orderId,
          orderDate: item.orderDate,
          items: [item],
        ),
      );
      continue;
    }

    groups[index] = groups[index].copyWith(
      items: [...groups[index].items, item],
    );
  }

  return groups;
}

class _HistoryOrderGroupData {
  const _HistoryOrderGroupData({
    required this.orderId,
    required this.orderDate,
    required this.items,
  });

  final String orderId;
  final DateTime orderDate;
  final List<ProfileHistoryItemModel> items;

  double get totalPrice {
    if (items.isEmpty) return 0;

    final orderTotal = items.first.orderTotal;
    if (orderTotal > 0) return orderTotal;

    return items.fold(0, (total, item) => total + item.price);
  }

  bool get isExperience =>
      items.isNotEmpty && items.first.type == ProfileHistoryItemType.experience;

  _HistoryOrderGroupData copyWith({
    required List<ProfileHistoryItemModel> items,
  }) {
    return _HistoryOrderGroupData(
      orderId: orderId,
      orderDate: orderDate,
      items: items,
    );
  }
}

class _HistorySectionHeader extends StatelessWidget {
  const _HistorySectionHeader({
    required this.title,
    required this.count,
    required this.icon,
  });

  final String title;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: colorScheme.primary.withValues(alpha: 0.16),
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.xs)),
        child: Row(
          children: [
            Container(
              width: responsive.value(34, minScale: 0.94),
              height: responsive.value(34, minScale: 0.94),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: colorScheme.primary,
                size: responsive.icon(19),
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(16),
                  letterSpacing: 0,
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
            Container(
              constraints: BoxConstraints(
                minWidth: responsive.value(34, minScale: 0.94),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: responsive.value(AppSpacing.xs),
                vertical: responsive.value(4, minScale: 0.94),
              ),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colorScheme.secondary.withValues(alpha: 0.56),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                ),
              ),
              child: Text(
                '$count',
                maxLines: 1,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.primary,
                  fontSize: responsive.text(11),
                  fontVariations: AppTheme.medium,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryOrderGroup extends StatelessWidget {
  const _HistoryOrderGroup({required this.group, required this.onTap});

  final _HistoryOrderGroupData group;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final itemLabel = group.isExperience
        ? group.items.length == 1
              ? l10n.historyReservationSingular
              : l10n.historyReservationPlural
        : group.items.length == 1
        ? l10n.historyProductSingular
        : l10n.historyProductPlural;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.14),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                Container(
                  width: responsive.value(4, minScale: 0.94),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.78),
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: responsive.value(5, minScale: 0.94),
                                runSpacing: responsive.value(4, minScale: 0.94),
                                children: [
                                  _HistoryMetaPill(
                                    icon: Icons.receipt_long_outlined,
                                    text: l10n.historyOrderDate(
                                      _formatDate(group.orderDate),
                                    ),
                                    highlighted: true,
                                  ),
                                  _HistoryMetaPill(
                                    icon: group.isExperience
                                        ? Icons.event_available_outlined
                                        : Icons.local_mall_outlined,
                                    text: '${group.items.length} $itemLabel',
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: responsive.value(AppSpacing.sm)),
                            Text(
                              _formatPrice(group.totalPrice),
                              maxLines: 1,
                              textAlign: TextAlign.right,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colorScheme.primary,
                                fontSize: responsive.text(14),
                                fontVariations: AppTheme.medium,
                              ),
                            ),
                            SizedBox(
                              width: responsive.value(2, minScale: 0.94),
                            ),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: colorScheme.primary.withValues(
                                alpha: 0.70,
                              ),
                              size: responsive.icon(20),
                            ),
                          ],
                        ),
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                        for (
                          var index = 0;
                          index < group.items.length;
                          index++
                        ) ...[
                          _HistoryItem(item: group.items[index]),
                          if (index != group.items.length - 1)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                vertical: responsive.value(
                                  AppSpacing.xs,
                                  minScale: 0.86,
                                ),
                              ),
                              child: Divider(
                                height: 1,
                                thickness: 1,
                                color: colorScheme.primary.withValues(
                                  alpha: 0.08,
                                ),
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryItem extends StatelessWidget {
  const _HistoryItem({required this.item});

  final ProfileHistoryItemModel item;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final isExperience = item.type == ProfileHistoryItemType.experience;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _HistoryImage(imageUrl: item.imageUrl),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        Expanded(
          child: _HistoryDetails(item: item, isExperience: isExperience),
        ),
        SizedBox(width: responsive.value(AppSpacing.sm)),
        _HistoryPriceBlock(item: item),
      ],
    );
  }
}

class _HistoryDetails extends StatelessWidget {
  const _HistoryDetails({required this.item, required this.isExperience});

  final ProfileHistoryItemModel item;
  final bool isExperience;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final title = switch (item.title) {
      'Producto eliminado' => l10n.deletedProductFallback,
      'Experiencia eliminada' => l10n.deletedExperienceFallback,
      _ => item.title,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: responsive.text(14),
            height: 1.05,
            fontVariations: AppTheme.medium,
          ),
        ),
        SizedBox(height: responsive.value(5, minScale: 0.90)),
        Wrap(
          spacing: responsive.value(5, minScale: 0.94),
          runSpacing: responsive.value(4, minScale: 0.94),
          children: [
            _HistoryMetaPill(
              icon: Icons.receipt_long_outlined,
              text: l10n.historyOrderDate(_formatDate(item.orderDate)),
            ),
            if (isExperience && item.reservedDate != null)
              _HistoryMetaPill(
                icon: Icons.event_outlined,
                text: l10n.historyReservationDate(
                  _formatDate(item.reservedDate!),
                ),
                highlighted: true,
              ),
          ],
        ),
      ],
    );
  }
}

class _HistoryPriceBlock extends StatelessWidget {
  const _HistoryPriceBlock({required this.item});

  final ProfileHistoryItemModel item;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: responsive.value(66, minScale: 0.94),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _formatPrice(item.price),
            maxLines: 1,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.primary,
              fontSize: responsive.text(14),
              fontVariations: AppTheme.medium,
            ),
          ),
          SizedBox(height: responsive.value(6, minScale: 0.90)),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.value(7, minScale: 0.94),
              vertical: responsive.value(3, minScale: 0.94),
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.66),
              borderRadius: BorderRadius.circular(99),
              border: Border.all(
                color: colorScheme.primary.withValues(alpha: 0.10),
              ),
            ),
            child: Text(
              'x${item.quantity}',
              maxLines: 1,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.68),
                fontSize: responsive.text(10),
                fontVariations: AppTheme.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryMetaPill extends StatelessWidget {
  const _HistoryMetaPill({
    required this.icon,
    required this.text,
    this.highlighted = false,
  });

  final IconData icon;
  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final color = highlighted
        ? colorScheme.primary
        : colorScheme.onSurface.withValues(alpha: 0.62);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(6, minScale: 0.94),
        vertical: responsive.value(3, minScale: 0.94),
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.primary.withValues(alpha: 0.08)
            : colorScheme.surface.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: responsive.icon(12), color: color),
          SizedBox(width: responsive.value(3, minScale: 0.94)),
          Text(
            text,
            maxLines: 1,
            style: theme.textTheme.bodySmall?.copyWith(
              color: color,
              fontSize: responsive.text(10),
              fontVariations: highlighted
                  ? AppTheme.medium
                  : AppTheme.expandedRegular,
            ),
          ),
        ],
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

String _formatPrice(double price) {
  return '${price.toStringAsFixed(2)} EUR';
}

class _ProfileHistoryEmptyState extends StatelessWidget {
  const _ProfileHistoryEmptyState({
    required this.isExperience,
    required this.emptyText,
  });

  final bool isExperience;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.md),
          vertical: responsive.value(AppSpacing.md),
        ),
        child: Row(
          children: [
            Container(
              width: responsive.value(42, minScale: 0.94),
              height: responsive.value(42, minScale: 0.94),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isExperience ? MdiIcons.leaf : Icons.liquor_outlined,
                color: colorScheme.primary,
                size: responsive.icon(22),
              ),
            ),
            SizedBox(width: responsive.value(AppSpacing.sm)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isExperience
                        ? l10n.emptyExperiencesTitle
                        : l10n.emptyProductsTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  SizedBox(height: responsive.value(2, minScale: 0.90)),
                  Text(
                    emptyText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.62),
                      fontVariations: AppTheme.expandedRegular,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryImage extends StatelessWidget {
  const _HistoryImage({required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final size = responsive.value(58, minScale: 0.90, maxScale: 1.05);
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.14)),
      ),
      child: ClipRRect(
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
              size: responsive.icon(24),
            ),
          ),
        ),
      ),
    );
  }
}
