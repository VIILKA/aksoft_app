import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'appointment_dto.freezed.dart';
part 'appointment_dto.g.dart';

@freezed
class AppointmentDto with _$AppointmentDto {
  const factory AppointmentDto({
    required String id,
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required String dateTime,
    required String status,
    String? notes,
    required String createdAt,
  }) = _AppointmentDto;

  factory AppointmentDto.fromJson(Map<String, dynamic> json) =>
      _$AppointmentDtoFromJson(json);
}

extension AppointmentDtoMapping on AppointmentDto {
  Appointment toEntity() => Appointment(
    id: id,
    clientName: clientName,
    clientPhone: clientPhone,
    serviceId: serviceId,
    dateTime: DateTime.parse(dateTime).toUtc(),
    status: AppointmentStatus.values.firstWhere((e) => e.name == status),
    notes: notes,
    createdAt: DateTime.parse(createdAt).toUtc(),
  );

  static AppointmentDto fromEntity(Appointment a) => AppointmentDto(
    id: a.id,
    clientName: a.clientName,
    clientPhone: a.clientPhone,
    serviceId: a.serviceId,
    dateTime: a.dateTime.toUtc().toIso8601String(),
    status: a.status.name,
    notes: a.notes,
    createdAt: a.createdAt.toUtc().toIso8601String(),
  );
}
