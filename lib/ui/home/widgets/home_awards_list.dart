import 'dart:async';

import 'package:aove360/data/models/entities/award_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/base/app_empty_state.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_scrollbar.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeAwardActions {
  const HomeAwardActions({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;
}

class HomeAwardsList extends StatefulWidget {
  const HomeAwardsList({super.key, required this.awards, this.actionsBuilder});

  final List<AwardModel> awards;
  final HomeAwardActions Function(AwardModel award)? actionsBuilder;

  @override
  State<HomeAwardsList> createState() => _HomeAwardsListState();
}

class _HomeAwardsListState extends State<HomeAwardsList> {
  static const Duration _awardMotionDuration = Duration(milliseconds: 280);

  late List<AwardModel> _visibleAwards;
  final Set<String> _removingAwardIds = {};
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _visibleAwards = widget.awards;
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant HomeAwardsList oldWidget) {
    super.didUpdateWidget(oldWidget);

    final incomingById = {for (final award in widget.awards) award.id: award};
    final incomingIds = incomingById.keys.toSet();
    final visibleIds = _visibleAwards.map((award) => award.id).toSet();
    final removedIds = visibleIds
        .where((id) => !incomingIds.contains(id))
        .where((id) => !_removingAwardIds.contains(id))
        .toList(growable: false);

    _removingAwardIds.removeWhere(incomingIds.contains);
    _removingAwardIds.addAll(removedIds);

    final nextVisibleAwards = <AwardModel>[];
    for (final award in _visibleAwards) {
      final updatedAward = incomingById[award.id];
      if (updatedAward != null) {
        nextVisibleAwards.add(updatedAward);
        continue;
      }

      if (_removingAwardIds.contains(award.id)) {
        nextVisibleAwards.add(award);
      }
    }

    final nextVisibleIds = nextVisibleAwards.map((award) => award.id).toSet();
    for (var index = 0; index < widget.awards.length; index++) {
      final award = widget.awards[index];
      if (nextVisibleIds.contains(award.id)) continue;

      nextVisibleAwards.insert(index.clamp(0, nextVisibleAwards.length), award);
      nextVisibleIds.add(award.id);
    }

    _visibleAwards = nextVisibleAwards;

    for (final id in removedIds) {
      unawaited(_removeAwardAfterAnimation(id));
    }
  }

  Future<void> _removeAwardAfterAnimation(String id) async {
    await Future<void>.delayed(_awardMotionDuration);
    if (!mounted) return;
    if (widget.awards.any((award) => award.id == id)) return;

    setState(() {
      _removingAwardIds.remove(id);
      _visibleAwards = _visibleAwards
          .where((award) => award.id != id)
          .toList(growable: false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    if (widget.awards.isEmpty && _visibleAwards.isEmpty) {
      return _EmptyAwardsState(canManage: widget.actionsBuilder != null);
    }

    return AppScrollbar(
      right: 5,
      child: ListView.builder(
        key: const PageStorageKey<String>('home-awards-list-scroll'),
        controller: _scrollController,
        primary: false,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.only(
          top: responsive.value(AppSpacing.xs),
          bottom: AppBottomNavBar.contentBottomPadding(context),
        ),
        itemCount: _visibleAwards.length,
        itemBuilder: (context, index) {
          final award = _visibleAwards[index];
          final isRemoving = _removingAwardIds.contains(award.id);

          return _AwardMotion(
            key: ValueKey(award.id),
            isRemoving: isRemoving,
            child: _AwardSection(
              award: award,
              actions: isRemoving ? null : widget.actionsBuilder?.call(award),
              bottomPadding: index == _visibleAwards.length - 1
                  ? 0
                  : responsive.value(AppSpacing.md),
            ),
          );
        },
      ),
    );
  }
}

class _AwardMotion extends StatelessWidget {
  const _AwardMotion({
    super.key,
    required this.isRemoving,
    required this.child,
  });

  final bool isRemoving;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!isRemoving) {
      return child;
    }

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 1, end: 0),
      duration: _HomeAwardsListState._awardMotionDuration,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return ClipRect(
          child: Align(
            heightFactor: value,
            child: Opacity(
              opacity: value,
              child: Transform.translate(
                offset: Offset(0, 14 * (1 - value)),
                child: Transform.scale(
                  scale: 0.985 + value * 0.015,
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
      child: child,
    );
  }
}

class _AwardSection extends StatelessWidget {
  const _AwardSection({
    required this.award,
    required this.actions,
    required this.bottomPadding,
  });

  final AwardModel award;
  final HomeAwardActions? actions;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.xs),
        responsive.pagePadding,
        bottomPadding,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(430),
          ),
          child: _AwardCard(award: award, actions: actions),
        ),
      ),
    );
  }
}

