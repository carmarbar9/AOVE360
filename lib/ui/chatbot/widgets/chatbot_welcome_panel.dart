import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/chatbot/chatbot_provider.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class ChatbotWelcomePanel extends StatelessWidget {
  const ChatbotWelcomePanel({
    super.key,
    required this.selectedCategory,
    required this.suggestions,
    required this.onCategorySelected,
    required this.onSuggestionSelected,
  });

  final ChatbotWelcomeCategory selectedCategory;
  final List<String> suggestions;
  final ValueChanged<ChatbotWelcomeCategory> onCategorySelected;
  final ValueChanged<String> onSuggestionSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return SingleChildScrollView(
      key: const PageStorageKey<String>('chatbot-welcome-scroll'),
      primary: false,
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        responsive.value(AppSpacing.md),
        responsive.pagePadding,
        responsive.value(AppSpacing.lg),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: responsive.contentMaxWidth(386),
          ),
          child: Column(
            children: [
              Text(
                l10n.chatbotWelcomeTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: responsive.text(28),
                  height: 1.08,
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
              SizedBox(height: responsive.value(34, minScale: 0.86)),
              Text(
                l10n.chatbotWelcomeMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontSize: responsive.text(20),
                  height: 1.06,
                  fontVariations: AppTheme.expandedRegular,
                ),
              ),
              SizedBox(height: responsive.value(40, minScale: 0.82)),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colorScheme.secondary.withValues(alpha: 0.80),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    responsive.value(AppSpacing.sm),
                    responsive.value(AppSpacing.md),
                    responsive.value(AppSpacing.sm),
                    responsive.value(AppSpacing.md),
                  ),
                  child: Column(
                    children: [
                      Text(
                        l10n.tryThis,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineLarge?.copyWith(
                          color: colorScheme.onSurface,
                          fontSize: responsive.text(26),
                          height: 1,
                          fontVariations: AppTheme.expandedRegular,
                        ),
                      ),
                      SizedBox(height: responsive.value(AppSpacing.md)),
                      _WelcomeCategorySelector(
                        selectedCategory: selectedCategory,
                        onSelected: onCategorySelected,
                      ),
                      SizedBox(height: responsive.value(AppSpacing.md)),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final suggestion in suggestions)
                              _WelcomeSuggestionLine(
                                text: suggestion,
                                onTap: () => onSuggestionSelected(suggestion),
                              ),
                          ],
                        ),
                      ),
                    ],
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

class _WelcomeSuggestionLine extends StatelessWidget {
  const _WelcomeSuggestionLine({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.xs),
            vertical: responsive.value(1, minScale: 0.90),
          ),
          child: Text(
            '· $text',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: responsive.text(15),
              height: 1.10,
              fontVariations: AppTheme.expandedRegular,
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeCategorySelector extends StatelessWidget {
  const _WelcomeCategorySelector({
    required this.selectedCategory,
    required this.onSelected,
  });

  final ChatbotWelcomeCategory selectedCategory;
  final ValueChanged<ChatbotWelcomeCategory> onSelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final l10n = context.l10n;

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: responsive.value(AppSpacing.xs),
      runSpacing: responsive.value(AppSpacing.xs),
      children: [
        for (final category in ChatbotWelcomeCategory.values)
          _WelcomeCategoryChip(
            label: _categoryLabel(category, l10n),
            isSelected: selectedCategory == category,
            onTap: () => onSelected(category),
          ),
      ],
    );
  }

  String _categoryLabel(ChatbotWelcomeCategory category, dynamic l10n) {
    return switch (category) {
      ChatbotWelcomeCategory.varieties => l10n.sheets,
      ChatbotWelcomeCategory.recommendations => l10n.recommendations,
      ChatbotWelcomeCategory.visit => l10n.visits,
      ChatbotWelcomeCategory.app => 'App',
    };
  }
}

class _WelcomeCategoryChip extends StatelessWidget {
  const _WelcomeCategoryChip({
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

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.sm),
            vertical: responsive.value(5, minScale: 0.92),
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? colorScheme.surface.withValues(alpha: 0.82)
                : colorScheme.surface.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? colorScheme.primary.withValues(alpha: 0.36)
                  : colorScheme.onSurface.withValues(alpha: 0.08),
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurface,
              fontSize: responsive.text(11),
              fontVariations: isSelected
                  ? AppTheme.medium
                  : AppTheme.expandedRegular,
            ),
          ),
        ),
      ),
    );
  }
}
