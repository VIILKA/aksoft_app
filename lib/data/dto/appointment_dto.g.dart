// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$AppointmentDtoImpl _$$AppointmentDtoImplFromJson(Map<String, dynamic> json) =>
    _$AppointmentDtoImpl(
      id: json['id'] as String,
      clientName: json['clientName'] as String,
      clientPhone: json['clientPhone'] as String,
      serviceId: json['serviceId'] as String,
      dateTime: json['dateTime'] as String,
      status: json['status'] as String,
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] as String,
    );

Map<String, dynamic> _$$AppointmentDtoImplToJson(
  _$AppointmentDtoImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'clientName': instance.clientName,
  'clientPhone': instance.clientPhone,
  'serviceId': instance.serviceId,
  'dateTime': instance.dateTime,
  'status': instance.status,
  'notes': instance.notes,
  'createdAt': instance.createdAt,
};
