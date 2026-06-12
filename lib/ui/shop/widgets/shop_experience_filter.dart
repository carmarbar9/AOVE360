import 'dart:async';

import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ShopExperienceFilter extends StatelessWidget {
  const ShopExperienceFilter({super.key, required this.provider});

  final ShopProvider provider;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selected = provider.selectedExperience;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final label =
        selected?.localizedName(isEnglish) ?? context.l10n.experiences;

    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: responsive.contentMaxWidth(250),
          minWidth: responsive.value(194, minScale: 0.88, maxScale: 1.02),
        ),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(99),
            onTap: provider.experiences.isEmpty
                ? null
                : () => _showExperiencePicker(context, isEnglish),
            child: Container(
              height: responsive.value(38, minScale: 0.94, maxScale: 1.04),
              padding: EdgeInsets.only(
                left: responsive.value(AppSpacing.md),
                right: responsive.value(AppSpacing.sm),
              ),
              decoration: BoxDecoration(
                color: colorScheme.secondary.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: responsive.value(5, minScale: 0.90),
                    height: responsive.value(18, minScale: 0.90),
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: Text(
                      label.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(15),
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Container(
                    width: responsive.value(28, minScale: 0.94),
                    height: responsive.value(28, minScale: 0.94),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      EvaIcons.chevronDown,
                      color: colorScheme.primary,
                      size: responsive.icon(20),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showExperiencePicker(BuildContext context, bool isEnglish) {
    unawaited(
      showDialog<void>(
        context: context,
        builder: (_) => _ExperiencePickerDialog(
          experiences: provider.experiences,
          selectedExperienceId: provider.selectedExperienceId,
          isEnglish: isEnglish,
          onSelected: (experienceId) {
            provider.setExperience(experienceId);
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }
}

class _ExperiencePickerDialog extends StatelessWidget {
  const _ExperiencePickerDialog({
    required this.experiences,
    required this.selectedExperienceId,
    required this.isEnglish,
    required this.onSelected,
  });

  final List<ExperienceModel> experiences;
  final String? selectedExperienceId;
  final bool isEnglish;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Dialog(
      insetPadding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.lg),
        vertical: responsive.value(AppSpacing.lg),
      ),
      backgroundColor: AppColors.transparent,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(330)),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.18),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.22),
                blurRadius: 26,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.selectExperience,
                        maxLines: 1,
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
                ),
                SizedBox(height: responsive.value(AppSpacing.xs)),
                for (final experience in experiences)
                  _ExperienceOption(
                    label: experience.localizedName(isEnglish),
                    isSelected: selectedExperienceId == experience.id,
                    onTap: () => onSelected(experience.id),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ExperienceOption extends StatelessWidget {
  const _ExperienceOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: responsive.value(AppSpacing.xs)),
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.12)
                  : colorScheme.secondary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? colorScheme.primary.withValues(alpha: 0.44)
                    : colorScheme.primary.withValues(alpha: 0.10),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: responsive.value(AppSpacing.sm),
                vertical: responsive.value(9, minScale: 0.92),
              ),
              child: Row(
                children: [
                  ClipPath(
                    clipper: const _ExperienceOptionMarkerClipper(),
                    child: SizedBox(
                      width: responsive.value(18, minScale: 0.92),
                      height: responsive.value(28, minScale: 0.92),
                      child: ColoredBox(
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.primary.withValues(alpha: 0.30),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(14),
                        fontVariations: isSelected
                            ? AppTheme.medium
                            : AppTheme.expandedRegular,
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  AnimatedOpacity(
                    opacity: isSelected ? 1 : 0,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      EvaIcons.checkmarkCircle2,
                      color: colorScheme.primary,
                      size: responsive.icon(22),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExperienceOptionMarkerClipper extends CustomClipper<Path> {
  const _ExperienceOptionMarkerClipper();

  @override
  Path getClip(Size size) {
    final slant = size.width * 0.48;

    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width - slant, size.height)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant _ExperienceOptionMarkerClipper oldClipper) {
    return false;
  }
}
