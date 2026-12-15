import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/water_entry.dart';

DateTime waterDay(DateTime time) => DateTime(time.year, time.month, time.day);

abstract class WaterRepository {
  Future<List<WaterEntry>> load();
  Future<void> saveDay(DateTime day, List<WaterEntry> entries);
}

class SharedPrefsWaterRepository implements WaterRepository {
  static const key = 'water_entries_v1';

  static const _prefix = 'water_entries_v2_';
  static String _keyFor(DateTime day) =>
      '$_prefix${waterDay(day).toIso8601String()}';

  @override
  Future<List<WaterEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    // A saved day replaces that slice of v1, even if the last glass was deleted.
    final days = prefs.getKeys().where((k) => k.startsWith(_prefix)).toSet();
    return [
      for (final entry in _decode(prefs.getString(key)))
        if (!days.contains(_keyFor(entry.time))) entry,
      for (final day in days) ..._decode(prefs.getString(day)),
    ];
  }

  List<WaterEntry> _decode(String? raw) {
    if (raw == null) return [];
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return [];
    }
    if (decoded is! List) return [];
    final result = <WaterEntry>[];
    for (final item in decoded) {
      try {
        result.add(WaterEntry.fromJson((item as Map).cast<String, Object?>()));
      } on FormatException {
        continue; // Bozuk tek kayıt diğerlerini etkilemesin.
      } on TypeError {
        continue;
      }
    }
    return result;
  }

  @override
  Future<void> saveDay(DateTime day, List<WaterEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      _keyFor(day),
      jsonEncode([for (final e in entries) e.toJson()]),
    );
    if (!ok) throw StateError('Kayıtlar saklanamadı');
  }
}

/// Testler için.
class InMemoryWaterRepository implements WaterRepository {
  InMemoryWaterRepository([List<WaterEntry> initial = const []])
    : _entries = [...initial];

  List<WaterEntry> _entries;

  @override
  Future<List<WaterEntry>> load() async => [..._entries];

  @override
  Future<void> saveDay(DateTime day, List<WaterEntry> entries) async {
    _entries = [
      for (final entry in _entries)
        if (waterDay(entry.time) != waterDay(day)) entry,
      ...entries,
    ];
  }
}
