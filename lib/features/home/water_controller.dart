import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/water_repository.dart';
import '../../domain/water_entry.dart';
import 'goal_celebration.dart';

/// Günlük su takibinin durumu. Kayıtlar [WaterRepository] ile kalıcıdır.
/// "Bugün", yerel saate göre takvim günüdür (gece 00:00'da yeni gün başlar).
class WaterController extends ChangeNotifier {
  WaterController({
    required this._repository,
    this._goalMl = 2000,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final WaterRepository _repository;
  final DateTime Function() _now;
  int _goalMl;

  int get goalMl => _goalMl;

  /// Ayarlardan gelen yeni günlük hedef; kayıtlar etkilenmez.
  set goalMl(int value) {
    if (value == _goalMl) return;
    _goalMl = value;
    _observeGoal();
    notifyListeners();
  }

  final _goalTracker = GoalCelebrationTracker();
  int _celebrations = 0;

  /// Bugün hedefin kaç kez aşağıdan yukarı geçildiği (bu oturumda). Değeri
  /// her arttığında ana ekran bir kez kutlama oynatır.
  int get celebrations => _celebrations;

  void _observeGoal() {
    if (!_loaded) return;
    final crossed = _goalTracker.observe(
      now: _now(),
      totalMl: totalMl,
      goalMl: _goalMl,
    );
    if (crossed) _celebrations++;
  }

  final _days = <DateTime, List<WaterEntry>>{};
  late DateTime _day = waterDay(_now());
  int _lastId = 0;
  List<WaterEntry> get _entries => _days[_day] ?? const [];
  set _entries(List<WaterEntry> value) => _days[_day] = value;
  Future<void> _writes = Future.value();
  bool _disposed = false;
  final _failedDays = <DateTime>{};
  bool _loaded = false;

  bool get loaded => _loaded;

  /// Son kaydetme denemesi başarısız olduysa true; kayıtlar yalnızca bellekte kalmış olabilir.
  bool get saveFailed => _failedDays.isNotEmpty;

  Future<void> load() async {
    final entries = await _repository.load();
    if (_disposed) return;
    _days.clear();
    for (final e in entries) {
      _days.putIfAbsent(waterDay(e.time), () => []).add(e);
      _lastId = math.max(_lastId, e.id);
    }
    _day = waterDay(_now());
    _loaded = true;
    _observeGoal(); // Başlangıç durumu: açılışta kutlama oynamaz.
    notifyListeners();
  }

  void refreshDay([DateTime? now]) {
    if (!_loaded) return;
    final day = waterDay(now ?? _now());
    if (day == _day) return;
    _day = day;
    _undoSnapshot = null;
    _observeGoal();
    notifyListeners();
  }

  List<WaterEntry> get todayEntries => _entries.reversed.toList();

  int get totalMl => _entries.fold(0, (sum, e) => sum + e.amountMl);

  double get progress => goalMl == 0 ? 0 : (totalMl / goalMl).clamp(0.0, 1.0);

  // Geri al için bir önceki durumun görüntüsü (yalnız son değişiklik).
  List<WaterEntry>? _undoSnapshot;

  /// Son ekleme/çıkarma/silme geri alınabilir mi?
  bool get canUndo => _undoSnapshot != null;

  Future<void> add(int amountMl) async {
    final now = _now();
    refreshDay(now);
    if (amountMl <= 0) return;
    _undoSnapshot = _entries;
    final nextId = ++_lastId;
    _entries = [
      ..._entries,
      WaterEntry(id: nextId, amountMl: amountMl, time: now),
    ];
    await _commit();
  }

  Future<void> remove(int id) async {
    refreshDay();
    _undoSnapshot = _entries;
    _entries = _entries.where((e) => e.id != id).toList();
    await _commit();
  }

  /// Bugünden [amountMl] kadar su çıkarır (bardak sırasında "son dolu
  /// bardağa dokun"). Kayıtlar hep pozitif kalır, eksi kayıt yazılmaz:
  /// en yeni kayıttan başlanır; kayıt tam [amountMl] ise silinir, büyükse
  /// aynı kayıt azalır (yerinde küçülür), küçükse silinir ve kalan miktar
  /// bir önceki bugünkü kayıttan düşülür. Bugünün toplamı yetmezse hepsi
  /// silinir. Düşülen miktarı döner (0: çıkarılacak bir şey yoktu).
  Future<int> removeAmount(int amountMl) async {
    refreshDay();
    if (amountMl <= 0) return 0;
    var left = amountMl;
    final next = [..._entries];
    for (var i = next.length - 1; i >= 0 && left > 0; i--) {
      final e = next[i];

      if (e.amountMl <= left) {
        left -= e.amountMl;
        next.removeAt(i);
      } else {
        next[i] = WaterEntry(
          id: e.id,
          amountMl: e.amountMl - left,
          time: e.time,
        );
        left = 0;
      }
    }
    final removed = amountMl - left;
    if (removed == 0) return 0;
    _undoSnapshot = _entries;
    _entries = next;
    await _commit();
    return removed;
  }

  /// Son değişikliği geri alır; geri alınacak bir şey yoksa false.
  Future<bool> undo() async {
    refreshDay();
    final snapshot = _undoSnapshot;
    if (snapshot == null) return false;
    _undoSnapshot = null;
    _entries = snapshot;
    await _commit();
    return true;
  }

  Future<void> _commit() {
    final day = _day;
    final snapshot = _entries;
    _writes = _writes.then((_) async {
      try {
        await _repository.saveDay(day, snapshot);
        _failedDays.remove(day);
      } catch (_) {
        _failedDays.add(day);
      }
      if (!_disposed) notifyListeners();
    });
    final pending = _writes;
    _observeGoal();
    notifyListeners();
    return pending;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
