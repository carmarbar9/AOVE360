import 'dart:async';

import 'package:aove360/data/models/aggregates/chat_message_model.dart';
import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/chatbot_repository.dart';
import 'package:flutter/material.dart';

enum ChatbotWelcomeCategory { varieties, recommendations, visit, app }

class ChatbotProvider extends ChangeNotifier {
  ChatbotProvider({ChatbotRepository? repository}) : _repository = repository;

  ChatbotRepository? _repository;

  ChatbotRepository get _chatbot => _repository ??= ChatbotRepository();

  bool isLoading = false;
  bool isSending = false;
  bool isAssistantTyping = false;
  String? error;
  List<ChatbotResponseModel> responses = const [];
  List<ChatMessageModel> messages = const [];
  ChatbotWelcomeCategory selectedWelcomeCategory =
      ChatbotWelcomeCategory.varieties;
  bool isEnglish = false;

  bool _isInitialized = false;
  bool _isDisposed = false;
  int _chatVersion = 0;

  final inputController = TextEditingController();
  final scrollController = ScrollController();

  bool get hasConversation => messages.isNotEmpty || isAssistantTyping;

  void setLanguage({required bool isEnglish}) {
    if (this.isEnglish == isEnglish) return;

    this.isEnglish = isEnglish;
    _notifyIfAlive();
  }

  List<String> get welcomeSuggestions {
    if (isEnglish) {
      return switch (selectedWelcomeCategory) {
        ChatbotWelcomeCategory.varieties => const [
          'Picual facts',
          'Arbequina facts',
          'Manzanilla facts',
          'Blend facts',
          'Coupage facts',
          'Cobrancosa facts',
        ],
        ChatbotWelcomeCategory.recommendations => const [
          'Which oil do you recommend for a salad?',
          'I am looking for a mild oil',
          'Which one would you use for fish?',
          'Which oil works with meat or stews?',
        ],
        ChatbotWelcomeCategory.visit => const [
          'Where is the olive mill?',
          'Where is the olive grove?',
          'Can I visit the olive mill?',
          'Contact details',
        ],
        ChatbotWelcomeCategory.app => const [
          'How do points work?',
          'How do I use the academy?',
          'How do I download a sheet?',
        ],
      };
    }

    return switch (selectedWelcomeCategory) {
      ChatbotWelcomeCategory.varieties => const [
        'Datos Picual',
        'Datos Arbequina',
        'Datos Manzanilla',
        'Datos Blend',
        'Datos Coupage',
        'Datos Cobrançosa',
      ],
      ChatbotWelcomeCategory.recommendations => const [
        '¿Qué aceite me recomiendas para una ensalada?',
        'Busco un aceite suave',
        '¿Cuál usarías para pescado?',
        '¿Qué aceite encaja con carne o guisos?',
      ],
      ChatbotWelcomeCategory.visit => const [
        '¿Dónde se encuentra la almazara?',
        '¿Dónde se encuentra el olivar?',
        '¿Se puede visitar la almazara?',
        'Datos de contacto',
      ],
      ChatbotWelcomeCategory.app => const [
        '¿Cómo funcionan los puntos?',
        '¿Cómo uso la academia?',
        '¿Cómo descargo una ficha?',
      ],
    };
  }

  void initialize() {
    if (_isInitialized) return;

    _isInitialized = true;
    unawaited(loadResponses());
  }

  void setWelcomeCategory(ChatbotWelcomeCategory category) {
    if (selectedWelcomeCategory == category) return;

    selectedWelcomeCategory = category;
    _notifyIfAlive();
  }

  Future<void> sendCurrentInput() {
    final text = inputController.text.trim();
    if (text.isEmpty) return Future.value();

    inputController.clear();
    return sendMessage(text);
  }

  Future<void> sendQuickReply(String text) {
    return sendMessage(text);
  }

  Future<void> loadResponses({bool forceRefresh = false}) async {
    if (!forceRefresh && responses.isNotEmpty) return;

    isLoading = true;
    error = null;
    _notifyIfAlive();

    final result = await _chatbot.getActiveResponses();

    switch (result) {
      case BaseResultSuccess(data: final data):
        responses = data;
        error = null;
      case BaseResultError(:final message):
        error = message;
    }

    isLoading = false;
    _notifyIfAlive();
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty || isSending) return;

    isSending = true;
    isAssistantTyping = true;
    final requestVersion = _chatVersion;
    messages = [...messages, _userMessage(text)];
    _notifyIfAlive();

    if (responses.isEmpty) {
      await loadResponses();
    }

    await Future<void>.delayed(const Duration(milliseconds: 520));
    if (_isDisposed || requestVersion != _chatVersion) return;

    final response = _matchResponse(text);
    if (response != null) {
      messages = [
        ...messages,
        _assistantMessage(
          text: response.localizedResponseText(isEnglish),
          attachment: response.attachment,
          quickReplies: response.localizedQuickReplies(isEnglish),
        ),
      ];
      isAssistantTyping = false;
      isSending = false;
      _notifyIfAlive();
      return;
    }

