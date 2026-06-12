import 'dart:math' as math;

import 'package:aove360/l10n/app_localizations.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AcademyMapTab extends StatefulWidget {
  const AcademyMapTab({super.key});

  @override
  State<AcademyMapTab> createState() => _AcademyMapTabState();
}

class _AcademyMapTabState extends State<AcademyMapTab> {
  int _selectedIndex = 0;
  late final PageController _stepCardController;

  @override
  void initState() {
    super.initState();
    _stepCardController = PageController();
  }

  @override
  void dispose() {
    _stepCardController.dispose();
    super.dispose();
  }

  void _selectStep(int index) {
    setState(() => _selectedIndex = index);

    if (_stepCardController.hasClients) {
      _stepCardController.animateToPage(
        index,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final steps = _buildMillMapSteps(context.l10n);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        0,
        responsive.pagePadding,
        AppBottomNavBar.contentBottomPadding(context),
      ),
      child: Column(
        children: [
          Expanded(
            child: _MillMapScene(
              selectedIndex: _selectedIndex,
              steps: steps,
              onStepSelected: _selectStep,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          _MillMapStepPager(
            controller: _stepCardController,
            currentIndex: _selectedIndex,
            steps: steps,
            onPageChanged: (index) => setState(() => _selectedIndex = index),
          ),
        ],
      ),
    );
  }
}

class _MillMapScene extends StatelessWidget {
  const _MillMapScene({
    required this.selectedIndex,
    required this.steps,
    required this.onStepSelected,
  });

  static const double _mapAspectRatio = 1448 / 1086;
  static const String _mapAsset = 'assets/academy/olive_mill_process_map.png';

  final int selectedIndex;
  final List<_MillMapStep> steps;
  final ValueChanged<int> onStepSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.18),
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.10),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final mapWidth = math.min(
              constraints.maxWidth,
              constraints.maxHeight * _mapAspectRatio,
            );
            final mapHeight = mapWidth / _mapAspectRatio;

            return Center(
              child: SizedBox(
                width: mapWidth,
                height: mapHeight,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Positioned.fill(
                      child: Image.asset(_mapAsset, fit: BoxFit.contain),
                    ),
                    for (var index = 0; index < steps.length; index++)
                      _StepMarker(
                        index: index,
                        step: steps[index],
                        isSelected: index == selectedIndex,
                        onTap: () => onStepSelected(index),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StepMarker extends StatelessWidget {
  const _StepMarker({
    required this.index,
    required this.step,
    required this.isSelected,
    required this.onTap,
  });

  final int index;
  final _MillMapStep step;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final responsive = context.responsive;
    final size = responsive.value(
      isSelected ? 28 : 24,
      minScale: 0.78,
      maxScale: 0.96,
    );
    final isDoubleDigit = index >= 9;
    final width = isDoubleDigit ? size * 1.26 : size;

    return Align(
      alignment: _alignmentFrom(step.position),
      child: Semantics(
        button: true,
        label: step.title,
        child: Material(
          color: AppColors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              width: width,
              height: size,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(99),
                color: isSelected ? colorScheme.primary : colorScheme.surface,
                border: Border.all(
                  color: isSelected
                      ? colorScheme.onPrimary.withValues(alpha: 0.90)
                      : colorScheme.primary.withValues(alpha: 0.60),
                  width: isSelected ? 2 : 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withValues(alpha: 0.20),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: isSelected
                        ? colorScheme.onPrimary
                        : colorScheme.primary,
                    fontVariations: AppTheme.medium,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MillMapStepPager extends StatelessWidget {
  const _MillMapStepPager({
    required this.controller,
    required this.currentIndex,
    required this.steps,
    required this.onPageChanged,
  });

  final PageController controller;
  final int currentIndex;
  final List<_MillMapStep> steps;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: responsive.value(224, minScale: 0.95, maxScale: 1.08),
          child: PageView.builder(
            controller: controller,
            itemCount: steps.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              return Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.value(2),
                  ),
                  child: _MillMapStepCard(currentIndex: index, steps: steps),
                ),
              );
            },
          ),
        ),
        SizedBox(height: responsive.value(2)),
        _CarouselDots(
          count: steps.length,
          currentIndex: currentIndex,
          onDotSelected: (index) {
            controller.animateToPage(
              index,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
            );
          },
        ),
      ],
    );
  }
}

class _CarouselDots extends StatelessWidget {
  const _CarouselDots({
    required this.count,
    required this.currentIndex,
    required this.onDotSelected,
  });

