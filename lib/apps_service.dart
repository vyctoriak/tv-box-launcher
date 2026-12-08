import 'package:flutter/services.dart';

/// A TV app installed on the device.
class TvApp {
  const TvApp({
    required this.packageName,
    required this.label,
    this.banner,
    this.icon,
  });

  final String packageName;
  final String label;

  /// 320x180 TV banner, when the app provides one.
  final Uint8List? banner;

  /// Square launcher icon, used when there is no banner.
  final Uint8List? icon;

  factory TvApp.fromMap(Map<Object?, Object?> map) => TvApp(
    packageName: map['package'] as String,
    label: map['label'] as String,
    banner: map['banner'] as Uint8List?,
    icon: map['icon'] as Uint8List?,
  );
}

/// Talks to the Android side (MainActivity.kt) to list and open apps.
class AppsService {
  static const _channel = MethodChannel('launcher_maria/apps');

  Future<List<TvApp>> listTvApps() async {
    final raw =
        await _channel.invokeListMethod<Object?>('listTvApps') ?? const [];
    return raw.cast<Map<Object?, Object?>>().map(TvApp.fromMap).toList();
  }

  Future<bool> launch(String packageName) async =>
      await _channel.invokeMethod<bool>('launchApp', {
        'package': packageName,
      }) ??
      false;

  Future<bool> openSettings() async =>
      await _channel.invokeMethod<bool>('openSettings') ?? false;
}
