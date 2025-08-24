import 'package:aksoft_app/data/mock/%20i_appointments_api.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:injectable/injectable.dart';
import 'package:aksoft_app/core/net/paged.dart';
import 'package:aksoft_app/data/dto/appointment_dto.dart';
import 'package:aksoft_app/data/dto/service_dto.dart';

@lazySingleton
class AppointmentsRemoteDataSource {
  final IAppointmentsApi _api;
  AppointmentsRemoteDataSource(this._api);

  Future<Paged<AppointmentDto>> getAppointments({
    required int page,
    required int limit,
    String? query,
    String? status,
  }) async {
    final res = await _api.getAppointments(
      page: page,
      limit: limit,
      query: query,
      status: status == null ? null : _statusFromName(status),
    );
    final dtos = res.items.map(AppointmentDtoMapping.fromEntity).toList();
    return Paged(
      items: dtos,
      hasMore: res.hasMore,
      total: res.total,
      page: res.page,
      limit: res.limit,
    );
  }

  Future<AppointmentDto> getAppointment(String id) async {
    final e = await _api.getAppointment(id);
    return AppointmentDtoMapping.fromEntity(e);
  }

  Future<AppointmentDto> create({
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTime,
    String? notes,
  }) async {
    final e = await _api.createAppointment(
      clientName: clientName,
      clientPhone: clientPhone,
      serviceId: serviceId,
      dateTime: dateTime,
      notes: notes,
    );
    return AppointmentDtoMapping.fromEntity(e);
  }

  Future<AppointmentDto> patch(
    String id, {
    String? clientName,
    String? clientPhone,
    String? serviceId,
    DateTime? dateTime,
    String? status,
    String? notes,
  }) async {
    final e = await _api.patchAppointment(
      id,
      clientName: clientName,
      clientPhone: clientPhone,
      serviceId: serviceId,
      dateTime: dateTime,
      status: status == null ? null : _statusFromName(status),
      notes: notes,
    );
    return AppointmentDtoMapping.fromEntity(e);
  }

  Future<void> delete(String id) => _api.deleteAppointment(id);

  List<ServiceDto> listServices() =>
      _api.listServices().map(ServiceDtoMapping.fromEntity).toList();


  AppointmentStatus _statusFromName(String name) =>
      AppointmentStatus.values.firstWhere((e) => e.name == name);
}
