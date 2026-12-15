import 'package:flutter/foundation.dart';

import '../../data/settings_repository.dart';
import '../../domain/app_settings.dart';
import '../thermos/thermos_theme.dart';

/// Ayarların durumu. Değişiklik hemen yansır, ardından kalıcı olarak saklanır.
class SettingsController extends ChangeNotifier {
  SettingsController({required this._repository});

  final SettingsRepository _repository;

  AppSettings _settings = const AppSettings();
  Future<void> _writes = Future.value();
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool _loaded = false;
  bool _saveFailed = false;

  bool get loaded => _loaded;

  /// Son kaydetme denemesi başarısız olduysa true.
  bool get saveFailed => _saveFailed;
  AppSettings get settings => _settings;
  ThermosShape get shape => _settings.shape;
  ThermosTheme get theme => _settings.theme;
  int get goalMl => _settings.goalMl;
  int get glassMl => _settings.glassMl;
  bool get animatedCelebrations => _settings.animatedCelebrations;

  Future<void> load() async {
    try {
      _settings = await _repository.load();
    } catch (_) {
      _settings = const AppSettings(); // Okunamazsa varsayılanlarla aç.
    }
    if (_disposed) return;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setShape(ThermosShape shape) =>
      _update(_settings.copyWith(shape: shape));

  Future<void> setTheme(ThermosTheme theme) =>
      _update(_settings.copyWith(theme: theme));

  Future<void> setGoalMl(int ml) =>
      _update(_settings.copyWith(goalMl: AppSettings.normalizeGoal(ml)));

  Future<void> setGlassMl(int ml) =>
      _update(_settings.copyWith(glassMl: AppSettings.normalizeGlass(ml)));

  Future<void> setAnimatedCelebrations(bool on) =>
      _update(_settings.copyWith(animatedCelebrations: on));

  Future<void> _update(AppSettings next) {
    _settings = next;
    _writes = _writes.then((_) async {
      try {
        await _repository.save(next);
        _saveFailed = false;
      } catch (_) {
        _saveFailed = true;
      }
      if (!_disposed) notifyListeners();
    });
    notifyListeners();
    return _writes;
  }
}
