import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:aksoft_app/data/mock/%20i_appointments_api.dart';
import 'package:collection/collection.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aksoft_app/core/net/api_exception.dart';
import 'package:aksoft_app/core/net/paged.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';

class MockApi implements IAppointmentsApi {
  static const _storeKey = 'mock_api_state_v1';

  final SharedPreferences _prefs;
  final Random _rng;
  final List<Service> _services;
  final List<Appointment> _items;

  MockApi._(this._prefs, this._rng, this._services, this._items);

  static Future<void> resetStorage(SharedPreferences prefs) async {
    await prefs.remove(_storeKey);
  }

  static Future<MockApi> init(SharedPreferences prefs, {int seed = 42}) async {
    final rng = Random(seed);
    final services = <Service>[
      const Service(
        id: 's1',
        name: 'Стрижка женская',
        durationMinutes: 60,
        price: 1500,
      ),
      const Service(id: 's2', name: 'Маникюр', durationMinutes: 90, price: 800),
      const Service(
        id: 's3',
        name: 'Педикюр',
        durationMinutes: 90,
        price: 1000,
      ),
    ];

    final stored = prefs.getString(_storeKey);
    if (stored != null) {
      final list = (json.decode(stored) as List).cast<Map<String, dynamic>>();
      final items = list
          .map(
            (m) => Appointment(
              id: m['id'] as String,
              clientName: m['clientName'] as String,
              clientPhone: m['clientPhone'] as String,
              serviceId: m['serviceId'] as String,
              dateTime: DateTime.parse(m['dateTime'] as String).toUtc(),
              status: AppointmentStatus.values.firstWhere(
                (e) => e.name == m['status'],
              ),
              notes: m['notes'] as String?,
              createdAt: DateTime.parse(m['createdAt'] as String).toUtc(),
            ),
          )
          .toList();
      return MockApi._(prefs, rng, services, items);
    }

    final items = _generateSeedAppointments(
      rng: rng,
      services: services,
      count: 35,
    );

    final api = MockApi._(prefs, rng, services, items);
    await api._persist();
    return api;
  }

  static List<Appointment> _generateSeedAppointments({
    required Random rng,
    required List<Service> services,
    required int count,
  }) {
    final now = DateTime.now();
    final firstNames = [
      'Айжан',
      'Бекзат',
      'Нурбек',
      'Алина',
      'Эльдар',
      'Азамат',
      'Жанара',
      'Айсулуу',
      'Каныш',
      'Мирбек',
      'Нурсултан',
      'Эльмира',
      'Елена',
      'Бакыт',
      'Гульмира',
      'Улукбек',
      'Адилет',
      'Айдана',
      'Чыңгыз',
      'Назгуль',
      'Камилла',
      'Айбек',
      'Кубат',
      'Бектур',
      'Асель',
      'Санжар',
      'Айзада',
      'Алия',
      'Данияр',
      'Медер',
      'Максат',
      'Салтанат',
      'Бегимай',
      'Азиза',
      'Тимур',
      'Арсен',
      'Айгуль',
      'Ермек',
      'Бурул',
      'Керим',
    ];
    final lastNames = [
      'Токтосунова',
      'Алымкулов',
      'Исаева',
      'Осмонова',
      'Сатыбалдиева',
      'Кулубаев',
      'Токтогулов',
      'Касымова',
      'Шамшиев',
      'Абдраимов',
      'Саякова',
      'Дуйшеналиев',
      'Кочкорбаев',
      'Маматова',
      'Жолдошев',
      'Калыков',
      'Рыскулова',
      'Мусабеков',
      'Ниязбеков',
      'Тологонов',
    ];
    final ops = [555, 777, 700, 707, 770, 556];
    final statuses = [
      AppointmentStatus.pending,
      AppointmentStatus.confirmed,
      AppointmentStatus.completed,
      AppointmentStatus.cancelled,
    ];

    String _phone(int i) {
      final op = ops[i % ops.length];
      final six = 100000 + (i * 137) % 900000;
      final mid = (six ~/ 1000).toString().padLeft(3, '0');
      final last = (six % 1000).toString().padLeft(3, '0');
      return '+996 $op $mid $last';
    }

    DateTime _slot(int i, int minutes) {
      final base = now.add(Duration(hours: 2 + i * 3));
      return base.toUtc();
    }

    final list = <Appointment>[];
    for (var i = 1; i <= count; i++) {
      final name =
          '${firstNames[i % firstNames.length]} ${lastNames[i % lastNames.length]}';
      final service = services[i % services.length];
      final status = statuses[i % statuses.length];
      final when = _slot(i, service.durationMinutes);
      final id = 'a${i.toString().padLeft(3, '0')}';

      list.add(
        Appointment(
          id: id,
          clientName: name,
          clientPhone: _phone(i),
          serviceId: service.id,
          dateTime: when,
          status: status,
          notes: (i % 5 == 0) ? 'Примечание #$i' : null,
          createdAt: now.subtract(Duration(days: i % 4)).toUtc(),
        ),
      );
    }
    return list;
  }

