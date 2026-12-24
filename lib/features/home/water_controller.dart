import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../data/streak_repository.dart';
import '../../data/water_repository.dart';
import '../../domain/badges.dart';
import '../../domain/drink_type.dart';
import '../../domain/streak.dart';
import '../../domain/water_entry.dart';
import 'goal_celebration.dart';

/// Günlük su takibinin durumu. Kayıtlar [WaterRepository] ile kalıcıdır.
/// "Bugün", yerel saate göre takvim günüdür (gece 00:00'da yeni gün başlar).
class WaterController extends ChangeNotifier {
  WaterController({
    required this._repository,
    this._goalMl = 2000,
    DateTime Function()? now,
    StreakRepository? streakRepository,
  }) : _now = now ?? DateTime.now,
       _streakRepository = streakRepository ?? InMemoryStreakRepository();

  final WaterRepository _repository;
  final StreakRepository _streakRepository;
  final DateTime Function() _now;
  int _goalMl;

  int get goalMl => _goalMl;

  /// Denetleyicinin saati (testlerde sahte olabilir).
  DateTime get now => _now();

  /// Ayarlardan gelen yeni günlük hedef; kayıtlar etkilenmez.
  set goalMl(int value) {
    if (value == _goalMl) return;
    _goalMl = value;
    _observeGoal();
    _flushStreak();
    notifyListeners();
  }

