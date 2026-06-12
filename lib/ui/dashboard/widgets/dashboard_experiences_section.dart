import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_empty_state.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_formatters.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_pagination_controls.dart';
import 'package:aove360/ui/dashboard/widgets/dashboard_section_header.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class DashboardExperiencesSection extends StatelessWidget {
  const DashboardExperiencesSection({
    super.key,
    required this.reservations,
    required this.totalCount,
    required this.currentPage,
    required this.pageCount,
    required this.onReservationTap,
    required this.onPageChanged,
  });

  final List<AdminDashboardExperienceReservationModel> reservations;
  final int totalCount;
  final int currentPage;
  final int pageCount;
  final ValueChanged<String> onReservationTap;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final l10n = context.l10n;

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
          DashboardSectionHeader(
            title: l10n.reservedExperiencesTitle,
            count: totalCount,
            icon: Icons.event_available_outlined,
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          if (totalCount == 0)
            DashboardEmptyState(
              title: l10n.emptyDashboardExperiencesTitle,
              text: l10n.emptyCompletedExperiencesText,
              icon: Icons.event_outlined,
            )
          else
            Column(
              children: [
                for (var index = 0; index < reservations.length; index++) ...[
                  _DashboardExperienceCard(
                    reservation: reservations[index],
                    onTap: () => onReservationTap(reservations[index].id),
                  ),
                  if (index != reservations.length - 1)
                    SizedBox(height: responsive.value(AppSpacing.xs)),
                ],
                DashboardPaginationControls(
                  currentPage: currentPage,
                  pageCount: pageCount,
                  totalCount: totalCount,
                  onPageChanged: onPageChanged,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _DashboardExperienceCard extends StatelessWidget {
  const _DashboardExperienceCard({
    required this.reservation,
    required this.onTap,
  });

  final AdminDashboardExperienceReservationModel reservation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final accentColor = colorScheme.primary;
    final l10n = context.l10n;
    final peopleLabel = reservation.peopleCount == 1
        ? l10n.personSingular
        : l10n.personPlural;
    final clientLabel = reservation.reservationCount == 1
        ? l10n.clientSingular
        : l10n.clientPlural;

    return Material(
      color: AppColors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.secondary.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: accentColor.withValues(alpha: 0.18)),
          ),
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: Container(
                  width: responsive.value(4, minScale: 0.94),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.82),
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(8),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  responsive.value(AppSpacing.sm) +
                      responsive.value(4, minScale: 0.94),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                  responsive.value(AppSpacing.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: responsive.value(5, minScale: 0.94),
                      runSpacing: responsive.value(4, minScale: 0.94),
                      children: [
                        _MetaPill(
                          icon: Icons.event_available_outlined,
                          text: l10n.reservationShortId(reservation.shortId),
                          color: accentColor,
                          highlighted: true,
                        ),
                        _MetaPill(
                          icon: Icons.calendar_today_outlined,
                          text: formatDashboardDate(reservation.dateTime),
                          color: accentColor,
                        ),
                        _MetaPill(
                          icon: Icons.schedule_outlined,
                          text: l10n.shiftTime(
                            formatDashboardTime(reservation.dateTime),
                          ),
                          color: accentColor,
                        ),
                        _MetaPill(
                          icon: Icons.groups_2_outlined,
                          text: '${reservation.peopleCount} $peopleLabel',
                          color: accentColor,
                        ),
                        _MetaPill(
                          icon: Icons.person_outline,
                          text: '${reservation.reservationCount} $clientLabel',
                          color: accentColor,
                        ),
                      ],
                    ),
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    Text(
                      reservation.experienceName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: responsive.text(14),
                        fontVariations: AppTheme.medium,
                      ),
                    ),
                    SizedBox(height: responsive.value(AppSpacing.sm)),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            formatDashboardPrice(reservation.finalPrice),
                            maxLines: 1,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: accentColor,
                              fontSize: responsive.text(15),
                              fontVariations: AppTheme.medium,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: accentColor,
                          size: responsive.icon(24),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.icon,
    required this.text,
    required this.color,
    this.highlighted = false,
  });

  final IconData icon;
  final String text;
  final Color color;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final effectiveColor = highlighted
        ? color
        : colorScheme.onSurface.withValues(alpha: 0.62);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(6, minScale: 0.94),
        vertical: responsive.value(3, minScale: 0.94),
      ),
      decoration: BoxDecoration(
        color: highlighted
            ? color.withValues(alpha: 0.08)
            : colorScheme.surface.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: responsive.icon(12), color: effectiveColor),
          SizedBox(width: responsive.value(3, minScale: 0.94)),
          Text(
            text,
            maxLines: 1,
            style: theme.textTheme.bodySmall?.copyWith(
              color: effectiveColor,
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
