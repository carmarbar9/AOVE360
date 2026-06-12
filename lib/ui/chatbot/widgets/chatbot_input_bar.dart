import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/ui/base/app_glass_circle_button.dart';
import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

class ChatbotInputBar extends StatelessWidget {
  const ChatbotInputBar({
    super.key,
    required this.controller,
    required this.isSending,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return SafeArea(
      top: false,
      minimum: EdgeInsets.symmetric(
        horizontal: responsive.value(AppSpacing.sm),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.84),
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.shadow.withValues(alpha: 0.08),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            responsive.value(AppSpacing.md),
            responsive.value(AppSpacing.sm),
            responsive.value(AppSpacing.sm),
            responsive.value(AppSpacing.sm),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  minLines: 1,
                  maxLines: 4,
                  enabled: !isSending,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => onSend(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontVariations: AppTheme.expandedRegular,
                  ),
                  decoration: InputDecoration(
                    hintText: context.l10n.chatbotInputHint,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: responsive.value(AppSpacing.sm),
                    ),
                  ),
                ),
              ),
              SizedBox(width: responsive.value(AppSpacing.xs)),
              AppGlassCircleButton(
                semanticLabel: context.l10n.sendMessage,
                onTap: isSending ? () {} : onSend,
                size: 40,
                showShadow: false,
                child: isSending
                    ? AppLoadingOverlay(
                        size: responsive.icon(16),
                        fullScreen: false,
                      )
                    : Icon(
                        Icons.arrow_upward_rounded,
                        size: responsive.icon(19),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
