import 'package:aove360/data/models/aggregates/chat_message_model.dart';
import 'package:aove360/data/models/entities/chatbot_response_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatbotDao {
  ChatbotDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<BaseResult<List<ChatbotResponseModel>>> getActiveResponses() async {
    try {
      final data = await _client
          .from('chatbot_responses')
          .select()
          .eq('is_active', true)
          .order('priority', ascending: false)
          .order('created_at', ascending: true);

      final responses = data
          .whereType<Map<String, dynamic>>()
          .map(_responseFromJson)
          .toList(growable: false);

      return BaseResultSuccess(responses);
    } catch (_) {
      return const BaseResultError(
        'No se pudieron cargar las respuestas del asistente',
      );
    }
  }

  Future<BaseResult<ChatbotAiFallbackModel>> generateAiFallback({
    required String message,
    required List<ChatMessageModel> history,
    required bool isEnglish,
  }) async {
    try {
      final response = await _client.functions.invoke(
        'chatbot-ai-fallback',
        body: {
          'message': message,
          'history': _historyToJson(history),
          'language': isEnglish ? 'en' : 'es',
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        return const BaseResultError(
          'No se pudo obtener una respuesta del asistente',
        );
      }

      final fallback = ChatbotAiFallbackModel.fromJson(data);
      if (fallback.text.trim().isEmpty) {
        return const BaseResultError(
          'No se pudo obtener una respuesta del asistente',
        );
      }

      return BaseResultSuccess(fallback);
    } catch (_) {
      return const BaseResultError(
        'No se pudo obtener una respuesta del asistente',
      );
    }
  }

  ChatbotResponseModel _responseFromJson(Map<String, dynamic> json) {
    final response = ChatbotResponseModel.fromJson(json);
    final attachment = response.attachment;
    if (attachment == null || attachment.url.isNotEmpty) return response;

    if (attachment.type == ChatbotAttachmentType.link) {
      return response.copyWith(
        attachment: attachment.copyWith(url: attachment.path),
      );
    }

    final url = _client.storage
        .from(attachment.bucket)
        .getPublicUrl(attachment.path);

    return response.copyWith(attachment: attachment.copyWith(url: url));
  }

  List<Map<String, String>> _historyToJson(List<ChatMessageModel> history) {
    return history
        .where((message) => message.text.trim().isNotEmpty)
        .map(
          (message) => {
            'role': message.isUser ? 'user' : 'assistant',
            'content': message.text.trim(),
          },
        )
        .toList(growable: false);
  }
}
