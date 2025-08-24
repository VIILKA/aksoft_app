import 'package:aksoft_app/core/net/paged.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';

abstract class IAppointmentRepository {
  Future<Paged<Appointment>> fetchAppointments({
    required int page,
    required int limit,
    String? query,
    AppointmentStatus? status,
  });

  Future<Appointment> fetchAppointment(String id);

  Future<Appointment> create({
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTime,
    String? notes,
  });

  Future<Appointment> patch(
    String id, {
    String? clientName,
    String? clientPhone,
    String? serviceId,
    DateTime? dateTime,
    AppointmentStatus? status,
    String? notes,
  });

  Future<void> delete(String id);

  List<Service> listServices();
}
