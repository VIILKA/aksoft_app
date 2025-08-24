import 'package:freezed_annotation/freezed_annotation.dart';
part 'appointment.freezed.dart';
part 'appointment.g.dart';

enum AppointmentStatus { pending, confirmed, completed, cancelled }

@freezed
class Appointment with _$Appointment {
  const factory Appointment({
    required String id,
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTime,
    required AppointmentStatus status,
    String? notes,
    required DateTime createdAt,
  }) = _Appointment;

  factory Appointment.fromJson(Map<String, dynamic> json) =>
      _$AppointmentFromJson(json);
}