    final fallbackResult = await _chatbot.generateAiFallback(
      message: text,
      history: _recentHistoryForAi(),
      isEnglish: isEnglish,
    );
    if (_isDisposed || requestVersion != _chatVersion) return;

    messages = [
      ...messages,
      switch (fallbackResult) {
        BaseResultSuccess(data: final fallback) => _assistantFallbackMessage(
          fallback,
          userText: text,
        ),
        BaseResultError() => _assistantMessage(
          text:
              'No tengo una respuesta exacta todavía. Puedes probar con una variedad de AOVE, una recomendación o una duda sobre la app.',
          quickReplies: _localizedDefaultFallbackQuickReplies,
        ),
      },
    ];
    isAssistantTyping = false;
    isSending = false;
    _notifyIfAlive();
  }

  void clearChat() {
    if (messages.isEmpty && !isAssistantTyping) return;

    messages = const [];
    isSending = false;
    isAssistantTyping = false;
    _chatVersion++;
    _notifyIfAlive();
  }

  void scrollToBottom() {
    if (!scrollController.hasClients) return;

    final position = scrollController.position;
    if (position.maxScrollExtent <= position.minScrollExtent) return;

    unawaited(
      scrollController.animateTo(
        position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  ChatbotResponseModel? _matchResponse(String text) {
    final normalizedText = _normalize(text);
    if (normalizedText.isEmpty) return null;

    ChatbotResponseModel? bestResponse;
    var bestScore = 0;

    for (final response in responses) {
      for (final keyword in response.localizedKeywords(isEnglish)) {
        final normalizedKeyword = _normalize(keyword);
        if (normalizedKeyword.isEmpty) continue;

        final score = _matchScore(
          normalizedText: normalizedText,
          normalizedKeyword: normalizedKeyword,
          response: response,
        );

        if (score > bestScore) {
          bestScore = score;
          bestResponse = response;
        }
      }
    }

    return bestScore > 0 ? bestResponse : null;
  }

  int _matchScore({
    required String normalizedText,
    required String normalizedKeyword,
    required ChatbotResponseModel response,
  }) {
    if (_shouldDeferToAi(
      normalizedText: normalizedText,
      normalizedKeyword: normalizedKeyword,
      response: response,
    )) {
      return 0;
    }

    if (normalizedText == normalizedKeyword) {
      return 10000 + response.priority;
    }

    if (normalizedText.contains(normalizedKeyword)) {
      return 5000 + response.priority + normalizedKeyword.length;
    }

    if (normalizedKeyword.contains(normalizedText) &&
        normalizedText.length >= 4) {
      return 2000 + response.priority + normalizedText.length;
    }

    return 0;
  }

  bool _shouldDeferToAi({
    required String normalizedText,
    required String normalizedKeyword,
    required ChatbotResponseModel response,
  }) {
    if (response.attachment == null) return false;
    if (!_isSingleWordKeyword(normalizedKeyword)) return false;
    if (!_looksLikeRecommendationQuestion(normalizedText)) return false;

    return normalizedText.contains(normalizedKeyword);
  }

  bool _isSingleWordKeyword(String normalizedKeyword) {
    return !normalizedKeyword.trim().contains(' ');
  }

  bool _looksLikeRecommendationQuestion(String normalizedText) {
    const recommendationSignals = [
      'recomienda',
      'recomiendas',
      'recomendar',
      'recomendarias',
      'usarias',
      'usaria',
      'usar',
      'sirve',
      'serviria',
      'va bien',
      'iria bien',
      'combina',
      'combinaria',
      'mejor',
      'para',
      'con',
      'ensalada',
      'pescado',
      'carne',
      'verdura',
      'tomate',
      'cocinar',
      'fritura',
      'postre',
      'maridaje',
      'diferencia',
      'diferencias',
      'suave',
      'intenso',
      'fuerte',
      'frutado',
      'amargo',
      'picante',
      'principiante',
      'empezar',
      'elegir',
    ];

    return recommendationSignals.any(normalizedText.contains);
  }

  String _normalize(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('à', 'a')
        .replaceAll('ä', 'a')
        .replaceAll('â', 'a')
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ì', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('î', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ò', 'o')
        .replaceAll('ö', 'o')
        .replaceAll('ô', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ù', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ñ', 'n')
        .replaceAll('ç', 'c')
        .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  ChatMessageModel _userMessage(String text) {
    return ChatMessageModel(
      id: _messageId(),
      sender: ChatMessageSender.user,
      text: text,
      createdAt: DateTime.now(),
    );
  }

  ChatMessageModel _assistantMessage({
    required String text,
    ChatbotAttachmentModel? attachment,
    List<String> quickReplies = const [],
  }) {
    return ChatMessageModel(
      id: _messageId(),
      sender: ChatMessageSender.assistant,
      text: text,
      attachment: attachment,
      quickReplies: quickReplies,
      createdAt: DateTime.now(),
    );
  }

  ChatMessageModel _assistantFallbackMessage(
    ChatbotAiFallbackModel fallback, {
    required String userText,
  }) {
    final mapUrl = _firstMapUrl(fallback.text);
    final inferredAttachment = _locationAttachmentForFallback(
      userText: userText,
      responseText: fallback.text,
    );

    if (mapUrl == null && inferredAttachment == null) {
      return _assistantMessage(
        text: fallback.text,
        quickReplies: fallback.quickReplies,
      );
    }

    final attachment = mapUrl == null
        ? inferredAttachment
        : ChatbotAttachmentModel(
            bucket: 'external-link',
            path: mapUrl,
            title: _mapAttachmentTitle('$userText ${fallback.text}'),
            type: ChatbotAttachmentType.link,
            url: mapUrl,
          );

    return _assistantMessage(
      text: mapUrl == null
          ? fallback.text
          : _textWithoutUrl(fallback.text, mapUrl),
      attachment: attachment,
      quickReplies: fallback.quickReplies,
    );
  }

  ChatbotAttachmentModel? _locationAttachmentForFallback({
    required String userText,
    required String responseText,
  }) {
    final locationIntent = _locationIntentForFallback(
      '$userText $responseText',
    );
    if (locationIntent == null) return null;

    for (final response in responses) {
      if (response.intent == locationIntent &&
          response.attachment?.type == ChatbotAttachmentType.link) {
        return response.attachment;
      }
    }

    return null;
  }

  String? _locationIntentForFallback(String text) {
    final normalizedText = _normalize(text);
    final isLocationQuestion = _containsAny(normalizedText, const [
      'donde',
      'onde',
      'ubicacion',
      'direccion',
      'llegar',
      'maps',
      'mapa',
      'encuentra',
      'esta',
    ]);
    if (!isLocationQuestion) return null;

    if (_containsAny(normalizedText, const [
      'almazara',
      'almzara',
      'almazra',
    ])) {
      return 'mill_location';
    }

    if (_containsAny(normalizedText, const [
      'olivar',
      'olivares',
      'olivos',
      'finca',
      'moruchas',
    ])) {
      return 'olive_grove_location';
    }

    return null;
  }

  bool _containsAny(String text, List<String> values) {
    return values.any(text.contains);
  }

  String? _firstMapUrl(String text) {
    final urlMatches = RegExp(r'https?:\/\/[^\s)]+').allMatches(text);

    for (final match in urlMatches) {
      final url = match.group(0)?.replaceAll(RegExp(r'[.,;:]+$'), '');
      if (url == null || url.isEmpty) continue;

      final uri = Uri.tryParse(url);
      if (uri == null || !uri.hasScheme || uri.host.isEmpty) continue;

      final host = uri.host.toLowerCase();
      final isMapUrl =
          host == 'maps.app.goo.gl' ||
          host == 'goo.gl' ||
          (host.endsWith('google.com') && uri.path.contains('/maps'));

      if (isMapUrl) return url;
    }

    return null;
  }

  String _textWithoutUrl(String text, String url) {
    final escapedUrl = RegExp.escape(url);
    final cleanedText = text
        .replaceAll(
          RegExp(
            r'\s*(?:con\s+este\s+enlace:|en\s+este\s+enlace:|este\s+enlace:)?\s*' +
                escapedUrl,
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return cleanedText.isEmpty
        ? 'Puedes abrir la ubicación en Maps.'
        : cleanedText;
  }

  String _mapAttachmentTitle(String text) {
    final normalizedText = _normalize(text);
    if (normalizedText.contains('olivar')) return 'Abrir olivar en Maps';
    if (normalizedText.contains('almazara')) return 'Abrir almazara en Maps';

    return 'Abrir ubicación en Maps';
  }

  String _messageId() {
    return DateTime.now().microsecondsSinceEpoch.toString();
  }

  List<ChatMessageModel> _recentHistoryForAi() {
    const maxHistoryMessages = 8;
    if (messages.length <= maxHistoryMessages) return messages;

    return messages.sublist(messages.length - maxHistoryMessages);
  }

  List<String> get _localizedDefaultFallbackQuickReplies {
    if (isEnglish) return _defaultFallbackQuickRepliesEn;

    return _defaultFallbackQuickReplies;
  }

  static const List<String> _defaultFallbackQuickRepliesEn = [
    'Picual facts',
    'Arbequina facts',
    'Manzanilla facts',
    'Blend facts',
    'Coupage facts',
    'Cobrancosa facts',
  ];

  static const List<String> _defaultFallbackQuickReplies = [
    'Datos Picual',
    'Datos Arbequina',
    'Datos Manzanilla',
    'Datos Blend',
    'Datos Coupage',
    'Datos Cobrançosa',
  ];

  @override
  void dispose() {
    _isDisposed = true;
    inputController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