  final int count;
  final int currentIndex;
  final ValueChanged<int> onDotSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var index = 0; index < count; index++)
          Semantics(
            button: true,
            selected: index == currentIndex,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onDotSelected(index),
              child: Padding(
                padding: EdgeInsets.all(responsive.value(4)),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: responsive.value(index == currentIndex ? 18 : 6),
                  height: responsive.value(6),
                  decoration: BoxDecoration(
                    color: index == currentIndex
                        ? colorScheme.primary
                        : colorScheme.primary.withValues(alpha: 0.24),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MillMapStepCard extends StatelessWidget {
  const _MillMapStepCard({required this.currentIndex, required this.steps});

  final int currentIndex;
  final List<_MillMapStep> steps;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final step = steps[currentIndex];

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(520)),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.24),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(responsive.value(AppSpacing.md)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colorScheme.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.22),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
                      child: Icon(
                        step.icon,
                        color: colorScheme.onPrimary,
                        size: responsive.icon(24),
                      ),
                    ),
                  ),
                  SizedBox(width: responsive.value(AppSpacing.sm)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: colorScheme.primary.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: colorScheme.primary.withValues(
                                alpha: 0.18,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: responsive.value(AppSpacing.sm),
                              vertical: responsive.value(3),
                            ),
                            child: Text(
                              l10n.academyMapStepCount(
                                currentIndex + 1,
                                steps.length,
                              ),
                              maxLines: 1,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.primary,
                                fontVariations: AppTheme.medium,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: responsive.value(AppSpacing.xs)),
                        Text(
                          step.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: responsive.text(20),
                            fontVariations: AppTheme.medium,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: responsive.value(AppSpacing.sm)),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.08 : 0.24,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colorScheme.onSurface.withValues(alpha: 0.06),
                  ),
                ),
                child: Padding(
                  padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
                  child: Text(
                    step.description,
                    maxLines: 6,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      height: 1.24,
                      fontVariations: AppTheme.expandedRegular,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MillMapStep {
  const _MillMapStep({
    required this.title,
    required this.description,
    required this.icon,
    required this.position,
  });

  final String title;
  final String description;
  final IconData icon;
  final Offset position;
}

List<_MillMapStep> _buildMillMapSteps(AppLocalizations l10n) {
  return [
    _MillMapStep(
      title: l10n.academyMapTruckTitle,
      description: l10n.academyMapTruckDescription,
      icon: Icons.local_shipping_outlined,
      position: const Offset(0.952, 0.688),
    ),
    _MillMapStep(
      title: l10n.academyMapReceptionTitle,
      description: l10n.academyMapReceptionDescription,
      icon: Icons.scale_outlined,
      position: const Offset(0.026, 0.905),
    ),
    _MillMapStep(
      title: l10n.academyMapCleaningTitle,
      description: l10n.academyMapCleaningDescription,
      icon: Icons.water_drop_outlined,
      position: const Offset(0.242, 0.996),
    ),
    _MillMapStep(
      title: l10n.academyMapHopperTitle,
      description: l10n.academyMapHopperDescription,
      icon: Icons.keyboard_double_arrow_up_outlined,
      position: const Offset(0.336, 0.996),
    ),
    _MillMapStep(
      title: l10n.academyMapMillingTitle,
      description: l10n.academyMapMillingDescription,
      icon: Icons.settings_outlined,
      position: const Offset(0.450, 0.996),
    ),
    _MillMapStep(
      title: l10n.academyMapBeatingTitle,
      description: l10n.academyMapBeatingDescription,
      icon: Icons.blur_circular_outlined,
      position: const Offset(0.818, 0.753),
    ),
    _MillMapStep(
      title: l10n.academyMapExtractionTitle,
      description: l10n.academyMapExtractionDescription,
      icon: Icons.opacity_outlined,
      position: const Offset(0.816, 0.516),
    ),
    _MillMapStep(
      title: l10n.academyMapCentrifugeTitle,
      description: l10n.academyMapCentrifugeDescription,
      icon: Icons.cyclone_outlined,
      position: const Offset(0.795, 0.339),
    ),
    _MillMapStep(
      title: l10n.academyMapCellarTitle,
      description: l10n.academyMapCellarDescription,
      icon: Icons.inventory_2_outlined,
      position: const Offset(0.327, 0.699),
    ),
    _MillMapStep(
      title: l10n.academyMapLaboratoryTitle,
      description: l10n.academyMapLaboratoryDescription,
      icon: Icons.science_outlined,
      position: const Offset(0.267, 0.187),
    ),
    _MillMapStep(
      title: l10n.academyMapBottlingTitle,
      description: l10n.academyMapBottlingDescription,
      icon: Icons.local_drink_outlined,
      position: const Offset(0.477, 0.190),
    ),
    _MillMapStep(
      title: l10n.academyMapDispatchTitle,
      description: l10n.academyMapDispatchDescription,
      icon: Icons.inventory_outlined,
      position: const Offset(0.735, 0.188),
    ),
  ];
}

Alignment _alignmentFrom(Offset normalized) {
  return Alignment(normalized.dx * 2 - 1, normalized.dy * 2 - 1);
}
