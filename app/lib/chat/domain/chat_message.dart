import 'package:equatable/equatable.dart';

import 'package:ai_clinic/booking/domain/appointment.dart';
import 'package:ai_clinic/catalog/domain/slot.dart';

enum ChatRole { user, assistant }

class ChatMessage extends Equatable {
  const ChatMessage({
    required this.role,
    required this.text,
    this.slots = const [],
    this.appointment,
    this.rescheduleId,
    this.isError = false,
  });

  const ChatMessage.user(String text) : this(role: ChatRole.user, text: text);

  const ChatMessage.assistant(
    String text, {
    List<Slot> slots = const [],
    Appointment? appointment,
    int? rescheduleId,
  }) : this(
          role: ChatRole.assistant,
          text: text,
          slots: slots,
          appointment: appointment,
          rescheduleId: rescheduleId,
        );

  const ChatMessage.error(String text) : this(role: ChatRole.assistant, text: text, isError: true);

  final ChatRole role;
  final String text;
  final List<Slot> slots;
  final Appointment? appointment;

  /// When set, tapping a slot moves this booking instead of creating a new one.
  final int? rescheduleId;
  final bool isError;

  ChatMessage withoutSlots() => ChatMessage(role: role, text: text, appointment: appointment, isError: isError);

  @override
  List<Object?> get props => [role, text, slots, appointment, rescheduleId, isError];
}

class ChatReply {
  const ChatReply({
    required this.reply,
    required this.slots,
    required this.appointment,
    required this.mode,
    this.rescheduleId,
    this.changed = false,
  });

  final String reply;
  final List<Slot> slots;
  final Appointment? appointment;

  /// "ai" when an LLM answered, "rules" for the offline assistant.
  final String mode;

  /// Booking the offered slots are meant to move, if any.
  final int? rescheduleId;

  /// The assistant booked, moved or cancelled something on the server.
  final bool changed;
}
