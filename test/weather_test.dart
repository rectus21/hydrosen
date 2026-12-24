import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:hydrosen/app/weather_sky.dart';
import 'package:hydrosen/domain/weather.dart';
import 'package:hydrosen/services/weather_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<void> flush() => Future<void>.delayed(Duration.zero);
  http.Response code(int n) =>
      http.Response('{"current":{"weather_code":$n,"temperature_2m":31}}', 200);
  for (final eol in ['\n', '\r\n']) {
    test('City list parses with ${eol.length == 1 ? 'LF' : 'CRLF'} line ends', () async {
      const asset = 'assets/weather/cities.tsv';
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMessageHandler(
        'flutter/assets',
        (_) async => ByteData.sublistView(
          utf8.encode('1\tAnkara\tTR\t39.92\t32.85$eol' '2\tBursa\tTR\t40.20\t29.06$eol'),
        ),
      );
      rootBundle.evict(asset);
      addTearDown(() {
        messenger.setMockMessageHandler('flutter/assets', null);
        rootBundle.evict(asset);
      });
      final cities = await WeatherCity.load();
      expect(cities.map((c) => c.lon), ['32.85', '29.06']);
    });
  }
  test(
    'City search is local and only confirmed city coordinates are sent',
    () async {
      final requests = <Uri>[];
      WeatherController create() => WeatherController(
        client: () => MockClient((req) async {
          requests.add(req.url);
          return code(61);
        }),
      );
      final service = create();
      await service.load();
      final cities = await WeatherCity.load();
      final city = cities.firstWhere((c) => c.key == 'istanbul');
      expect(WeatherCity.normalize('İSTANBUL'), city.key);
      expect(requests, isEmpty);
      await service.select(city);
      await flush();
      expect(
        requests.single,
        Uri.parse(
          'https://api.open-meteo.com/v1/forecast?latitude=41.01&longitude=28.95&current=weather_code%2Ctemperature_2m',
        ),
      );
      expect(service.sky, SkyWeather.rain);
      expect(service.temperatureC, 31);
      service.dispose();
      final restored = create();
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.city?.id, city.id);
      expect(requests.length, 2);
      await restored.select(null);
      restored.setActive(false);
      restored.setActive(true);
      await restored.load();
      await flush();
      expect(restored.sky, isNull);
      expect(requests.length, 2);
      expect(
        (await SharedPreferences.getInstance()).containsKey(
          WeatherController.key,
        ),
        isFalse,
      );
    },
  );
  test('Background pauses requests, old city cannot overwrite current weather, errors fall back', () async {
    final cities = await WeatherCity.load();
    final pending = Completer<http.Response>();
    int calls = 0;
    final service = WeatherController(
      remember: false,
      client: () => MockClient((req) async {
        calls++;
        if (calls == 1) return pending.future;
        return code(calls == 2 ? 75 : 1234);
      }),
    );
    addTearDown(service.dispose);
    service.setActive(false);
    await service.select(cities.first);
    expect(calls, 0);
    service.setActive(true);
    await flush();
    expect(calls, 1);
    await service.select(cities[1]);
    await flush();
    pending.complete(code(0));
    await flush();
    expect(service.sky, SkyWeather.snow);
    await service.refresh();
    expect(service.failed, isTrue);
    expect(service.sky, isNull);
  });
  test('Each weather scene renders and moves', () async {
    Future<List<int>> frame(SkyWeather sky, double phase) async {
      final rec = ui.PictureRecorder();
      WeatherSky.paint(ui.Canvas(rec), const ui.Size(200, 400), sky, 12, phase);
      final pic = rec.endRecording();
      final img = await pic.toImage(200, 400);
      final bytes = await img.toByteData();
      img.dispose();
      pic.dispose();
      return bytes!.buffer.asUint8List();
    }

    expect([0, 3, 82, 71, 48, 99].map(SkyWeather.fromCode), SkyWeather.values);
    for (final sky in SkyWeather.values) {
      final a = await frame(sky, 0), b = await frame(sky, .2);
      expect(a.indexed.any((v) => v.$2 != b[v.$1]), isTrue, reason: sky.name);
    }
  });
}
