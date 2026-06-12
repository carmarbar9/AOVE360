import 'package:aove360/utils/localized_text.dart';

enum ChatbotAttachmentType { pdf, link, unknown }

class ChatbotAttachmentModel {
  const ChatbotAttachmentModel({
    required this.bucket,
    required this.path,
    required this.title,
    required this.type,
    required this.url,
    this.titleEn,
  });

  final String bucket;
  final String path;
  final String title;
  final String? titleEn;
  final ChatbotAttachmentType type;
  final String url;

  ChatbotAttachmentModel copyWith({
    String? bucket,
    String? path,
    String? title,
    String? titleEn,
    ChatbotAttachmentType? type,
    String? url,
  }) {
    return ChatbotAttachmentModel(
      bucket: bucket ?? this.bucket,
      path: path ?? this.path,
      title: title ?? this.title,
      titleEn: titleEn ?? this.titleEn,
      type: type ?? this.type,
      url: url ?? this.url,
    );
  }

  static ChatbotAttachmentType typeFromJson(String? value) {
    return switch (value) {
      'pdf' => ChatbotAttachmentType.pdf,
      'link' => ChatbotAttachmentType.link,
      _ => ChatbotAttachmentType.unknown,
    };
  }

  String localizedTitle(bool isEnglish) {
    return LocalizedText.choose(
      spanish: title,
      english: titleEn,
      isEnglish: isEnglish,
    );
  }
}

class ChatbotResponseModel {
  const ChatbotResponseModel({
    required this.id,
    required this.intent,
    required this.keywords,
    required this.responseText,
    required this.quickReplies,
    required this.priority,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.attachment,
    this.keywordsEn = const [],
    this.responseTextEn,
    this.quickRepliesEn = const [],
  });

  final String id;
  final String intent;
  final List<String> keywords;
  final List<String> keywordsEn;
  final String responseText;
  final String? responseTextEn;
  final ChatbotAttachmentModel? attachment;
  final List<String> quickReplies;
  final List<String> quickRepliesEn;
  final int priority;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatbotResponseModel copyWith({
    String? id,
    String? intent,
    List<String>? keywords,
    List<String>? keywordsEn,
    String? responseText,
    String? responseTextEn,
    ChatbotAttachmentModel? attachment,
    List<String>? quickReplies,
    List<String>? quickRepliesEn,
    int? priority,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ChatbotResponseModel(
      id: id ?? this.id,
      intent: intent ?? this.intent,
      keywords: keywords ?? this.keywords,
      keywordsEn: keywordsEn ?? this.keywordsEn,
      responseText: responseText ?? this.responseText,
      responseTextEn: responseTextEn ?? this.responseTextEn,
      attachment: attachment ?? this.attachment,
      quickReplies: quickReplies ?? this.quickReplies,
      quickRepliesEn: quickRepliesEn ?? this.quickRepliesEn,
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  List<String> localizedKeywords(bool isEnglish) {
    return LocalizedText.chooseList(
      spanish: keywords,
      english: keywordsEn,
      isEnglish: isEnglish,
    );
  }

  String localizedResponseText(bool isEnglish) {
    return LocalizedText.choose(
      spanish: responseText,
      english: responseTextEn,
      isEnglish: isEnglish,
    );
  }

  List<String> localizedQuickReplies(bool isEnglish) {
    return LocalizedText.chooseList(
      spanish: quickReplies,
      english: quickRepliesEn,
      isEnglish: isEnglish,
    );
  }

  factory ChatbotResponseModel.fromJson(Map<String, dynamic> json) {
    final bucket = json['attachment_bucket'] as String?;
    final path = json['attachment_path'] as String?;
    final title = json['attachment_title'] as String?;
    final type = json['attachment_type'] as String?;

    return ChatbotResponseModel(
      id: json['id'] as String,
      intent: json['intent'] as String,
      keywords: _stringList(json['keywords']),
      keywordsEn: _stringList(json['keywords_en']),
      responseText: json['response_text'] as String,
      responseTextEn: json['response_text_en'] as String?,
      attachment: bucket == null || path == null || title == null
          ? null
          : ChatbotAttachmentModel(
              bucket: bucket,
              path: path,
              title: title,
              titleEn: json['attachment_title_en'] as String?,
              type: ChatbotAttachmentModel.typeFromJson(type),
              url: '',
            ),
      quickReplies: _stringList(json['quick_replies']),
      quickRepliesEn: _stringList(json['quick_replies_en']),
      priority: json['priority'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  static List<String> _stringList(dynamic value) {
    if (value is! List) return const [];

    return value.whereType<String>().toList(growable: false);
  }
}

class ChatbotAiFallbackModel {
  const ChatbotAiFallbackModel({
    required this.text,
    this.quickReplies = const [],
  });

  final String text;
  final List<String> quickReplies;

  factory ChatbotAiFallbackModel.fromJson(Map<String, dynamic> json) {
    return ChatbotAiFallbackModel(
      text: json['text'] as String? ?? '',
      quickReplies: ChatbotResponseModel._stringList(json['quickReplies']),
    );
  }
}
