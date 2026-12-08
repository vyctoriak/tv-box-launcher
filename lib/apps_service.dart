import 'package:flutter/services.dart';

/// An app installed on the device.
class InstalledApp {
  const InstalledApp({
    required this.packageName,
    required this.label,
    this.isTv = true,
    this.banner,
    this.icon,
  });

  final String packageName;
  final String label;

  /// Made for TV (has a LEANBACK_LAUNCHER entry); false for phone-style apps.
  final bool isTv;

  /// 320x180 TV banner, when the app provides one.
  final Uint8List? banner;

  /// Square launcher icon, used when there is no banner.
  final Uint8List? icon;

  factory InstalledApp.fromMap(Map<Object?, Object?> map) => InstalledApp(
    packageName: map['package'] as String,
    label: map['label'] as String,
    isTv: map['tv'] as bool? ?? true,
    banner: map['banner'] as Uint8List?,
    icon: map['icon'] as Uint8List?,
  );
}

/// Talks to the Android side (MainActivity.kt) to list and open apps.
class AppsService {
  static const _channel = MethodChannel('launcher_maria/apps');

  Future<List<InstalledApp>> listApps() async {
    final raw =
        await _channel.invokeListMethod<Object?>('listApps') ?? const [];
    return raw.cast<Map<Object?, Object?>>().map(InstalledApp.fromMap).toList();
  }

  Future<bool> launch(String packageName) async =>
      await _channel.invokeMethod<bool>('launchApp', {
        'package': packageName,
      }) ??
      false;

  Future<bool> openSettings() async =>
      await _channel.invokeMethod<bool>('openSettings') ?? false;
}
