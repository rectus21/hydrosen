import 'dart:convert';

import 'package:flutter/services.dart';

enum SkyWeather {
  clear('Açık', 'Clear'),
  cloud('Bulutlu', 'Cloudy'),
  rain('Yağmurlu', 'Rain'),
  snow('Karlı', 'Snow'),
  fog('Sisli', 'Fog'),
  storm('Fırtınalı', 'Storm');

  const SkyWeather(this.tr, this.en);
  final String tr, en;

  static SkyWeather? fromCode(Object? code) => switch (code) {
    0 || 1 => clear,
    2 || 3 => cloud,
    45 || 48 => fog,
    51 ||
    53 ||
    55 ||
    56 ||
    57 ||
    61 ||
    63 ||
    65 ||
    66 ||
    67 ||
    80 ||
    81 ||
    82 => rain,
    71 || 73 || 75 || 77 || 85 || 86 => snow,
    95 || 96 || 99 => storm,
    _ => null,
  };
}

/// Offline subset of GeoNames cities15000, coordinates rounded to 0.01°.
/// Attribution and filtering details in WEATHER.md.
class WeatherCity {
  WeatherCity(this.id, this.name, this.country, this.lat, this.lon);
  final int id;
  final String name, country, lat, lon;
  String get label => '$name · $country';
  late final key = normalize(name);
  static String normalize(String s) => s
      .trim()
      .replaceAll('İ', 'i')
      .toLowerCase()
      .replaceAll('ı', 'i')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u')
      .replaceAll('ğ', 'g')
      .replaceAll('ö', 'o')
      .replaceAll('ç', 'c')
      .replaceAll('â', 'a');
  static Future<List<WeatherCity>> load() async {
    final data = await rootBundle.loadString('assets/weather/cities.tsv');
    return [
      for (final line in const LineSplitter().convert(data))
        if (line.isNotEmpty) _parse(line),
    ];
  }

  static WeatherCity _parse(String line) {
    final a = line.split('\t');
    return WeatherCity(int.parse(a[0]), a[1], a[2], a[3], a[4]);
  }
}
