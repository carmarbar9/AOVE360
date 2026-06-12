import 'package:aove360/data/models/entities/chatbot_response_model.dart';

enum ChatMessageSender {
  user,
  assistant,
}

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.attachment,
    this.quickReplies = const [],
  });

  final String id;
  final ChatMessageSender sender;
  final String text;
  final DateTime createdAt;
  final ChatbotAttachmentModel? attachment;
  final List<String> quickReplies;

  bool get isUser => sender == ChatMessageSender.user;
}
