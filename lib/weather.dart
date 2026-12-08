import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Current conditions from Open-Meteo (free, no API key).
class Weather {
  const Weather({
    required this.temperature,
    required this.code,
    required this.isDay,
  });

  /// °C
  final double temperature;

  /// WMO weather code: https://open-meteo.com/en/docs#weathervariables
  final int code;
  final bool isDay;

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
      isDay: (current['is_day'] as num?) != 0,
    );
  }

  String get temperatureText => '${temperature.round()}°C';

  IconData get icon => switch (code) {
    0 || 1 => isDay ? Icons.wb_sunny_rounded : Icons.nightlight_round,
    2 => isDay ? Icons.wb_cloudy_rounded : Icons.nights_stay_rounded,
    3 => Icons.cloud_rounded,
    45 || 48 => Icons.foggy,
    >= 95 => Icons.thunderstorm_rounded,
    >= 71 && <= 77 || 85 || 86 => Icons.ac_unit_rounded,
    >= 51 && <= 82 => Icons.water_drop_rounded,
    _ => Icons.cloud_rounded,
  };
}

class Place {
  const Place(this.name, this.latitude, this.longitude);
  final String name;
  final double latitude;
  final double longitude;
}

const campinas = Place('Campinas', -22.9056, -47.0608);

class WeatherService {
  WeatherService({this.place = campinas});

  final Place place;

  Uri get _uri => Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '${place.latitude}',
    'longitude': '${place.longitude}',
    'current': 'temperature_2m,weather_code,is_day',
    'timezone': 'America/Sao_Paulo',
  });

  Future<Weather> fetch() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(_uri);
      final response = await request.close().timeout(
        const Duration(seconds: 15),
      );
      if (response.statusCode != 200) {
        throw HttpException('Open-Meteo answered ${response.statusCode}');
      }
      final body = await response.transform(utf8.decoder).join();
      return Weather.fromJson(jsonDecode(body) as Map<String, dynamic>);
    } finally {
      client.close(force: true);
    }
  }
}

/// Temperature under the clock. Refreshes every 30 min. On failure (e.g. Wi-Fi
/// still connecting right after boot) it retries every minute, keeps the last
/// reading for up to 3 h, then hides itself. Never shows an error.
class WeatherBadge extends StatefulWidget {
  const WeatherBadge({super.key, required this.unit, this.service});

  final double unit;
  final WeatherService? service;

  @override
  State<WeatherBadge> createState() => _WeatherBadgeState();
}

class _WeatherBadgeState extends State<WeatherBadge> {
  static const _refreshEvery = Duration(minutes: 30);
  static const _retryEvery = Duration(minutes: 1);
  static const _staleAfter = Duration(hours: 3);

  late final WeatherService _service = widget.service ?? WeatherService();
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  Weather? _weather;
  DateTime? _fetchedAt;

  @override
  void initState() {
    super.initState();
    _refresh();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final at = _fetchedAt;
        if (at == null || DateTime.now().difference(at) > _refreshEvery) {
          _refresh();
        }
      },
    );
  }

  Future<void> _refresh() async {
    _timer?.cancel();
    var next = _refreshEvery;
    try {
      final weather = await _service.fetch();
      if (!mounted) return;
      setState(() {
        _weather = weather;
        _fetchedAt = DateTime.now();
      });
    } catch (_) {
      if (!mounted) return;
      next = _retryEvery;
      // Offline or API down: keep the last reading while it is still recent.
      final at = _fetchedAt;
      if (at != null && DateTime.now().difference(at) > _staleAfter) {
        setState(() => _weather = null);
      }
    }
    _timer = Timer(next, _refresh);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final weather = _weather;
    if (weather == null) return const SizedBox.shrink();
    final u = widget.unit;
    // One line, right-aligned with the clock: [icon] 26°C  Campinas
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Icon(weather.icon, size: u * 5, color: Palette.focus),
        SizedBox(width: u * 1.2),
        Text(
          weather.temperatureText,
          style: TextStyle(
            color: Palette.ink,
            fontSize: u * 5.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(width: u * 1.5),
        Text(
          _service.place.name,
          style: TextStyle(
            color: Palette.ink.withValues(alpha: 0.75),
            fontSize: u * 3.6,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
