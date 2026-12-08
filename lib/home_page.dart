import 'package:flutter/material.dart';

import 'app_tile.dart';
import 'apps_service.dart';
import 'header.dart';
import 'settings_button.dart';
import 'theme.dart';
import 'weather.dart';

/// The app that gets the big featured button.
const featuredPackage = 'com.integration.unitvsiptv';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.service});

  final AppsService? service;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final AppsService _service = widget.service ?? AppsService();
  late final AppLifecycleListener _lifecycle;

  /// Back on the home screen, UniTV is always the selected button.
  final _featuredFocus = FocusNode(debugLabel: 'featured');
  List<TvApp>? _apps;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
    // Coming back to the home screen: refresh in case apps were (un)installed.
    _lifecycle = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _featuredFocus.dispose();
    super.dispose();
  }

  void _onResume() {
    _featuredFocus.requestFocus();
    _load();
  }

  Future<void> _load() async {
    try {
      final apps = await _service.listTvApps();
      if (mounted) {
        setState(() {
          _apps = apps;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = _apps == null);
    }
  }

  Future<void> _open(TvApp app) async {
    final ok = await _service.launch(app.packageName);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Não consegui abrir ${app.label}. Tente de novo.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1 unit = 1% of screen height, so the layout scales to any TV.
    final u = MediaQuery.sizeOf(context).height / 100;

    return PopScope(
      canPop: false, // Back never leaves the home screen.
      child: Scaffold(
        body: Stack(
          children: [
            const Positioned.fill(child: _Backdrop()),
            // One group for the whole page so arrows move freely between the
            // header (settings gear) and the app cards, by screen position.
            FocusTraversalGroup(
              policy: ReadingOrderTraversalPolicy(),
              child: Padding(
                padding: EdgeInsets.fromLTRB(u * 9, u * 6, u * 9, u * 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Header(
                      unit: u,
                      action: SettingsButton(
                        unit: u,
                        onPressed: _service.openSettings,
                      ),
                      trailing: WeatherBadge(unit: u),
                    ),
                    SizedBox(height: u * 6),
                    Expanded(child: _body(u)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(double u) {
    final apps = _apps;
    final textStyle = TextStyle(
      color: Palette.ink,
      fontSize: u * 5,
      fontWeight: FontWeight.w600,
    );
    if (apps == null) {
      return Center(
        child: _failed
            ? Text('Não consegui carregar os aplicativos.', style: textStyle)
            : const CircularProgressIndicator(color: Palette.focus),
      );
    }

    final featured = apps
        .where((a) => a.packageName == featuredPackage)
        .firstOrNull;
    final others = apps.where((a) => a.packageName != featuredPackage).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (featured != null)
          SizedBox(
            height: u * 23,
            width: u * 82,
            child: AppTile(
              app: featured,
              color: Palette.pink,
              unit: u,
              featured: true,
              autofocus: true,
              focusNode: _featuredFocus,
              subtitle: 'Assistir TV',
              onOpen: () => _open(featured),
            ),
          ),
        SizedBox(height: u * 5),
        Expanded(
          child: GridView.builder(
            clipBehavior: Clip.none,
            padding: EdgeInsets.symmetric(vertical: u * 2),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: u * 4,
              crossAxisSpacing: u * 4,
              childAspectRatio: 16 / 13,
            ),
            itemCount: others.length,
            itemBuilder: (context, i) => AppTile(
              app: others[i],
              color: Palette.cardColors[i % Palette.cardColors.length],
              unit: u,
              autofocus: featured == null && i == 0,
              onOpen: () => _open(others[i]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Soft palette background: a gentle gradient with two large, faint circles.
/// Cheap to draw (no blur), so it stays smooth on the stick.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Palette.tea, Palette.aqua],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -h * 0.25,
            top: -h * 0.35,
            child: _circle(h * 0.9, Palette.mint.withValues(alpha: 0.8)),
          ),
          Positioned(
            left: -h * 0.3,
            bottom: -h * 0.45,
            child: _circle(h * 0.9, Palette.lime.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}
