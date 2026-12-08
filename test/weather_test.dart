import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:launcher_maria/weather.dart';

Weather parse(num temp, int code, {int isDay = 1}) => Weather.fromJson({
  'current': {'temperature_2m': temp, 'weather_code': code, 'is_day': isDay},
});

class FakeWeatherService extends WeatherService {
  FakeWeatherService(this.result);
  final Future<Weather> Function() result;

  @override
  Future<Weather> fetch() => result();
}

void main() {
  test('parses Open-Meteo current conditions and rounds to whole °C', () {
    expect(parse(26.6, 0).temperatureText, '27°C');
    expect(parse(-0.4, 0).temperatureText, '0°C');
  });

  test('maps WMO codes to icons', () {
    expect(parse(20, 0).icon, Icons.wb_sunny_rounded);
    expect(parse(20, 0, isDay: 0).icon, Icons.nightlight_round);
    expect(parse(20, 3).icon, Icons.cloud_rounded);
    expect(parse(20, 61).icon, Icons.water_drop_rounded);
    expect(parse(20, 81).icon, Icons.water_drop_rounded);
    expect(parse(20, 95).icon, Icons.thunderstorm_rounded);
  });

  testWidgets('shows temperature and city', (tester) async {
    final service = FakeWeatherService(() async => parse(27.2, 0));
    await tester.pumpWidget(
      MaterialApp(home: WeatherBadge(unit: 7, service: service)),
    );
    await tester.pump();
    expect(find.text('27°C'), findsOneWidget);
    expect(find.text('Campinas'), findsOneWidget);
  });

  testWidgets('offline: shows nothing and no error', (tester) async {
    final service = FakeWeatherService(() async => throw Exception('offline'));
    await tester.pumpWidget(
      MaterialApp(home: WeatherBadge(unit: 7, service: service)),
    );
    await tester.pump();
    expect(find.textContaining('°C'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('after boot without Wi-Fi: retries every minute until it works', (
    tester,
  ) async {
    var calls = 0;
    final service = FakeWeatherService(() async {
      calls++;
      if (calls < 3) throw Exception('no network yet');
      return parse(25, 0);
    });
    await tester.pumpWidget(
      MaterialApp(home: WeatherBadge(unit: 7, service: service)),
    );
    await tester.pump();
    expect(find.text('25°C'), findsNothing);

    await tester.pump(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(calls, 3);
    expect(find.text('25°C'), findsOneWidget);
  });
}