  Future<void> _persist() async {
    final jsonList = _items
        .map(
          (a) => {
            'id': a.id,
            'clientName': a.clientName,
            'clientPhone': a.clientPhone,
            'serviceId': a.serviceId,
            'dateTime': a.dateTime.toUtc().toIso8601String(),
            'status': a.status.name,
            'notes': a.notes,
            'createdAt': a.createdAt.toUtc().toIso8601String(),
          },
        )
        .toList();
    await _prefs.setString(_storeKey, json.encode(jsonList));
  }

  Future<void> _delay({bool isGet = false}) async {
    final ms = 500 + _rng.nextInt(1001);
    await Future.delayed(Duration(milliseconds: ms));
    if (isGet && _rng.nextInt(100) < 5) {
      throw ApiException(500, 'Intermittent network error');
    }
  }

  @override
  List<Service> listServices() => List.unmodifiable(_services);

  @override
  Future<Paged<Appointment>> getAppointments({
    required int page,
    required int limit,
    String? query,
    AppointmentStatus? status,
  }) async {
    await _delay(isGet: true);

    Iterable<Appointment> data = _items;

    if (query != null && query.trim().isNotEmpty) {
      final q = query.trim().toLowerCase();
      data = data.where((a) => a.clientName.toLowerCase().contains(q));
    }
    if (status != null) {
      data = data.where((a) => a.status == status);
    }

    final sorted = data.toList()
      ..sort((a, b) {
        final byTime = a.dateTime.compareTo(b.dateTime);
        return byTime != 0 ? byTime : b.createdAt.compareTo(a.createdAt);
      });

    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? 10 : limit;
    final total = sorted.length;

    final start = (safePage - 1) * safeLimit;
    final end = start + safeLimit;

    final pageItems = (start >= total)
        ? const <Appointment>[]
        : sorted.sublist(start, end > total ? total : end);

    final hasMore = end < total;

    return Paged(
      items: pageItems,
      hasMore: hasMore,
      total: total,
      page: safePage,
      limit: safeLimit,
    );
  }

  @override
  Future<Appointment> getAppointment(String id) async {
    await _delay(isGet: true);
    final item = _items.firstWhereOrNull((a) => a.id == id);
    if (item == null) throw ApiException(404, 'Not found');
    return item;
  }

  void _validateInput({
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTimeUtc,
  }) {
    if (clientName.trim().isEmpty) {
      throw ApiException(400, 'clientName is required');
    }
    final reg = RegExp(r'^\+996 \d{3} \d{3} \d{3}$');
    if (!reg.hasMatch(clientPhone)) {
      throw ApiException(400, 'clientPhone must be +996 XXX XXX XXX');
    }
    if (_services.firstWhereOrNull((s) => s.id == serviceId) == null) {
      throw ApiException(400, 'serviceId not found');
    }
    if (!dateTimeUtc.isAfter(DateTime.now().toUtc())) {
      throw ApiException(400, 'dateTime must be in the future');
    }
  }

