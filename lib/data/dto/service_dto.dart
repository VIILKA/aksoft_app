import 'package:aksoft_app/domain/entities/service.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'service_dto.freezed.dart';
part 'service_dto.g.dart';

@freezed
class ServiceDto with _$ServiceDto {
  const factory ServiceDto({
    required String id,
    required String name,
    required int durationMinutes,
    required double price,
  }) = _ServiceDto;

  factory ServiceDto.fromJson(Map<String, dynamic> json) =>
      _$ServiceDtoFromJson(json);
}

extension ServiceDtoMapping on ServiceDto {
  Service toEntity() => Service(
    id: id,
    name: name,
    durationMinutes: durationMinutes,
    price: price,
  );
  static ServiceDto fromEntity(Service s) => ServiceDto(
    id: s.id,
    name: s.name,
    durationMinutes: s.durationMinutes,
    price: s.price,
  );
}
