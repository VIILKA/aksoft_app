import 'dart:math';
import 'package:aksoft_app/data/dto/service_dto.dart';
import 'package:aksoft_app/domain/repositories/i_appointment_repository.dart';
import 'package:injectable/injectable.dart';
import 'package:aksoft_app/core/net/api_exception.dart';
import 'package:aksoft_app/core/net/paged.dart';
import 'package:aksoft_app/data/cache/appointments_cache.dart';
import 'package:aksoft_app/data/datasources/appointments_remote_data_source.dart';
import 'package:aksoft_app/data/dto/appointment_dto.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';

@LazySingleton(as: IAppointmentRepository)
class AppointmentRepositoryImpl implements IAppointmentRepository {
  final AppointmentsRemoteDataSource remote;
  final AppointmentsCache cache;
  AppointmentRepositoryImpl(this.remote, this.cache);

  Future<T> _getWithRetry<T>(Future<T> Function() call) async {
    var delay = const Duration(milliseconds: 200);
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        return await call();
      } catch (e) {
        if (e is! ApiException || e.code < 500 || attempt == 2) rethrow;
        final jitter = Random().nextInt(120);
        await Future.delayed(delay + Duration(milliseconds: jitter));
        delay *= 2;
      }
    }
    throw StateError('unreachable');
  }

  @override
  Future<Paged<Appointment>> fetchAppointments({
    required int page,
    required int limit,
    String? query,
    AppointmentStatus? status,
  }) async {
    try {
      final res = await _getWithRetry(
        () => remote.getAppointments(
          page: page,
          limit: limit,
          query: query,
          status: status?.name,
        ),
      );

      if (page == 1) {
        await cache.saveFirstPage(
          res.items,
          query: query,
          status: status?.name,
        );
      }
      final items = res.items.map((d) => d.toEntity()).toList();
      return Paged(
        items: items,
        hasMore: res.hasMore,
        total: res.total,
        page: res.page,
        limit: res.limit,
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      if (page == 1) {
        final cached = cache.getFirstPage(query: query, status: status?.name);
        if (cached != null) {
          final items = cached.map((d) => d.toEntity()).toList();
          return Paged(
            items: items,
            hasMore: false,
            total: items.length,
            page: 1,
            limit: limit,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<Appointment> fetchAppointment(String id) async {
    final dto = await _getWithRetry(() => remote.getAppointment(id));
    return dto.toEntity();
  }

  @override
  Future<Appointment> create({
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTime,
    String? notes,
  }) async {
    final dto = await remote.create(
      clientName: clientName,
      clientPhone: clientPhone,
      serviceId: serviceId,
      dateTime: dateTime,
      notes: notes,
    );

    await cache.clear();
    return dto.toEntity();
  }

  @override
  Future<Appointment> patch(
    String id, {
    String? clientName,
    String? clientPhone,
    String? serviceId,
    DateTime? dateTime,
    AppointmentStatus? status,
    String? notes,
  }) async {
    final dto = await remote.patch(
      id,
      clientName: clientName,
      clientPhone: clientPhone,
      serviceId: serviceId,
      dateTime: dateTime,
      status: status?.name,
      notes: notes,
    );
    await cache.clear();
    return dto.toEntity();
  }

  @override
  Future<void> delete(String id) async {
    await remote.delete(id);
    await cache.clear();
  }

  @override
  List<Service> listServices() =>
      remote.listServices().map((e) => e.toEntity()).toList();
}