  bool _hasTimeConflict({
    required String serviceId,
    required DateTime dateTimeUtc,
    String? excludeId,
  }) {
    final service = _services.firstWhereOrNull((s) => s.id == serviceId);
    if (service == null) return false;

    final start = dateTimeUtc;
    final end = dateTimeUtc.add(Duration(minutes: service.durationMinutes));

    bool overlap(Appointment a) {
      if (excludeId != null && a.id == excludeId) return false;
      if (a.status == AppointmentStatus.cancelled) return false;
      final s2 = _services.firstWhereOrNull((s) => s.id == a.serviceId);
      final otherStart = a.dateTime;
      final otherEnd = a.dateTime.add(
        Duration(minutes: s2?.durationMinutes ?? 0),
      );
      return start.isBefore(otherEnd) && otherStart.isBefore(end);
    }

    return _items.any(overlap);
  }

  @override
  Future<Appointment> createAppointment({
    required String clientName,
    required String clientPhone,
    required String serviceId,
    required DateTime dateTime,
    String? notes,
  }) async {
    await _delay();
    final dtUtc = dateTime.toUtc();

    _validateInput(
      clientName: clientName,
      clientPhone: clientPhone,
      serviceId: serviceId,
      dateTimeUtc: dtUtc,
    );
    if (_hasTimeConflict(serviceId: serviceId, dateTimeUtc: dtUtc)) {
      throw ApiException(409, 'Time conflict');
    }

    final id = 'a${DateTime.now().microsecondsSinceEpoch}';
    final item = Appointment(
      id: id,
      clientName: clientName.trim(),
      clientPhone: clientPhone.trim(),
      serviceId: serviceId,
      dateTime: dtUtc,
      status: AppointmentStatus.pending,
      notes: (notes?.trim().isEmpty ?? true) ? null : notes!.trim(),
      createdAt: DateTime.now().toUtc(),
    );

    _items.insert(0, item);
    await _persist();
    return item;
  }

  @override
  Future<Appointment> patchAppointment(
    String id, {
    String? clientName,
    String? clientPhone,
    String? serviceId,
    DateTime? dateTime,
    AppointmentStatus? status,
    String? notes,
  }) async {
    await _delay();

    final idx = _items.indexWhere((a) => a.id == id);
    if (idx == -1) throw ApiException(404, 'Not found');

    final cur = _items[idx];

    final next = Appointment(
      id: cur.id,
      clientName: (clientName ?? cur.clientName).trim(),
      clientPhone: (clientPhone ?? cur.clientPhone).trim(),
      serviceId: serviceId ?? cur.serviceId,
      dateTime: (dateTime ?? cur.dateTime).toUtc(),
      status: status ?? cur.status,
      notes: (notes ?? cur.notes)?.trim().isEmpty == true
          ? null
          : (notes ?? cur.notes),
      createdAt: cur.createdAt,
    );

    _validateInput(
      clientName: next.clientName,
      clientPhone: next.clientPhone,
      serviceId: next.serviceId,
      dateTimeUtc: next.dateTime,
    );
    if (_hasTimeConflict(
      serviceId: next.serviceId,
      dateTimeUtc: next.dateTime,
      excludeId: id,
    )) {
      throw ApiException(409, 'Time conflict');
    }

    _items[idx] = next;
    await _persist();
    return next;
  }

  @override
  Future<void> deleteAppointment(String id) async {
    await _delay();
    final initialLength = _items.length;
    _items.removeWhere((a) => a.id == id);
    if (_items.length == initialLength) throw ApiException(404, 'Not found');
    await _persist();
  }
}
