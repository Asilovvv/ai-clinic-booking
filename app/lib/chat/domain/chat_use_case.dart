import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/booking/domain/booking_repository.dart';
import 'package:ai_clinic/chat/domain/chat_message.dart';
import 'package:ai_clinic/chat/domain/chat_repository.dart';

/// What a client does in the chat: talk to the AI administrator and take the time it offers.
class ChatUseCase {
  ChatUseCase(this._chat, this._bookings);

  final ChatRepository _chat;
  final BookingRepository _bookings;

  /// How many earlier messages go to the assistant with a new one.
  static const historyLimit = 10;

  /// Sends a message to the AI administrator. [businessId] keeps the answer
  /// inside one business, [category] inside one niche. The assistant gets the
  /// last [historyLimit] messages; error notes of the app are not part of the talk.
  Future<ChatReply> chat(
    String message,
    List<ChatMessage> history, {
    String? category,
    int? businessId,
    int? specialistId,
  }) {
    final talk = history.where((m) => !m.isError).toList();
    final recent = talk.length > historyLimit ? talk.sublist(talk.length - historyLimit) : talk;
    return _chat.send(message, recent, category: category, businessId: businessId, specialistId: specialistId);
  }

  /// Takes a time the assistant offered. The booking is marked "chat", so the
  /// owner's statistics show how many bookings the AI administrator took.
  Future<Appointment> book({required int serviceId, required DateTime start, int? specialistId}) =>
      _bookings.book(serviceId: serviceId, start: start, specialistId: specialistId, source: 'chat');

  /// Moves a booking to a time the assistant offered.
  Future<Appointment> reschedule(int appointmentId, DateTime start) => _bookings.reschedule(appointmentId, start);
}
