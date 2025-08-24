import 'package:aksoft_app/core/net/paged.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';

abstract class IAppointmentsApi {
  Future<Paged<Appointment>> getAppointments({
    required int page,
    required int limit,
    String? query,
    AppointmentStatus? status,
  });

  Future<Appointment> getAppointment(String id);

  Future<Appointment> createAppointment({
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTime,
    String? notes,
  });

  Future<Appointment> patchAppointment(
    String id, {
    String? clientName,
    String? clientPhone,
    String? serviceId,
    DateTime? dateTime,
    AppointmentStatus? status,
    String? notes,
  });

  Future<void> deleteAppointment(String id);

  List<Service> listServices();
}
