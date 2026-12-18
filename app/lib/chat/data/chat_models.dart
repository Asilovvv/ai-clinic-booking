// The server's JSON of the assistant's reply, read into the domain entity.
import 'package:ai_clinic/booking/data/booking_models.dart';
import 'package:ai_clinic/catalog/data/catalog_models.dart';
import 'package:ai_clinic/chat/domain/chat_message.dart';

abstract final class ChatReplyModel {
  static ChatReply fromJson(Map<String, dynamic> json) => ChatReply(
        reply: json['reply'] as String,
        slots: (json['slots'] as List? ?? const []).map((e) => SlotModel.fromJson(e as Map<String, dynamic>)).toList(),
        appointment:
            json['appointment'] == null ? null : AppointmentModel.fromJson(json['appointment'] as Map<String, dynamic>),
        mode: json['mode'] as String? ?? 'rules',
        rescheduleId: json['reschedule_id'] as int?,
        changed: json['changed'] as bool? ?? false,
      );
}
