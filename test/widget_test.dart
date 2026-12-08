import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:launcher_maria/apps_service.dart';
import 'package:launcher_maria/home_page.dart';

class FakeAppsService extends AppsService {
  final launched = <String>[];
  var settingsOpened = 0;

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }

  @override
  Future<List<InstalledApp>> listApps() async => const [
    InstalledApp(
      packageName: 'com.android.gallery3d',
      label: 'Galeria',
      isTv: false,
    ),
    InstalledApp(
      packageName: 'com.google.android.youtube.tv',
      label: 'YouTube',
    ),
    InstalledApp(packageName: featuredPackage, label: 'UniTV Free'),
  ];

  @override
  Future<bool> launch(String packageName) async {
    launched.add(packageName);
    return true;
  }
}

void main() {
  testWidgets('UniTV is featured, focused first and opens with select', (
    tester,
  ) async {
    final service = FakeAppsService();
    await tester.pumpWidget(MaterialApp(home: HomePage(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('UniTV Free'), findsOneWidget);
    expect(find.text('Assistir TV'), findsOneWidget);
    expect(find.text('YouTube'), findsOneWidget);

    // Remote's center button opens the focused app: UniTV.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(service.launched, [featuredPackage]);
  });

  testWidgets('gear above the clock opens Android settings', (tester) async {
    final service = FakeAppsService();
    await tester.pumpWidget(MaterialApp(home: HomePage(service: service)));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pump();
    expect(service.settingsOpened, 1);
  });

  testWidgets('phone-style apps get their own row', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HomePage(service: FakeAppsService())),
    );
    await tester.pumpAndSettle();

    // Below the fold on a TV screen: scroll down like the remote would.
    await tester.scrollUntilVisible(
      find.text('Galeria'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Outros aplicativos'), findsOneWidget);
    expect(find.text('Galeria'), findsOneWidget);
    // TV row comes before the other-apps row.
    expect(
      tester.getTopLeft(find.text('YouTube')).dy,
      lessThan(tester.getTopLeft(find.text('Galeria')).dy),
    );
  });
}
