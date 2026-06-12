import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/ui/chatbot/chatbot_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';

void main() {
  group('ChatbotProvider', () {
    test(
      'loads active responses and exposes welcome suggestions by category',
      () async {
        final provider = ChatbotProvider(
          repository: FakeChatbotRepository(responses: [chatbotResponse()]),
        );

        await provider.loadResponses();
        provider.setWelcomeCategory(ChatbotWelcomeCategory.visit);

        expect(provider.responses, hasLength(1));
        expect(provider.welcomeSuggestions, contains('Datos de contacto'));
        expect(provider.error, isNull);

        provider.dispose();
      },
    );

    test('localizes welcome suggestions when language changes', () {
      final provider = ChatbotProvider(repository: FakeChatbotRepository());

      provider.setWelcomeCategory(ChatbotWelcomeCategory.visit);
      expect(provider.welcomeSuggestions, contains('Datos de contacto'));

      provider.setLanguage(isEnglish: true);
      expect(provider.welcomeSuggestions, contains('Contact details'));
      expect(provider.welcomeSuggestions, isNot(contains('Datos de contacto')));

      provider.dispose();
    });

    test('keeps direct variety sheet requests local', () async {
      final repo = FakeChatbotRepository(responses: [chatbotResponse()]);
      final provider = ChatbotProvider(repository: repo);

      await provider.loadResponses();
      await provider.sendMessage('Datos Picual');

      expect(repo.fallbackCalls, 0);
      expect(provider.messages.last.text, 'Te dejo la ficha de Picual');
      expect(
        provider.messages.last.attachment?.type,
        ChatbotAttachmentType.pdf,
      );

      provider.dispose();
    });

    test(
      'defers recommendation questions with single-word attachments to AI',
      () async {
        final repo = FakeChatbotRepository(
          responses: [chatbotResponse()],
          fallback: const ChatbotAiFallbackModel(
            text: 'Picual va bien con tomate y ensalada.',
          ),
        );
        final provider = ChatbotProvider(repository: repo);

        await provider.loadResponses();
        await provider.sendMessage('Usarias el picual en una ensalada?');

        expect(repo.fallbackCalls, 1);
        expect(repo.lastFallbackIsEnglish, isFalse);
        expect(provider.messages.last.text, contains('Picual va bien'));
        expect(provider.messages.last.attachment, isNull);

        provider.dispose();
      },
    );

    test('passes English language to AI fallback', () async {
      final repo = FakeChatbotRepository(
        fallback: const ChatbotAiFallbackModel(
          text: 'Picual works well with salads.',
        ),
      );
      final provider = ChatbotProvider(repository: repo);

      provider.setLanguage(isEnglish: true);
      await provider.sendMessage('Which oil do you recommend for a salad?');

      expect(repo.fallbackCalls, 1);
      expect(repo.lastFallbackIsEnglish, isTrue);
      expect(provider.messages.last.text, contains('Picual works'));

      provider.dispose();
    });

    test('turns map URLs from AI fallback into link attachments', () async {
      const mapsUrl = 'https://maps.app.goo.gl/wo4zQ3amuwXQAemV8?g_st=iw';
      final provider = ChatbotProvider(
        repository: FakeChatbotRepository(
          fallback: const ChatbotAiFallbackModel(
            text: 'Puedes abrir la ubicacion en este enlace: $mapsUrl',
          ),
        ),
      );

      await provider.sendMessage('Donde esta la almazara?');

      final message = provider.messages.last;
      expect(message.text, isNot(contains('https://')));
      expect(message.attachment?.type, ChatbotAttachmentType.link);
      expect(message.attachment?.title, 'Abrir almazara en Maps');
      expect(message.attachment?.url, mapsUrl);

      provider.dispose();
    });

    test(
      'reuses curated location attachments when fallback mentions known places',
      () async {
        const millUrl = 'https://maps.app.goo.gl/wo4zQ3amuwXQAemV8?g_st=iw';
        final provider = ChatbotProvider(
          repository: FakeChatbotRepository(
            responses: [
              chatbotResponse(),
              chatbotResponse(
                id: 'mill-location',
                intent: 'mill_location',
                keywords: const ['donde esta la almazara'],
                text: 'La almazara esta en Caceres.',
                attachment: const ChatbotAttachmentModel(
                  bucket: 'external-link',
                  path: millUrl,
                  title: 'Abrir almazara en Maps',
                  type: ChatbotAttachmentType.link,
                  url: millUrl,
                ),
              ),
            ],
            fallback: const ChatbotAiFallbackModel(
              text: 'La almazara esta en Caceres.',
            ),
          ),
        );

        await provider.loadResponses();
        await provider.sendMessage('onde se encuentra la almzara');

        expect(provider.messages.last.attachment?.url, millUrl);
        expect(
          provider.messages.last.attachment?.title,
          'Abrir almazara en Maps',
        );

        provider.dispose();
      },
    );

    test('clearChat cancels stale assistant response state', () async {
      final provider = ChatbotProvider(repository: FakeChatbotRepository());
      final pending = provider.sendMessage('Pregunta larga');

      provider.clearChat();
      await pending;

      expect(provider.messages, isEmpty);
      expect(provider.isSending, isFalse);
      expect(provider.isAssistantTyping, isFalse);

      provider.dispose();
    });
  });
}
