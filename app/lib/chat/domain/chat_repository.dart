import 'package:ai_clinic/chat/domain/chat_message.dart';

/// The conversation with the AI administrator. The data layer implements it.
abstract class ChatRepository {
  /// Sends [message] with the earlier messages in [history]. [businessId] keeps the
  /// answer inside one business, [category] inside one niche.
  Future<ChatReply> send(
    String message,
    List<ChatMessage> history, {
    String? category,
    int? businessId,
    int? specialistId,
  });
}
