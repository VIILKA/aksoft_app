import 'dart:convert';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:aksoft_app/data/dto/appointment_dto.dart';

@lazySingleton
class AppointmentsCache {
  static const _key = 'cache_appointments_v1';

  final SharedPreferences prefs;
  AppointmentsCache(this.prefs);

  Future<void> saveFirstPage(
    List<AppointmentDto> items, {
    String? query,
    String? status,
  }) async {
    final map = {
      'query': query,
      'status': status,
      'items': items.map((e) => e.toJson()).toList(),
      'ts': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_key, json.encode(map));
  }

  List<AppointmentDto>? getFirstPage({String? query, String? status}) {
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final map = json.decode(raw) as Map<String, dynamic>;
      if (map['query'] != query || map['status'] != status) return null;
      final list = (map['items'] as List).cast<Map<String, dynamic>>();
      return list.map(AppointmentDto.fromJson).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() => prefs.remove(_key);
}
