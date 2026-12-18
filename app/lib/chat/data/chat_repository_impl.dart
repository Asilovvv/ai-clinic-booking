import 'package:ai_clinic/chat/data/chat_data_source.dart';
import 'package:ai_clinic/chat/domain/chat_message.dart';
import 'package:ai_clinic/chat/domain/chat_repository.dart';

/// The assistant answers on the server: every call goes to the remote data source.
class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl({required this.remote});

  final ChatDataSourceRemote remote;

  @override
  Future<ChatReply> send(
    String message,
    List<ChatMessage> history, {
    String? category,
    int? businessId,
    int? specialistId,
  }) =>
      remote.send(message, history, category: category, businessId: businessId, specialistId: specialistId);
}