class _AwardCard extends StatelessWidget {
  const _AwardCard({required this.award, required this.actions});

  final AwardModel award;
  final HomeAwardActions? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(8);
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: borderRadius,
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.30 : 0.16),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: isDark ? 0.32 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _AwardShowcase(
              awardImage: award.awardImage,
              productImage: award.productImage,
              actions: actions,
            ),
            _AwardCopyPanel(
              title: award.localizedTitle(isEnglish),
              description: award.localizedDescription(isEnglish),
              year: award.year,
            ),
          ],
        ),
      ),
    );
  }
}

class _AwardShowcase extends StatelessWidget {
  const _AwardShowcase({
    required this.awardImage,
    required this.productImage,
    required this.actions,
  });

  final String awardImage;
  final String productImage;
  final HomeAwardActions? actions;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final height = responsive.value(214, minScale: 0.88, maxScale: 1.06);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Positioned.fill(child: _AwardShowcaseBackdrop()),
          const Positioned.fill(child: _AwardDiagonalDivider()),
          Positioned(
            top: responsive.value(AppSpacing.xs, minScale: 0.88),
            left: responsive.value(AppSpacing.lg, minScale: 0.88),
            child: _AwardVisualLabel(text: context.l10n.award),
          ),
          Positioned(
            bottom: responsive.value(AppSpacing.xs, minScale: 0.88),
            right: responsive.value(AppSpacing.lg, minScale: 0.88),
            child: _AwardVisualLabel(text: context.l10n.awardedProduct),
          ),
          Positioned.fill(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final awardSize = (constraints.maxWidth * 0.36)
                    .clamp(96.0, responsive.value(138))
                    .toDouble();
                final productSize = (constraints.maxWidth * 0.52)
                    .clamp(132.0, responsive.value(188))
                    .toDouble();

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(
                      left: responsive.value(24, minScale: 0.78),
                      bottom: responsive.value(32, minScale: 0.86),
                      child: Opacity(
                        opacity: 0.96,
                        child: _AwardImageButton(
                          url: awardImage,
                          size: awardSize,
                          semanticLabel: context.l10n.viewAwardImage,
                        ),
                      ),
                    ),
                    Positioned(
                      right: responsive.value(20, minScale: 0.78),
                      bottom: responsive.value(14, minScale: 0.86),
                      child: _AwardImageButton(
                        url: productImage,
                        size: productSize,
                        semanticLabel: context.l10n.viewAwardProductImage,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          if (actions != null)
            Positioned(
              top: responsive.value(AppSpacing.sm),
              right: responsive.value(AppSpacing.sm),
              child: _AwardActions(actions: actions!),
            ),
        ],
      ),
    );
  }
}

class _AwardVisualLabel extends StatelessWidget {
  const _AwardVisualLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface.withValues(alpha: isDark ? 0.58 : 0.46),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: isDark ? 0.20 : 0.16),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.sm),
            vertical: responsive.value(3, minScale: 0.90),
          ),
          child: Text(
            text.toUpperCase(),
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.64),
              fontSize: responsive.text(10.5),
              height: 1,
              fontVariations: AppTheme.medium,
            ),
          ),
        ),
      ),
    );
  }
}

class _AwardDiagonalDivider extends StatelessWidget {
  const _AwardDiagonalDivider();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return IgnorePointer(
      child: CustomPaint(
        painter: _AwardDiagonalDividerPainter(
          shadowColor: colorScheme.shadow.withValues(
            alpha: isDark ? 0.18 : 0.08,
          ),
          lineColor: colorScheme.primary.withValues(
            alpha: isDark ? 0.34 : 0.24,
          ),
          highlightColor: AppColors.white.withValues(
            alpha: isDark ? 0.07 : 0.22,
          ),
        ),
      ),
    );
  }
}

class _AwardDiagonalDividerPainter extends CustomPainter {
  const _AwardDiagonalDividerPainter({
    required this.shadowColor,
    required this.lineColor,
    required this.highlightColor,
  });

