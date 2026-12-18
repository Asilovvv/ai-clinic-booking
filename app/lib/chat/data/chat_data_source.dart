import 'package:ai_clinic/chat/data/chat_models.dart';
import 'package:ai_clinic/chat/domain/chat_message.dart';
import 'package:ai_clinic/core/api_client.dart';

/// The AI administrator on the server.
class ChatDataSourceRemote {
  ChatDataSourceRemote(this._api);

  final ApiClient _api;

  Future<ChatReply> send(
    String message,
    List<ChatMessage> history, {
    String? category,
    int? businessId,
    int? specialistId,
  }) async {
    final data = await _api.post('/chat', {
      'message': message,
      'history': [
        for (final m in history) {'role': m.role == ChatRole.user ? 'user' : 'assistant', 'text': m.text},
      ],
      'category': category,
      'business_id': businessId,
      'specialist_id': specialistId,
    });
    return ChatReplyModel.fromJson(data as Map<String, dynamic>);
  }
}
