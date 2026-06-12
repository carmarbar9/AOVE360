import 'dart:async';

import 'package:aove360/data/models/entities/experience_date_model.dart';
import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_glass_button.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/shop/widgets/shop_formatters.dart';
import 'package:aove360/ui/shop/widgets/shop_modal_select_dialog.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ShopExperienceBookingModal extends StatefulWidget {
  const ShopExperienceBookingModal({super.key, required this.experience});

  final ExperienceModel experience;

  @override
  State<ShopExperienceBookingModal> createState() =>
      _ShopExperienceBookingModalState();
}

class _ShopExperienceBookingModalState
    extends State<ShopExperienceBookingModal> {
  ExperienceDateModel? _selectedDate;
  int? _peopleCount;
  String? _error;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final provider = context.read<ShopProvider>();
    final availableDates = _availableDates(provider);
    final firstDate = availableDates.isEmpty ? null : availableDates.first;
    _selectedDate = firstDate;
    _syncPeopleCount(provider);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShopProvider>();
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final availableDates = _availableDates(provider);
    final selectedDate = _selectedDate;
    final peopleValues = selectedDate == null
        ? const <int>[]
        : provider.selectablePeopleCounts(
            experience: widget.experience,
            experienceDateId: selectedDate.id,
          );
    final total = (_peopleCount ?? 0) * widget.experience.price;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.md),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsive.contentMaxWidth(370),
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
                _Header(title: widget.experience.displayTitle),
                SizedBox(height: responsive.value(AppSpacing.md)),
                if (availableDates.isEmpty && !_isSubmitting)
                  Text(
                    l10n.noExperienceSlotsAvailable,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colorScheme.error,
                      fontVariations: AppTheme.medium,
                    ),
                  )
                else ...[
                  _SelectorTile(
                    icon: Icons.event_available_outlined,
                    label: l10n.date,
                    value: selectedDate == null
                        ? l10n.select
                        : _formatDateTime(selectedDate.dateTime),
                    onTap: () => _pickDate(context, provider),
                  ),
                  SizedBox(height: responsive.value(AppSpacing.sm)),
                  _PeopleSelector(
                    values: peopleValues,
                    selectedValue: _peopleCount,
                    onChanged: (value) => setState(() => _peopleCount = value),
                  ),
                  SizedBox(height: responsive.value(AppSpacing.sm)),
                  _TotalTile(
                    label:
                        '${formatShopCurrency(widget.experience.price)} / ${l10n.personSingular}',
                    value: formatShopCurrency(total),
                  ),
                ],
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
                  onPressed:
                      _isSubmitting ||
                          provider.isAddingToCart ||
                          availableDates.isEmpty ||
                          selectedDate == null ||
                          _peopleCount == null
                      ? null
                      : () => unawaited(_addToCart(provider)),
                  width: 218,
                  height: 42,
                  borderRadius: 99,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.addReservation,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                      SizedBox(width: responsive.value(AppSpacing.xs)),
                      Icon(
                        EvaIcons.shoppingCartOutline,
                        color: colorScheme.primary,
                        size: responsive.icon(19),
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

  List<ExperienceDateModel> _availableDates(ShopProvider provider) {
    return widget.experience.dates
        .where((date) {
          if (!provider.isExperienceDateReservable(date.dateTime)) {
            return false;
          }
          final people = provider.selectablePeopleCounts(
            experience: widget.experience,
            experienceDateId: date.id,
          );
          return people.isNotEmpty;
        })
        .toList(growable: false);
  }

  Future<void> _pickDate(BuildContext context, ShopProvider provider) async {
    final availableDates = _availableDates(provider);
    if (availableDates.isEmpty) return;

    final days = {
      for (final date in availableDates)
        DateTime(date.dateTime.year, date.dateTime.month, date.dateTime.day),
    };
    final first = availableDates.first.dateTime;
    final last = availableDates.last.dateTime;
    final pickedDay = await showDatePicker(
      context: context,
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(last.year, last.month, last.day),
      initialDate: _selectedDate?.dateTime ?? first,
      selectableDayPredicate: (day) =>
          days.contains(DateTime(day.year, day.month, day.day)),
    );
    if (pickedDay == null || !mounted) return;

    final dayDates = availableDates
        .where(
          (date) =>
              date.dateTime.year == pickedDay.year &&
              date.dateTime.month == pickedDay.month &&
              date.dateTime.day == pickedDay.day,
        )
        .toList(growable: false);
    if (!context.mounted) return;
    final selected = dayDates.length == 1
        ? dayDates.first
        : await _pickTime(context, dayDates);
    if (selected == null) return;

    setState(() {
      _selectedDate = selected;
      _error = null;
    });
    _syncPeopleCount(provider);
  }

  Future<ExperienceDateModel?> _pickTime(
    BuildContext context,
    List<ExperienceDateModel> dates,
  ) {
    final formatter = DateFormat('HH:mm');
    final l10n = context.l10n;
    return showDialog<ExperienceDateModel>(
      context: context,
      builder: (context) => ShopModalSelectDialog<ExperienceDateModel>(
        title: l10n.selectSchedule,
        selectedValue: _selectedDate ?? dates.first,
        options: [
          for (final date in dates)
            ShopModalSelectOption(
              value: date,
              label: formatter.format(date.dateTime),
            ),
        ],
        onSelected: (date) => Navigator.of(context).pop(date),
      ),
    );
  }

  void _syncPeopleCount(ShopProvider provider) {
    final selectedDate = _selectedDate;
    if (selectedDate == null) return;
    final values = provider.selectablePeopleCounts(
      experience: widget.experience,
      experienceDateId: selectedDate.id,
    );
    setState(() {
      _peopleCount = values.contains(_peopleCount)
          ? _peopleCount
          : values.isEmpty
          ? null
          : values.first;
    });
  }

  Future<void> _addToCart(ShopProvider provider) async {
    if (_isSubmitting) return;

    final date = _selectedDate;
    final people = _peopleCount;
    if (date == null || people == null) return;

    setState(() {
      _isSubmitting = true;
      _error = null;
    });

    final result = await provider.addExperienceToCart(
      experience: widget.experience,
      experienceDateId: date.id,
      peopleCount: people,
    );
    if (!mounted) return;

    switch (result) {
      case BaseResultSuccess():
        AppNavigator.showSnackBar(
          context.l10n.reservationAdded,
          type: AppSnackBarType.success,
        );
        Navigator.of(context).pop();
      case BaseResultError(:final message):
        setState(() {
          _isSubmitting = false;
          _error = message;
        });
        AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
    }
  }

  String _formatDateTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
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
            size: responsive.icon(32),
          ),
        ),
      ],
    );
  }
}

class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.14),
            ),
          ),
          child: Padding(
            padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
            child: Row(
              children: [
                Icon(icon, color: colorScheme.primary),
                SizedBox(width: responsive.value(AppSpacing.sm)),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(label, style: theme.textTheme.bodySmall),
                      Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: colorScheme.primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PeopleSelector extends StatelessWidget {
  const _PeopleSelector({
    required this.values,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<int> values;
  final int? selectedValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final value = selectedValue;
    final l10n = context.l10n;

    return _SelectorTile(
      icon: Icons.groups_2_outlined,
      label: l10n.people,
      value: value == null ? l10n.select : l10n.peopleCount(value),
      onTap: values.isEmpty || value == null
          ? null
          : () => _showPeopleDialog(context, value),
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
          onChanged(selectedValue);
          Navigator.of(dialogContext).pop();
        },
      ),
    );
  }
}

class _TotalTile extends StatelessWidget {
  const _TotalTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(
              value,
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