  final Color shadowColor;
  final Color lineColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final start = Offset(size.width * 0.43, 0);
    final end = Offset(size.width * 0.57, size.height);

    canvas
      ..drawLine(
        start.translate(2, 0),
        end.translate(2, 0),
        Paint()
          ..color = shadowColor
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        start,
        end,
        Paint()
          ..color = lineColor
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      )
      ..drawLine(
        start.translate(-2, 0),
        end.translate(-2, 0),
        Paint()
          ..color = highlightColor
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _AwardDiagonalDividerPainter oldDelegate) {
    return oldDelegate.shadowColor != shadowColor ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}

class _AwardCopyPanel extends StatelessWidget {
  const _AwardCopyPanel({
    required this.title,
    required this.description,
    required this.year,
  });

  final String title;
  final String description;
  final int? year;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final year = this.year;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          top: BorderSide(
            color: colorScheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          responsive.value(AppSpacing.lg),
          responsive.value(AppSpacing.md),
          responsive.value(AppSpacing.lg),
          responsive.value(AppSpacing.lg),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (year != null) ...[
              _AwardLabel(text: year.toString()),
              SizedBox(height: responsive.value(AppSpacing.sm)),
            ],
            Text(
              title,
              textAlign: TextAlign.left,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
                fontSize: responsive.text(20),
                height: 1.05,
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.sm)),
            SizedBox(
              width: responsive.value(58, minScale: 0.90, maxScale: 1.0),
              child: Divider(
                height: responsive.value(8, minScale: 0.90),
                thickness: 2,
                color: colorScheme.primary.withValues(alpha: 0.72),
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.xs)),
            Text(
              description,
              textAlign: TextAlign.left,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.76),
                fontSize: responsive.text(12.5),
                height: 1.20,
                fontVariations: AppTheme.expandedRegular,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AwardLabel extends StatelessWidget {
  const _AwardLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(
          color: colorScheme.primary.withValues(alpha: isDark ? 0.32 : 0.20),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.value(AppSpacing.md),
          vertical: responsive.value(5, minScale: 0.90),
        ),
        child: Text(
          text.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            color: colorScheme.primary,
            fontSize: responsive.text(13),
            height: 1,
            fontVariations: AppTheme.medium,
          ),
        ),
      ),
    );
  }
}

