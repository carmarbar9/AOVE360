import 'package:aove360/data/dao/chatbot_dao.dart';
import 'package:aove360/data/models/aggregates/chat_message_model.dart';
import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/data/network/base_result.dart';

class ChatbotRepository {
  ChatbotRepository({ChatbotDao? chatbotDao}) : _chatbotDao = chatbotDao;

  ChatbotDao? _chatbotDao;

  ChatbotDao get _chatbot => _chatbotDao ??= ChatbotDao();

  Future<BaseResult<List<ChatbotResponseModel>>> getActiveResponses() {
    return _chatbot.getActiveResponses();
  }

  Future<BaseResult<ChatbotAiFallbackModel>> generateAiFallback({
    required String message,
    required List<ChatMessageModel> history,
    required bool isEnglish,
  }) {
    return _chatbot.generateAiFallback(
      message: message,
      history: history,
      isEnglish: isEnglish,
    );
  }
}
