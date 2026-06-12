import 'package:aove360/data/models/aggregates/chat_message_model.dart';
import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/l10n/l10n_extensions.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/utils/responsive.dart';
import 'package:aove360/utils/theme.dart';
import 'package:eva_icons_flutter/eva_icons_flutter.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatbotConversationArea extends StatelessWidget {
  const ChatbotConversationArea({
    super.key,
    required this.controller,
    required this.messages,
    required this.showTyping,
    required this.onQuickReplySelected,
    required this.onClearChat,
  });

  final ScrollController controller;
  final List<ChatMessageModel> messages;
  final bool showTyping;
  final ValueChanged<String> onQuickReplySelected;
  final VoidCallback onClearChat;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Stack(
      children: [
        _ChatMessagesList(
          controller: controller,
          messages: messages,
          showTyping: showTyping,
          topPadding: responsive.value(52),
          onQuickReplySelected: onQuickReplySelected,
        ),
        Positioned(
          top: responsive.value(AppSpacing.xs),
          right: responsive.pagePadding,
          child: _ClearChatButton(onTap: onClearChat),
        ),
      ],
    );
  }
}

class _ClearChatButton extends StatelessWidget {
  const _ClearChatButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.22),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.value(AppSpacing.sm),
              vertical: responsive.value(AppSpacing.xs),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.clear,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontSize: responsive.text(11),
                    fontVariations: AppTheme.medium,
                  ),
                ),
                SizedBox(width: responsive.value(4)),
                Icon(
                  EvaIcons.trash2Outline,
                  color: colorScheme.primary,
                  size: responsive.icon(16),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatMessagesList extends StatelessWidget {
  const _ChatMessagesList({
    required this.controller,
    required this.messages,
    required this.showTyping,
    required this.topPadding,
    required this.onQuickReplySelected,
  });

  final ScrollController controller;
  final List<ChatMessageModel> messages;
  final bool showTyping;
  final double topPadding;
  final ValueChanged<String> onQuickReplySelected;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return ListView.separated(
      key: const PageStorageKey<String>('chatbot-conversation-scroll'),
      controller: controller,
      primary: false,
      physics: const ClampingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        responsive.pagePadding,
        topPadding,
        responsive.pagePadding,
        responsive.value(AppSpacing.lg),
      ),
      itemCount: messages.length + (showTyping ? 1 : 0),
      separatorBuilder: (_, __) =>
          SizedBox(height: responsive.value(AppSpacing.sm)),
      itemBuilder: (context, index) {
        if (index == messages.length) {
          return const _TypingBubble();
        }

        final message = messages[index];
        return _ChatMessageBubble(
          message: message,
          onQuickReplySelected: onQuickReplySelected,
        );
      },
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.secondary.withValues(alpha: 0.34),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(14),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(14),
          ),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.16),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: responsive.value(AppSpacing.md),
            vertical: responsive.value(AppSpacing.sm),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var index = 0; index < 3; index++)
                    _TypingDot(progress: _controller.value, index: index),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TypingDot extends StatelessWidget {
  const _TypingDot({required this.progress, required this.index});

  final double progress;
  final int index;

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final colorScheme = Theme.of(context).colorScheme;
    final phase = (progress + index * 0.18) % 1;
    final opacity = phase < 0.5 ? 0.35 + phase * 1.2 : 0.95 - (phase - 0.5);

    return Padding(
      padding: EdgeInsets.only(right: index == 2 ? 0 : responsive.value(4)),
      child: Opacity(
        opacity: opacity.clamp(0.35, 0.95),
        child: SizedBox.square(
          dimension: responsive.value(7, minScale: 0.92, maxScale: 1.04),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ChatMessageBubble extends StatelessWidget {
  const _ChatMessageBubble({
    required this.message,
    required this.onQuickReplySelected,
  });

  final ChatMessageModel message;
  final ValueChanged<String> onQuickReplySelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isUser = message.isUser;
    final bubbleColor = isUser
        ? colorScheme.primary.withValues(alpha: 0.16)
        : colorScheme.secondary.withValues(alpha: 0.34);
    final borderColor = isUser
        ? colorScheme.primary.withValues(alpha: 0.34)
        : colorScheme.primary.withValues(alpha: 0.16);
    final alignment = isUser ? Alignment.centerRight : Alignment.centerLeft;

    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: responsive.contentMaxWidth(326)),
        child: Column(
          crossAxisAlignment: isUser
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: bubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(14),
                  topRight: const Radius.circular(14),
                  bottomLeft: Radius.circular(isUser ? 14 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 14),
                ),
                border: Border.all(color: borderColor),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.value(AppSpacing.md),
                  vertical: responsive.value(AppSpacing.sm),
                ),
                child: Text(
                  message.text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    height: 1.18,
                    fontVariations: AppTheme.expandedRegular,
                  ),
                ),
              ),
            ),
            if (message.attachment != null) ...[
              SizedBox(height: responsive.value(AppSpacing.xs)),
              _AttachmentButton(attachment: message.attachment!),
            ],
            if (message.quickReplies.isNotEmpty) ...[
              SizedBox(height: responsive.value(AppSpacing.xs)),
              _QuickRepliesWrap(
                replies: message.quickReplies,
                onSelected: onQuickReplySelected,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AttachmentButton extends StatelessWidget {
  const _AttachmentButton({required this.attachment});

  final ChatbotAttachmentModel attachment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;
    final isMapLink = attachment.type == ChatbotAttachmentType.link;
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openAttachment(context, attachment),
        borderRadius: BorderRadius.circular(10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: colorScheme.primary.withValues(alpha: 0.28),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.10),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: responsive.value(AppSpacing.sm),
              vertical: responsive.value(AppSpacing.xs),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isMapLink
                      ? Icons.location_on_outlined
                      : Icons.picture_as_pdf_outlined,
                  color: colorScheme.primary,
                  size: responsive.icon(22),
                ),
                SizedBox(width: responsive.value(AppSpacing.xs)),
                Flexible(
                  child: Text(
                    attachment.localizedTitle(isEnglish),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colorScheme.onSurface,
                      fontSize: responsive.text(13),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                ),
                SizedBox(width: responsive.value(AppSpacing.xs)),
                Icon(
                  isMapLink
                      ? EvaIcons.navigation2Outline
                      : EvaIcons.downloadOutline,
                  color: colorScheme.primary,
                  size: responsive.icon(18),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openAttachment(
    BuildContext context,
    ChatbotAttachmentModel attachment,
  ) async {
    final uri = Uri.tryParse(attachment.url);
    final isMapLink = attachment.type == ChatbotAttachmentType.link;
    final errorMessage = isMapLink
        ? context.l10n.openLocationError
        : context.l10n.openDocumentError;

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

class _QuickRepliesWrap extends StatelessWidget {
  const _QuickRepliesWrap({required this.replies, required this.onSelected});

  final List<String> replies;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final responsive = context.responsive;
    final colorScheme = theme.colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxChipWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : responsive.contentMaxWidth(326);

        return Wrap(
          spacing: responsive.value(AppSpacing.xs),
          runSpacing: responsive.value(AppSpacing.xs),
          children: [
            for (final reply in replies)
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxChipWidth),
                child: ActionChip(
                  onPressed: () => onSelected(reply),
                  label: Text(
                    reply,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontSize: responsive.text(11),
                      fontVariations: AppTheme.medium,
                    ),
                  ),
                  avatar: Icon(
                    EvaIcons.messageCircleOutline,
                    size: responsive.icon(15),
                    color: colorScheme.primary,
                  ),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: colorScheme.primary.withValues(alpha: 0.10),
                  side: BorderSide(
                    color: colorScheme.primary.withValues(alpha: 0.18),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
