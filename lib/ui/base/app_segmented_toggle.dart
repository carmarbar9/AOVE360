import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class AppSegmentedToggle extends StatelessWidget {
  const AppSegmentedToggle({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.width = 200,
    this.height = 20,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final effectiveHeight = responsive.value(height, minScale: 0.94);

    return LayoutBuilder(
      builder: (context, constraints) {
        final desiredWidth = responsive.value(
          width,
          minScale: 0.90,
          maxScale: 1,
        );
        final effectiveWidth = constraints.hasBoundedWidth
            ? desiredWidth.clamp(0.0, constraints.maxWidth).toDouble()
            : desiredWidth;

        return SizedBox(
          width: effectiveWidth,
          height: effectiveHeight,
          child: Row(
            children: [
              for (var index = 0; index < labels.length; index++) ...[
                Expanded(
                  child: _SlantedToggleSegment(
                    label: labels[index],
                    isSelected: index == selectedIndex,
                    onTap: () => onSelected(index),
                  ),
                ),
                if (index < labels.length - 1)
                  SizedBox(width: responsive.value(4, minScale: 0.90)),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SlantedToggleSegment extends StatelessWidget {
  const _SlantedToggleSegment({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final backgroundColor = isSelected
        ? colorScheme.primary
        : AppColors.lightGrey;
    final foregroundColor = isSelected ? AppColors.white : AppColors.black;

    return ClipPath(
      clipper: const _SlantedSegmentClipper(),
      child: Material(
        color: backgroundColor,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.value(8, minScale: 0.90),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foregroundColor,
                    fontSize: responsive.text(15),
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

class _SlantedSegmentClipper extends CustomClipper<Path> {
  const _SlantedSegmentClipper();

  @override
  Path getClip(Size size) {
    final slant = size.height * 0.70;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width - slant, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(slant, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant _SlantedSegmentClipper oldClipper) => false;
}