class _AwardShowcaseBackdrop extends StatelessWidget {
  const _AwardShowcaseBackdrop();

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final plateColor = Color.lerp(
      colorScheme.surface,
      colorScheme.primary,
      isDark ? 0.22 : 0.30,
    )!;
    final plateHighlightColor = Color.lerp(
      colorScheme.surface,
      colorScheme.primary,
      isDark ? 0.12 : 0.15,
    )!;
    final plateBorderColor = colorScheme.primary.withValues(
      alpha: isDark ? 0.52 : 0.38,
    );
    final plateEdgeHighlightColor = AppColors.white.withValues(
      alpha: isDark ? 0.10 : 0.30,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _AwardPatternBackdropPainter(
              baseColor: colorScheme.primary.withValues(
                alpha: isDark ? 0.18 : 0.13,
              ),
              washColor: colorScheme.secondary.withValues(
                alpha: isDark ? 0.08 : 0.26,
              ),
              highlightColor: AppColors.white.withValues(
                alpha: isDark ? 0.04 : 0.16,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final layout = _AwardPlateLayout.fromSize(
                constraints.biggest,
                responsive: responsive,
              );

              return Stack(
                children: [
                  Positioned(
                    left: layout.awardLeft,
                    top: layout.awardTop,
                    width: layout.awardWidth,
                    height: layout.awardHeight,
                    child: _AwardDiagonalPlate(
                      side: _AwardPlateSide.left,
                      reverseGradient: true,
                      color: plateColor,
                      highlightColor: plateHighlightColor,
                      borderColor: plateBorderColor,
                      edgeHighlightColor: plateEdgeHighlightColor,
                    ),
                  ),
                  Positioned(
                    right: layout.productRight,
                    bottom: layout.productBottom,
                    width: layout.productWidth,
                    height: layout.productHeight,
                    child: _AwardDiagonalPlate(
                      side: _AwardPlateSide.right,
                      color: plateColor,
                      highlightColor: plateHighlightColor,
                      borderColor: plateBorderColor,
                      edgeHighlightColor: plateEdgeHighlightColor,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _AwardPlateLayout {
  const _AwardPlateLayout({
    required this.awardLeft,
    required this.awardTop,
    required this.awardWidth,
    required this.awardHeight,
    required this.productRight,
    required this.productBottom,
    required this.productWidth,
    required this.productHeight,
  });

  final double awardLeft;
  final double awardTop;
  final double awardWidth;
  final double awardHeight;
  final double productRight;
  final double productBottom;
  final double productWidth;
  final double productHeight;

  static _AwardPlateLayout fromSize(
    Size size, {
    required AppResponsiveData responsive,
  }) {
    final awardTop = responsive.value(34, minScale: 0.88);
    final awardHeight = responsive.value(68, minScale: 0.88, maxScale: 1.04);
    const awardLeft = 0.0;
    final awardWidth = _leftPlateWidth(
      size: size,
      top: awardTop,
      height: awardHeight,
      left: awardLeft,
      preferredWidth: responsive.value(194, minScale: 0.88, maxScale: 1.06),
    );

    final productBottom = responsive.value(28, minScale: 0.88);
    final productHeight = responsive.value(80, minScale: 0.88, maxScale: 1.04);
    final productTop = size.height - productBottom - productHeight;
    const productRight = 0.0;
    final productWidth = _rightPlateWidth(
      size: size,
      top: productTop,
      height: productHeight,
      right: productRight,
      preferredWidth: responsive.value(220, minScale: 0.88, maxScale: 1.06),
    );

    return _AwardPlateLayout(
      awardLeft: awardLeft,
      awardTop: awardTop,
      awardWidth: awardWidth,
      awardHeight: awardHeight,
      productRight: productRight,
      productBottom: productBottom,
      productWidth: productWidth,
      productHeight: productHeight,
    );
  }

  static const double _diagonalClearance = 16;
  static const double _topFactor = 0.43;
  static const double _bottomFactor = 0.57;

  static double _leftPlateWidth({
    required Size size,
    required double top,
    required double height,
    required double left,
    required double preferredWidth,
  }) {
    final diagonalX = _diagonalXAt(size, top);
    final maxWidth = diagonalX - _diagonalClearance - left;

    return _boundedWidth(
      preferredWidth: preferredWidth,
      minimumWidth: 96,
      maxWidth: maxWidth,
    );
  }

  static double _rightPlateWidth({
    required Size size,
    required double top,
    required double height,
    required double right,
    required double preferredWidth,
  }) {
    final diagonalX = _diagonalXAt(size, top + height);
    final maxWidth = size.width - diagonalX - _diagonalClearance - right;

    return _boundedWidth(
      preferredWidth: preferredWidth,
      minimumWidth: 112,
      maxWidth: maxWidth,
    );
  }

  static double _boundedWidth({
    required double preferredWidth,
    required double minimumWidth,
    required double maxWidth,
  }) {
    if (maxWidth <= minimumWidth) return maxWidth.clamp(0.0, minimumWidth);
    if (preferredWidth <= maxWidth) return preferredWidth;

    return maxWidth;
  }

  static double _diagonalXAt(Size size, double y) {
    final progress = (y / size.height).clamp(0.0, 1.0);
    final factor = _topFactor + (_bottomFactor - _topFactor) * progress;

    return size.width * factor;
  }
}

class _AwardDiagonalPlate extends StatelessWidget {
  const _AwardDiagonalPlate({
    required this.side,
    required this.color,
    required this.highlightColor,
    required this.borderColor,
    required this.edgeHighlightColor,
    this.reverseGradient = false,
  });

  final _AwardPlateSide side;
  final Color color;
  final Color highlightColor;
  final Color borderColor;
  final Color edgeHighlightColor;
  final bool reverseGradient;

  @override
  Widget build(BuildContext context) {
    final endColor = Color.lerp(color, highlightColor, 0.12)!;

    return ClipPath(
      clipper: _AwardDiagonalPlateClipper(side),
      child: CustomPaint(
        foregroundPainter: _AwardDiagonalPlateBorderPainter(
          side: side,
          borderColor: borderColor,
          highlightColor: edgeHighlightColor,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: reverseGradient
                  ? Alignment.bottomRight
                  : Alignment.topLeft,
              end: reverseGradient ? Alignment.topLeft : Alignment.bottomRight,
              colors: [highlightColor, color, endColor],
              stops: const [0.0, 0.46, 1.0],
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

enum _AwardPlateSide { left, right }

class _AwardDiagonalPlateClipper extends CustomClipper<Path> {
  const _AwardDiagonalPlateClipper(this.side);

  final _AwardPlateSide side;

  @override
  Path getClip(Size size) {
    final inset = size.height * 0.34;

    return switch (side) {
      _AwardPlateSide.left =>
        Path()
          ..moveTo(0, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width - inset, size.height)
          ..lineTo(0, size.height)
          ..close(),
      _AwardPlateSide.right =>
        Path()
          ..moveTo(inset, 0)
          ..lineTo(size.width, 0)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
    };
  }

  @override
  bool shouldReclip(covariant _AwardDiagonalPlateClipper oldClipper) {
    return oldClipper.side != side;
  }
}

class _AwardDiagonalPlateBorderPainter extends CustomPainter {
  const _AwardDiagonalPlateBorderPainter({
    required this.side,
    required this.borderColor,
    required this.highlightColor,
  });

  final _AwardPlateSide side;
  final Color borderColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _AwardDiagonalPlateClipper(side).getClip(size);
    final topHighlightStart = side == _AwardPlateSide.left
        ? const Offset(1, 1)
        : Offset(size.height * 0.34 + 1, 1);

    canvas
      ..drawPath(
        path,
        Paint()
          ..color = borderColor.withValues(alpha: 0.18)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = borderColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.35
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawLine(
        topHighlightStart,
        Offset(size.width - 1, 1),
        Paint()
          ..color = highlightColor
          ..strokeWidth = 1
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _AwardDiagonalPlateBorderPainter oldDelegate) {
    return oldDelegate.side != side ||
        oldDelegate.borderColor != borderColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}

class _AwardPatternBackdropPainter extends CustomPainter {
  const _AwardPatternBackdropPainter({
    required this.baseColor,
    required this.washColor,
    required this.highlightColor,
  });

  final Color baseColor;
  final Color washColor;
  final Color highlightColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final basePaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [baseColor, washColor, AppColors.transparent],
        stops: const [0.0, 0.64, 1.0],
      ).createShader(rect);
    canvas.drawRect(rect, basePaint);

    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.74, -0.46),
        radius: 0.84,
        colors: [highlightColor, AppColors.transparent],
      ).createShader(rect);
    canvas.drawRect(rect, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _AwardPatternBackdropPainter oldDelegate) {
    return oldDelegate.baseColor != baseColor ||
        oldDelegate.washColor != washColor ||
        oldDelegate.highlightColor != highlightColor;
  }
}

class _AwardImageButton extends StatelessWidget {
  const _AwardImageButton({
    required this.url,
    required this.size,
    required this.semanticLabel,
  });

  final String url;
  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Semantics(
      image: true,
      label: semanticLabel,
      child: AppCachedImage(
        url: url,
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholderColor: AppColors.transparent,
        errorIconSize: responsive.icon(28),
        errorBuilder: (context) => SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(
              Icons.image_not_supported_outlined,
              color: colorScheme.primary,
              size: responsive.icon(28),
            ),
          ),
        ),
      ),
    );
  }
}

class _AwardActions extends StatelessWidget {
  const _AwardActions({required this.actions});

  final HomeAwardActions actions;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final l10n = context.l10n;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppGlassCircleButton(
          semanticLabel: l10n.editAward,
          onTap: actions.onEdit,
          size: 40,
          showShadow: false,
          child: Icon(EvaIcons.edit2Outline, size: responsive.icon(21)),
        ),
        SizedBox(width: responsive.value(AppSpacing.xs)),
        AppGlassCircleButton(
          semanticLabel: l10n.deleteAward,
          onTap: actions.onDelete,
          size: 40,
          showShadow: false,
          child: Icon(Icons.delete_outline_rounded, size: responsive.icon(21)),
        ),
      ],
    );
  }
}

class _EmptyAwardsState extends StatelessWidget {
  const _EmptyAwardsState({required this.canManage});

  final bool canManage;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: Icons.emoji_events_outlined,
      title: context.l10n.emptyAwardsTitle,
      message: canManage
          ? context.l10n.emptyAwardsAdminMessage
          : context.l10n.emptyAwardsClientMessage,
    );
  }
}
