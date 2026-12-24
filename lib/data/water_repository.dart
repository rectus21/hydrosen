import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/water_entry.dart';

/// Su kayıtlarının saklandığı yer. Arayüz bu sınıfı bilir, depolama
/// teknolojisini bilmez; ileride sqflite'a geçmek yalnızca yeni bir uygulama yazmayı gerektirir.
abstract class WaterRepository {
  Future<List<WaterEntry>> load();
  Future<void> save(List<WaterEntry> entries);
}

class SharedPrefsWaterRepository implements WaterRepository {
  static const key = 'water_entries_v1';

  /// Çözülemeyen ham veri, üzerine yazılmadan önce burada saklanır.
  static const corruptKey = '${key}_corrupt';

  @override
  Future<List<WaterEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.get(key);
    if (value == null) return [];
    final raw = value is String ? value : jsonEncode(value);
    Object? decoded;
    try {
      decoded = value is String ? jsonDecode(value) : null;
    } on FormatException {
      decoded = null;
    }
    if (decoded is! List) {
      await _preserve(prefs, raw);
      return [];
    }
    final result = <WaterEntry>[];
    var damaged = false;
    for (final item in decoded) {
      try {
        result.add(WaterEntry.fromJson((item as Map).cast<String, Object?>()));
      } on FormatException {
        damaged = true; // Bozuk tek kayıt diğerlerini etkilemesin.
      } on TypeError {
        damaged = true;
      }
    }
    if (damaged) await _preserve(prefs, raw);
    return result;
  }

  /// Önceki yedekleri ezmez, aynı veriyi ikinci kez yazmaz. Yazılamazsa hata
  /// fırlatır: yükleme başarısız sayılır ve ham veri yerinde kalır.
  Future<void> _preserve(SharedPreferences prefs, String raw) async {
    var name = corruptKey;
    for (var i = 2; prefs.containsKey(name); i++) {
      if (prefs.get(name) == raw) return;
      name = '${corruptKey}_$i';
    }
    if (!await prefs.setString(name, raw)) {
      throw StateError('Bozuk veri yedeklenemedi');
    }
  }

  @override
  Future<void> save(List<WaterEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      key,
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
  Future<void> save(List<WaterEntry> entries) async => _entries = [...entries];
}
