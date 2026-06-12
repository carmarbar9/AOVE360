import 'dart:async';

import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/ui/chatbot/chatbot_provider.dart';
import 'package:aove360/ui/chatbot/widgets/chatbot_body.dart';
import 'package:aove360/ui/chatbot/widgets/chatbot_input_bar.dart';
import 'package:aove360/ui/main/widgets/app_bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  bool _isInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_isInitialized) return;

    _isInitialized = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ChatbotProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ChatbotProvider>();
    final isEnglish = context.watch<UserPreferencesProvider>().isEnglish;
    if (provider.isEnglish != isEnglish) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        context.read<ChatbotProvider>().setLanguage(isEnglish: isEnglish);
      });
    }

    if (provider.hasConversation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        context.read<ChatbotProvider>().scrollToBottom();
      });
    }

    return Column(
      children: [
        Expanded(child: ChatbotBody(provider: provider)),
        ChatbotInputBar(
          controller: provider.inputController,
          isSending: provider.isSending,
          onSend: () => unawaited(provider.sendCurrentInput()),
        ),
        SizedBox(height: AppBottomNavBar.contentBottomPadding(context)),
      ],
    );
  }
}
