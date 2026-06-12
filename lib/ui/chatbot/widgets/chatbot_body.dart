import 'dart:async';

import 'package:aove360/ui/base/app_loading_overlay.dart';
import 'package:aove360/ui/chatbot/chatbot_provider.dart';
import 'package:aove360/ui/chatbot/widgets/chatbot_conversation_area.dart';
import 'package:aove360/ui/chatbot/widgets/chatbot_welcome_panel.dart';
import 'package:flutter/material.dart';

class ChatbotBody extends StatelessWidget {
  const ChatbotBody({super.key, required this.provider});

  final ChatbotProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isLoading && provider.messages.isEmpty) {
      return const Center(
        child: AppLoadingOverlay(size: 86, fullScreen: false),
      );
    }

    if (!provider.hasConversation) {
      return ChatbotWelcomePanel(
        selectedCategory: provider.selectedWelcomeCategory,
        suggestions: provider.welcomeSuggestions,
        onCategorySelected: provider.setWelcomeCategory,
        onSuggestionSelected: (text) {
          unawaited(provider.sendQuickReply(text));
        },
      );
    }

    return ChatbotConversationArea(
      controller: provider.scrollController,
      messages: provider.messages,
      showTyping: provider.isAssistantTyping,
      onQuickReplySelected: (text) {
        unawaited(provider.sendQuickReply(text));
      },
      onClearChat: provider.clearChat,
    );
  }
}
