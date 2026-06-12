import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/ui/base/app_cached_image.dart';
import 'package:aove360/ui/shop/widgets/shop_formatters.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ShopExperienceCard extends StatefulWidget {
  const ShopExperienceCard({
    super.key,
    required this.experience,
    required this.trailing,
    required this.showDates,
  });

  final ExperienceModel experience;
  final Widget trailing;
  final bool showDates;

  @override
  State<ShopExperienceCard> createState() => _ShopExperienceCardState();
}

class _ShopExperienceCardState extends State<ShopExperienceCard> {
  final PageController _pageController = PageController();
  int _imageIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final experience = widget.experience;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    final l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.sm),
        responsive.value(AppSpacing.xs),
        responsive.value(AppSpacing.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            experience.localizedDisplayTitle(isEnglish),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: responsive.text(19),
              height: 1.05,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          _ExperienceImageCarousel(
            urls: experience.imageUrls,
            controller: _pageController,
            currentIndex: _imageIndex,
            onPageChanged: (index) => setState(() => _imageIndex = index),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          Text(
            experience.localizedDescription(isEnglish),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.88),
              fontSize: responsive.text(13),
              height: 1.08,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          _LocationButton(url: experience.location),
          SizedBox(height: responsive.value(AppSpacing.sm)),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: responsive.value(AppSpacing.xs),
            runSpacing: responsive.value(AppSpacing.xs),
            children: [
              _InfoPill(
                icon: Icons.schedule_outlined,
                label: _formatDuration(experience.durationMinutes),
              ),
              _InfoPill(
                icon: Icons.groups_2_outlined,
                label:
                    '${experience.minPeople}-${experience.maxPeople} ${l10n.personPlural}',
              ),
              _InfoPill(
                icon: Icons.sell_outlined,
                label:
                    '${formatShopCurrency(experience.price)} / ${l10n.personSingular}',
              ),
            ],
          ),
          SizedBox(height: responsive.value(AppSpacing.md)),
          if (widget.showDates) ...[
            _DateSummary(experience: experience),
            SizedBox(height: responsive.value(AppSpacing.md)),
          ],
          Align(alignment: Alignment.center, child: widget.trailing),
        ],
      ),
    );
  }

  String _formatDuration(int minutes) {
    if (minutes < 60) return '$minutes min';

    final hours = minutes ~/ 60;
    final remainingMinutes = minutes % 60;
    if (remainingMinutes == 0) return '$hours h';

    return '$hours h $remainingMinutes min';
  }
}

class _LocationButton extends StatelessWidget {
  const _LocationButton({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(320)),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => _openLocation(context),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.24),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.value(AppSpacing.md),
                  vertical: responsive.value(9, minScale: 0.92),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.place_outlined,
                      color: colorScheme.primary,
                      size: responsive.icon(18),
                    ),
                    SizedBox(width: responsive.value(AppSpacing.xs)),
                    Flexible(
                      child: Text(
                        l10n.googleMapsLocation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: responsive.text(12),
                          fontVariations: AppTheme.medium,
                        ),
                      ),
                    ),
                    SizedBox(width: responsive.value(AppSpacing.xs)),
                    Icon(
                      Icons.open_in_new_rounded,
                      color: colorScheme.primary,
                      size: responsive.icon(16),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openLocation(BuildContext context) async {
    final errorMessage = context.l10n.openLocationError;
    final uri = Uri.tryParse(url.trim());
    if (uri == null) {
      AppNavigator.showSnackBar(errorMessage, type: AppSnackBarType.error);
      return;
    }

    final didLaunch = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );

    if (!didLaunch) {
      AppNavigator.showSnackBar(errorMessage, type: AppSnackBarType.error);
    }
  }
}

class _ExperienceImageCarousel extends StatelessWidget {
  const _ExperienceImageCarousel({
    required this.urls,
    required this.controller,
    required this.currentIndex,
    required this.onPageChanged,
  });

  final List<String> urls;
  final PageController controller;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ColoredBox(
          color: colorScheme.secondary.withValues(alpha: 0.28),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (urls.isEmpty)
                Icon(
                  Icons.image_not_supported_outlined,
                  color: colorScheme.primary,
                  size: responsive.icon(34),
                )
              else
                PageView.builder(
                  controller: controller,
                  itemCount: urls.length,
                  onPageChanged: onPageChanged,
                  itemBuilder: (context, index) => AppCachedImage(
                    url: urls[index],
                    fit: BoxFit.cover,
                    errorIconSize: responsive.icon(30),
                  ),
                ),
              if (urls.length > 1)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: responsive.value(AppSpacing.xs),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var index = 0; index < urls.length; index++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: responsive.value(
                            index == currentIndex ? 18 : 7,
                            minScale: 0.90,
                          ),
                          height: responsive.value(7, minScale: 0.90),
                          margin: EdgeInsets.symmetric(
                            horizontal: responsive.value(3, minScale: 0.90),
                          ),
                          decoration: BoxDecoration(
                            color: index == currentIndex
                                ? colorScheme.primary
                                : colorScheme.surface.withValues(alpha: 0.80),
                            borderRadius: BorderRadius.circular(99),
                          ),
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

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(300)),
      padding: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.sm),
        vertical: responsive.value(6, minScale: 0.90),
      ),
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.14)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: colorScheme.primary, size: responsive.icon(15)),
          SizedBox(width: responsive.value(5, minScale: 0.90)),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: responsive.text(11),
                fontVariations: AppTheme.medium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DateSummary extends StatelessWidget {
  const _DateSummary({required this.experience});

  final ExperienceModel experience;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    final dates = experience.dates;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.secondary.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Padding(
        padding: EdgeInsets.all(responsive.value(AppSpacing.sm)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.scheduledDates,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: responsive.text(13),
                fontVariations: AppTheme.medium,
              ),
            ),
            SizedBox(height: responsive.value(AppSpacing.xs)),
            if (dates.isEmpty)
              Text(
                l10n.noDates,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.62),
                  fontVariations: AppTheme.expandedRegular,
                ),
              )
            else
              Wrap(
                spacing: responsive.value(AppSpacing.xs),
                runSpacing: responsive.value(AppSpacing.xs),
                children: [
                  for (final date in dates)
                    _InfoPill(
                      icon: Icons.event_available_outlined,
                      label: formatter.format(date.dateTime),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
