// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'appointment_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

AppointmentDto _$AppointmentDtoFromJson(Map<String, dynamic> json) {
  return _AppointmentDto.fromJson(json);
}

/// @nodoc
mixin _$AppointmentDto {
  String get id => throw _privateConstructorUsedError;
  String get clientName => throw _privateConstructorUsedError;
  String get clientPhone => throw _privateConstructorUsedError;
  String get serviceId => throw _privateConstructorUsedError;
  String get dateTime => throw _privateConstructorUsedError; // ISO-8601
  String get status =>
      throw _privateConstructorUsedError; // pending|confirmed|completed|cancelled
  String? get notes => throw _privateConstructorUsedError;
  String get createdAt => throw _privateConstructorUsedError;

  /// Serializes this AppointmentDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of AppointmentDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $AppointmentDtoCopyWith<AppointmentDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AppointmentDtoCopyWith<$Res> {
  factory $AppointmentDtoCopyWith(
    AppointmentDto value,
    $Res Function(AppointmentDto) then,
  ) = _$AppointmentDtoCopyWithImpl<$Res, AppointmentDto>;
  @useResult
  $Res call({
    String id,
    String clientName,
    String clientPhone,
    String serviceId,
    String dateTime,
    String status,
    String? notes,
    String createdAt,
  });
}

/// @nodoc
class _$AppointmentDtoCopyWithImpl<$Res, $Val extends AppointmentDto>
    implements $AppointmentDtoCopyWith<$Res> {
  _$AppointmentDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of AppointmentDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientName = null,
    Object? clientPhone = null,
    Object? serviceId = null,
    Object? dateTime = null,
    Object? status = null,
    Object? notes = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _value.copyWith(
            id: null == id
                ? _value.id
                : id // ignore: cast_nullable_to_non_nullable
                      as String,
            clientName: null == clientName
                ? _value.clientName
                : clientName // ignore: cast_nullable_to_non_nullable
                      as String,
            clientPhone: null == clientPhone
                ? _value.clientPhone
                : clientPhone // ignore: cast_nullable_to_non_nullable
                      as String,
            serviceId: null == serviceId
                ? _value.serviceId
                : serviceId // ignore: cast_nullable_to_non_nullable
                      as String,
            dateTime: null == dateTime
                ? _value.dateTime
                : dateTime // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            notes: freezed == notes
                ? _value.notes
                : notes // ignore: cast_nullable_to_non_nullable
                      as String?,
            createdAt: null == createdAt
                ? _value.createdAt
                : createdAt // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$AppointmentDtoImplCopyWith<$Res>
    implements $AppointmentDtoCopyWith<$Res> {
  factory _$$AppointmentDtoImplCopyWith(
    _$AppointmentDtoImpl value,
    $Res Function(_$AppointmentDtoImpl) then,
  ) = __$$AppointmentDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    String id,
    String clientName,
    String clientPhone,
    String serviceId,
    String dateTime,
    String status,
    String? notes,
    String createdAt,
  });
}

/// @nodoc
class __$$AppointmentDtoImplCopyWithImpl<$Res>
    extends _$AppointmentDtoCopyWithImpl<$Res, _$AppointmentDtoImpl>
    implements _$$AppointmentDtoImplCopyWith<$Res> {
  __$$AppointmentDtoImplCopyWithImpl(
    _$AppointmentDtoImpl _value,
    $Res Function(_$AppointmentDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of AppointmentDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? clientName = null,
    Object? clientPhone = null,
    Object? serviceId = null,
    Object? dateTime = null,
    Object? status = null,
    Object? notes = freezed,
    Object? createdAt = null,
  }) {
    return _then(
      _$AppointmentDtoImpl(
        id: null == id
            ? _value.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        clientName: null == clientName
            ? _value.clientName
            : clientName // ignore: cast_nullable_to_non_nullable
                  as String,
        clientPhone: null == clientPhone
            ? _value.clientPhone
            : clientPhone // ignore: cast_nullable_to_non_nullable
                  as String,
        serviceId: null == serviceId
            ? _value.serviceId
            : serviceId // ignore: cast_nullable_to_non_nullable
                  as String,
        dateTime: null == dateTime
            ? _value.dateTime
            : dateTime // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        notes: freezed == notes
            ? _value.notes
            : notes // ignore: cast_nullable_to_non_nullable
                  as String?,
        createdAt: null == createdAt
            ? _value.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$AppointmentDtoImpl implements _AppointmentDto {
  const _$AppointmentDtoImpl({
    required this.id,
    required this.clientName,
    required this.clientPhone,
    required this.serviceId,
    required this.dateTime,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory _$AppointmentDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$AppointmentDtoImplFromJson(json);

  @override
  final String id;
  @override
  final String clientName;
  @override
  final String clientPhone;
  @override
  final String serviceId;
  @override
  final String dateTime;
  // ISO-8601
  @override
  final String status;
  // pending|confirmed|completed|cancelled
  @override
  final String? notes;
  @override
  final String createdAt;

  @override
  String toString() {
    return 'AppointmentDto(id: $id, clientName: $clientName, clientPhone: $clientPhone, serviceId: $serviceId, dateTime: $dateTime, status: $status, notes: $notes, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AppointmentDtoImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.clientName, clientName) ||
                other.clientName == clientName) &&
            (identical(other.clientPhone, clientPhone) ||
                other.clientPhone == clientPhone) &&
            (identical(other.serviceId, serviceId) ||
                other.serviceId == serviceId) &&
            (identical(other.dateTime, dateTime) ||
                other.dateTime == dateTime) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.notes, notes) || other.notes == notes) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    id,
    clientName,
    clientPhone,
    serviceId,
    dateTime,
    status,
    notes,
    createdAt,
  );

  /// Create a copy of AppointmentDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AppointmentDtoImplCopyWith<_$AppointmentDtoImpl> get copyWith =>
      __$$AppointmentDtoImplCopyWithImpl<_$AppointmentDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$AppointmentDtoImplToJson(this);
  }
}

abstract class _AppointmentDto implements AppointmentDto {
  const factory _AppointmentDto({
    required final String id,
    required final String clientName,
    required final String clientPhone,
    required final String serviceId,
    required final String dateTime,
    required final String status,
    final String? notes,
    required final String createdAt,
  }) = _$AppointmentDtoImpl;

  factory _AppointmentDto.fromJson(Map<String, dynamic> json) =
      _$AppointmentDtoImpl.fromJson;

  @override
  String get id;
  @override
  String get clientName;
  @override
  String get clientPhone;
  @override
  String get serviceId;
  @override
  String get dateTime; // ISO-8601
  @override
  String get status; // pending|confirmed|completed|cancelled
  @override
  String? get notes;
  @override
  String get createdAt;

  /// Create a copy of AppointmentDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AppointmentDtoImplCopyWith<_$AppointmentDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
