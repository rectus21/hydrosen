import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/weather.dart';

/// Consent is stored separately on this device, never in exported backups.
class WeatherController extends ChangeNotifier {
  WeatherController({
    this.remember = true,
    this.demo,
    http.Client Function()? client,
  }) : _client = client ?? http.Client.new;
  static const key = 'weather_city_v1';
  final bool remember;
  final SkyWeather? demo;
  final http.Client Function() _client;
  WeatherCity? city;
  double? temperatureC;
  SkyWeather? _current;
  SkyWeather? get sky => _choiceVersion == 0 && city == null ? demo : _current;
  bool loading = false, failed = false, saving = false;
  bool _active = true, _disposed = false;
  int _version = 0, _choiceVersion = 0;
  bool _pausedByUser = false;
  DateTime? _next;
  Timer? _timer;
  http.Client? _pending;

  Future<void> load() async {
    if (!remember) return;
    final version = _choiceVersion;
    try {
      final id = (await SharedPreferences.getInstance()).get(key);
      if (id is! int || _disposed || version != _choiceVersion) return;
      final cities = await WeatherCity.load();
      if (_disposed || version != _choiceVersion) return;
      city = cities.where((c) => c.id == id).firstOrNull;
      if (city != null) {
        notifyListeners();
        await refresh();
      }
    } catch (_) {
      /* A missing preference must never enable the network. */
    }
  }

  Future<bool> select(WeatherCity? value) async {
    if (saving || _disposed) return false;
    saving = true;
    _choiceVersion++;
    _stop();
    notifyListeners();
    var ok = true;
    try {
      if (remember) {
        final prefs = await SharedPreferences.getInstance();
        ok = value == null
            ? await prefs.remove(key)
            : await prefs.setInt(key, value.id);
      }
    } catch (_) {
      ok = false;
    }
    if (_disposed) return false;
    saving = false;
    if (value == null) {
      _pausedByUser = true;
      temperatureC = null;
      _current = null;
    }
    if (ok) {
      _pausedByUser = false;
      city = value;
      failed = false;
      _next = null;
      temperatureC = null;
      _current = null;
    }
    notifyListeners();
    _schedule();
    return ok;
  }

  void _stop() {
    _version++;
    _timer?.cancel();
    _pending?.close();
    _pending = null;
    loading = false;
  }

  void setActive(bool active) {
    if (_active == active) return;
    _active = active;
    if (!active) {
      _stop();
    } else {
      _schedule();
    }
  }

  void _schedule() {
    _timer?.cancel();
    if (_pausedByUser ||
        _disposed ||
        !_active ||
        city == null ||
        saving ||
        loading) {
      return;
    }
    final wait = _next?.difference(DateTime.now()) ?? Duration.zero;
    if (wait <= Duration.zero) {
      unawaited(refresh());
    } else {
      _timer = Timer(wait, refresh);
    }
  }

  Future<void> refresh() async {
    final selected = city;
    if (_pausedByUser ||
        selected == null ||
        loading ||
        saving ||
        !_active ||
        _disposed) {
      return;
    }
    _timer?.cancel();
    final version = ++_version;
    loading = true;
    notifyListeners();
    final client = _pending = _client();
    try {
      final response = await client
          .get(
            Uri.https('api.open-meteo.com', '/v1/forecast', {
              'latitude': selected.lat,
              'longitude': selected.lon,
              'current': 'weather_code,temperature_2m',
            }),
          )
          .timeout(const Duration(seconds: 8));
      if (version != _version) return;
      if (response.statusCode != 200) throw const FormatException();
      final data = jsonDecode(response.body);
      final condition = SkyWeather.fromCode(data['current']['weather_code']);
      if (condition == null) throw const FormatException();
      final temperature = data['current']['temperature_2m'];
      temperatureC = temperature is num ? temperature.toDouble() : null;
      _current = condition;
      failed = false;
    } catch (_) {
      if (version != _version) return;
      failed = true;
      temperatureC = null;
      _current = null;
    } finally {
      if (version == _version) {
        client.close();
        _pending = null;
        loading = false;
        _next = DateTime.now().add(Duration(minutes: failed ? 10 : 30));
        notifyListeners();
        _schedule();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _stop();
    super.dispose();
  }
}