  var _goalTracker = GoalCelebrationTracker();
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
    _syncStreak();
  }

  // ---- Seri ve rozetler ---------------------------------------------------

  StreakData? _streakData;
  StreakStatus _streak = StreakStatus.empty;
  String? _savedStreakJson;
  String? _currentStreakJson;

  /// Güncel seri durumu (bugün bitmediyse dünkü seri bozulmadan gösterilir).
  StreakStatus get streak => _streak;

  /// Kazanılan rozetler ve tarihleri.
  Map<String, DateTime> get earnedBadges =>
      Map.unmodifiable(_streakData?.badges ?? const <String, DateTime>{});

  /// Kazanılmış ama kutlama penceresi henüz gösterilmemiş rozetler, değerce
  /// artan sırada (en küçük önce).
  List<BadgeDef> get pendingBadges {
    final d = _streakData;
    if (d == null) return const [];
    return [
      for (final b in Badges.all)
        if (d.badges.containsKey(b.id) && !d.celebrated.contains(b.id)) b,
    ];
  }

  /// Kutlama gösterildi; rozet bir daha kutlanmaz.
  Future<void> markBadgeCelebrated(String id) async {
    final d = _streakData;
    if (d == null || d.celebrated.contains(id)) return;
    _streakData = d.copyWith(celebrated: {...d.celebrated, id});
    _currentStreakJson = jsonEncode(_streakData!.toJson());
    notifyListeners();
    await _flushStreak();
  }

  /// Kalıcı seri verisi (yedek için); henüz yüklenmediyse null.
  StreakData? get streakData => _streakData;

  /// Tüm kayıtları ve seriyi [entries] / [streak] ile DEĞİŞTİRİR (yedekten geri
  /// yükleme). Önce kalıcı depoya yazılır; yazım başarısız olursa hiçbir şey
  /// değişmez (bellek ve depo eski hâlinde kalır) ve hata yeniden fırlatılır.
  /// [streak] null ise seri kayıtlardan yeniden kurulur. Kutlama oynamaz.
  Future<void> replaceAll(
    List<WaterEntry> entries, {
    StreakData? streak,
    int? goalMl,
  }) async {
    await _writes;
    await _streakWrites;
    // Kayıtlı veri okunamadan değiştirilirse, hata hâlinde geri dönülecek
    // liste eksik olur.
    if (!await ensureStoredRead()) throw StateError('Kayıtlar okunamadı');
    final oldEntries = _entries;
    final oldStreak = _streakData;
    final oldGoal = _goalMl;
    await _repository.save(entries);
    _entries = [...entries];
    if (goalMl != null) _goalMl = goalMl;
    _streakData = streak;
    _streakUnread = false;
    _undoSnapshot = null;
    _goalTracker = GoalCelebrationTracker();
    _loaded = true;
    _syncStreak();
    final data = _streakData;
    if (data != null) {
      try {
        await _streakRepository.save(data);
        _savedStreakJson = _currentStreakJson;
      } catch (_) {
        // Seri yazılamadı: kayıtları da eski hâline döndür (kısmi geri yükleme yok).
        _entries = oldEntries;
        await _repository.save(oldEntries);
        _streakData = oldStreak;
        _goalMl = oldGoal;
        _syncStreak();
        notifyListeners();
        rethrow;
      }
    }
    _writeFailed = false;
    _saveFailed = false;
    _observeGoal();
    notifyListeners();
  }

  /// Gün değişmiş olabilir (uygulama öne geldi): seriyi bugüne getirir.
  Future<void> refresh() async {
    if (!_loaded) return;
    _syncStreak();
    notifyListeners();
    await _flushStreak();
  }

  Map<DateTime, int> _dailyTotals() {
    final totals = <DateTime, int>{};
    for (final e in _entries) {
      totals.update(
        dayOf(e.time),
        (v) => v + e.countedMl,
        ifAbsent: () => e.countedMl,
      );
    }
    return totals;
  }

  void _syncStreak() {
    // Kayıtlar okunamadıysa eksik listeyle seri hesaplanmaz.
    if (!_loaded || _unread) return;
    final result = StreakEngine.advance(
      data: _streakData,
      now: _now(),
      dailyCountedMl: _dailyTotals(),
      goalMl: _goalMl,
    );
    _streakData = result.data;
    _streak = result.status;
    _currentStreakJson = jsonEncode(result.data.toJson());
  }

  Future<void> _streakWrites = Future.value();
  Future<void> _flushStreak() =>
      _streakWrites = _streakWrites.then((_) => _writeStreak());

  Future<void> _writeStreak() async {
    if (_streakUnread) return; // Okunamayan serinin üstüne yazılmaz.
    final data = _streakData;
    final json = _currentStreakJson;
    if (data == null || json == null || json == _savedStreakJson) return;
    try {
      await _streakRepository.save(data);
      _savedStreakJson = json;
    } catch (_) {
      // Seri kaydedilemese de kayıtlar etkilenmez; sonraki değişimde denenir.
    }
  }

  List<WaterEntry> _entries = [];
  // Depo başarıyla okunana kadar true: [_entries] yalnız bu oturumda eklenenleri
  // içerir ve depoya yazılmaz.
  bool _unread = true;
  bool _streakUnread = true;
  bool _loaded = false;
  bool _saveFailed = false;

  bool get loaded => _loaded;

  /// Depodaki kayıtlar henüz okunamadıysa true: toplamlar ve liste eksiktir.
  bool get recordsUnread => _unread;

  /// Kayıtlar ve seri depodan okunmuşsa true; değilse gösterilen veri eksiktir.
  bool get storedDataRead => !_unread && !_streakUnread;

  /// Yedekten önce: okunamayan veriyi yeniden okumayı dener.
  Future<void> retryRead() async {
    await retrySave();
    await _readStreak();
  }

  /// Son kaydetme denemesi başarısız olduysa true; kayıtlar yalnızca bellekte kalmış olabilir.
  bool get saveFailed => _saveFailed;

  /// Kayıtlı veri henüz okunmadıysa okur ve bu oturumda eklenenlerle
  /// birleştirir. Okunamazsa false döner; hiçbir şey değişmez.
  Future<bool> ensureStoredRead() async {
    if (!_unread) return true;
    final List<WaterEntry> stored;
    try {
      stored = await _repository.load();
    } catch (_) {
      return false;
    }
    if (!_unread) return true; // Bu arada başka bir çağrı birleştirdi.
    _unread = false;
    _entries = [...stored, ..._entries];
    final undo = _undoSnapshot;
    if (undo != null) _undoSnapshot = [...stored, ...undo];
    // Sonradan okunan geçmiş kutlama oynatmaz.
    _goalTracker = GoalCelebrationTracker();
    _observeGoal();
    return true;
  }

  Future<void> _readStreak() async {
    if (!_streakUnread) return;
    try {
      final data = await _streakRepository.load();
      if (!_streakUnread) return;
      _streakData = data;
      _savedStreakJson = data == null ? null : jsonEncode(data.toJson());
      _streakUnread = false;
      _syncStreak();
    } catch (_) {
      // Sonraki yazımda yeniden denenir.
    }
  }

  Future<void> load() async {
    // Bozuk/erişilemeyen depolama uygulamayı sonsuz yükleme ekranında
    // bırakmasın. Kullanıcı bellekte kayıt eklemeye devam edebilir.
    final read = await ensureStoredRead();
    if (!read) _saveFailed = true;
    await _readStreak();
    _loaded = true;
    _observeGoal(); // Başlangıç durumu: açılışta kutlama oynamaz.
    notifyListeners();
    await _flushStreak();
  }

  // En yeni önce: önce saat, eşitse sonradan eklenen (büyük kimlik).
  static int _newestFirst(WaterEntry a, WaterEntry b) {
    final c = b.time.compareTo(a.time);
    return c != 0 ? c : b.id.compareTo(a.id);
  }

  /// Bugünün kayıtları, en yeni önde.
  List<WaterEntry> get todayEntries => entriesForDay(now);

  List<WaterEntry> entriesForDay(DateTime date) =>
      _entries.where((e) => _sameDay(e.time, date)).toList()
        ..sort(_newestFirst);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  Iterable<WaterEntry> get reminderHistory => UnmodifiableListView(_entries);

  /// Tüm kayıtlar, en yeni önce. Geçmiş günler Kayıtlar sekmesinde gösterilir.
  List<WaterEntry> get allEntries => [..._entries]..sort(_newestFirst);

  /// Bugünün hedefe sayılan toplamı (içecek oranlarıyla).
  int get totalMl {
    final date = now;
    var total = 0;
    for (final entry in _entries) {
      if (_sameDay(entry.time, date)) total += entry.countedMl;
    }
    return total;
  }

  double get progress => goalMl == 0 ? 0 : (totalMl / goalMl).clamp(0.0, 1.0);

  // Şimdiye kadar görülen en büyük kayıt kimliği: silinen bir kaydın kimliği
  // yeni kayda verilmez; böylece "Geri al" aradaki yeni kaydı ezmez.
  int _idFloor = 0;

  void _rememberIds() {
    _idFloor = _entries.fold(_idFloor, (m, e) => math.max(m, e.id));
  }

  // Geri al için bir önceki durumun görüntüsü (yalnız son değişiklik).
  List<WaterEntry>? _undoSnapshot;

  /// Son ekleme/çıkarma/silme geri alınabilir mi?
  bool get canUndo => _undoSnapshot != null;

  /// Kayıt ekler. Varsayılan: şimdi, su. Geçmiş bir [time] bugünün toplamını
  /// etkilemez.
  Future<void> add(
    int amountMl, {
    DrinkType drink = DrinkType.water,
    DateTime? time,
  }) async {
    if (amountMl <= 0) return;
    _undoSnapshot = _entries;
    _rememberIds();
    // Depo okunamadıysa kayıtlı kimlikler bilinmez; çakışmayacak yerden başla.
    if (_unread) _idFloor = math.max(_idFloor, _now().millisecondsSinceEpoch);
    final nextId = _idFloor + 1;
    _entries = [
      ..._entries,
      WaterEntry(
        id: nextId,
        amountMl: amountMl,
        time: time ?? _now(),
        drink: drink,
      ),
    ];
    _observeGoal();
    notifyListeners();
    await _persist();
  }

  /// Kaydı yerinde günceller (kimlik korunur). Kayıt yoksa false.
  Future<bool> update(
    int id, {
    int? amountMl,
    DateTime? time,
    DrinkType? drink,
  }) async {
    if (amountMl != null && amountMl <= 0) return false;
    final index = _entries.indexWhere((e) => e.id == id);
    if (index < 0) return false;
    _undoSnapshot = _entries;
    _entries = [
      for (var i = 0; i < _entries.length; i++)
        i == index
            ? _entries[i].copyWith(amountMl: amountMl, time: time, drink: drink)
            : _entries[i],
    ];
    _observeGoal();
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> remove(int id) async {
    await removeTracked(id);
  }

  /// [remove] gibi; silinen kaydı (kimlik, miktar, saat, içecek aynen) döner,
  /// kayıt yoksa null. "Geri al" için [restoreEntries]'e verilir.
  Future<WaterEntry?> removeTracked(int id) async {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) return null;
    final removed = _entries[index];
    _rememberIds();
    _undoSnapshot = _entries;
    _entries = _entries.where((e) => e.id != id).toList();
    _observeGoal();
    notifyListeners();
    await _persist();
    return removed;
  }

  /// Kayıtları özgün hâlleriyle geri koyar: kimliği hâlâ varsa yerinde eski
  /// değerine döndürür, yoksa yeniden ekler. Aradan eklenen başka kayıtlara
  /// dokunmaz.
  Future<void> restoreEntries(Iterable<WaterEntry> originals) async {
    final list = originals.toList();
    if (list.isEmpty) return;
    _undoSnapshot = _entries;
    final next = [..._entries];
    for (final o in list) {
      final i = next.indexWhere((e) => e.id == o.id);
      if (i >= 0) {
        next[i] = o;
      } else {
        next.add(o);
      }
    }
    _entries = next;
    _observeGoal();
    notifyListeners();
    await _persist();
  }

  /// Bugünden [amountMl] kadar su çıkarır (bardak sırasında "son dolu
  /// bardağa dokun"). Kayıtlar hep pozitif kalır, eksi kayıt yazılmaz:
  /// en yeni kayıttan başlanır; kayıt tam [amountMl] ise silinir, büyükse
  /// aynı kayıt azalır (yerinde küçülür), küçükse silinir ve kalan miktar
  /// bir önceki bugünkü kayıttan düşülür. Bugünün toplamı yetmezse hepsi
  /// silinir. Düşülen miktarı döner (0: çıkarılacak bir şey yoktu).
  Future<int> removeAmount(int amountMl) async =>
      (await removeAmountTracked(amountMl)).removed;

  /// [removeAmount] gibi; ayrıca silinen/küçültülen kayıtların özgün
  /// hâllerini döner ([restoreEntries] ile geri alınır).
  Future<({int removed, List<WaterEntry> originals})> removeAmountTracked(
    int amountMl,
  ) async {
    const none = (removed: 0, originals: <WaterEntry>[]);
    if (amountMl <= 0) return none;
    var left = amountMl;
    final touched = <WaterEntry>[];
    final next = [..._entries];
    // Miktar hedefe sayılan ml'dir; en yeni bugünkü kayıttan başlanır.
    for (final e in todayEntries) {
      if (left <= 0) break;
      final i = next.indexWhere((x) => x.id == e.id);
      touched.add(e);
      if (e.countedMl <= left) {
        left -= e.countedMl;
        next.removeAt(i);
      } else {
        // Ham miktarı, kalan sayılan miktara karşılık gelecek şekilde küçült.
        final keepCounted = e.countedMl - left;
        final raw = math.max(1, (keepCounted * 100 / e.drink.percent).round());
        next[i] = e.copyWith(amountMl: raw);
        left = 0;
      }
    }
    final removed = amountMl - left;
    if (removed == 0) return none;
    _rememberIds();
    _undoSnapshot = _entries;
    _entries = next;
    _observeGoal();
    notifyListeners();
    await _persist();
    return (removed: removed, originals: touched);
  }

  /// Son değişikliği geri alır; geri alınacak bir şey yoksa false.
  Future<bool> undo() async {
    final snapshot = _undoSnapshot;
    if (snapshot == null) return false;
    _undoSnapshot = null;
    _entries = snapshot;
    _observeGoal();
    notifyListeners();
    await _persist();
    return true;
  }

  // Serialize snapshots so slow writes cannot overwrite newer drinks.
  Future<void> _writes = Future.value();
  bool _writeFailed = false;
  bool get canRetrySave => _writeFailed || (_loaded && _unread);
  Future<void> retrySave() async {
    if (canRetrySave) await _persist();
  }

  Future<void> _persist() {
    // Okuma öncesi alınan görüntü eksiktir; o durumda güncel liste yazılır.
    final snapshot = _unread ? null : _entries;
    return _writes = _writes.then((_) => _saveSnapshot(snapshot));
  }

  Future<void> _saveSnapshot(List<WaterEntry>? snapshot) async {
    try {
      if (!await ensureStoredRead()) throw StateError('Kayıtlar okunamadı');
      await _repository.save(snapshot ?? _entries);
      _saveFailed = false;
    } catch (_) {
      _saveFailed = true;
    }
    await _readStreak();
    _writeFailed = _saveFailed;
    notifyListeners();
    await _flushStreak();
  }
}
