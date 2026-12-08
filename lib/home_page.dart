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
  List<InstalledApp>? _apps;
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
      final apps = await _service.listApps();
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

  Future<void> _open(InstalledApp app) async {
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
                padding: EdgeInsets.fromLTRB(u * 3, u * 6, u * 3, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: u * 6),
                      child: Header(
                        unit: u,
                        action: SettingsButton(
                          unit: u,
                          onPressed: _service.openSettings,
                        ),
                        trailing: WeatherBadge(unit: u),
                      ),
                    ),
                    SizedBox(height: u * 2),
                    // The app list pads itself (room for the focus zoom and shadow).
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
    final rest = apps.where((a) => a.packageName != featuredPackage);
    final tvApps = rest.where((a) => a.isTv).toList();
    final otherApps = rest.where((a) => !a.isTv).toList();
    final firstFocus = featured != null
        ? null
        : (tvApps.isNotEmpty ? tvApps.first : otherApps.firstOrNull);

    // Scrolls by itself as the remote moves focus down to the second row.
    return ListView(
      // Room around the cards so the focus zoom is never cut off.
      padding: EdgeInsets.fromLTRB(u * 6, u * 5, u * 6, u * 6),
      children: [
        if (featured != null)
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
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
          ),
        if (tvApps.isNotEmpty) ...[
          SizedBox(height: u * 5),
          _AppRow(apps: tvApps, unit: u, autofocus: firstFocus, onOpen: _open),
        ],
        if (otherApps.isNotEmpty) ...[
          SizedBox(height: u * 4),
          _SectionTitle('Outros aplicativos', unit: u),
          SizedBox(height: u * 1.5),
          _AppRow(
            apps: otherApps,
            unit: u,
            colorOffset: 2,
            autofocus: firstFocus,
            onOpen: _open,
          ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {required this.unit});

  final String text;
  final double unit;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      color: Palette.ink.withValues(alpha: 0.75),
      fontSize: unit * 3.6,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// One row of app cards, five per screen width; scrolls sideways if longer.
class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.apps,
    required this.unit,
    required this.onOpen,
    this.colorOffset = 0,
    this.autofocus,
  });

  final List<InstalledApp> apps;
  final double unit;
  final void Function(InstalledApp) onOpen;
  final int colorOffset;
  final InstalledApp? autofocus;

  @override
  Widget build(BuildContext context) {
    final u = unit;
    final gap = u * 4;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap * 4) / 5;
        final height = width * 13 / 16;
        return SizedBox(
          height: height,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: apps.length,
            separatorBuilder: (_, _) => SizedBox(width: gap),
            itemBuilder: (context, i) => SizedBox(
              width: width,
              child: AppTile(
                app: apps[i],
                color: Palette
                    .cardColors[(i + colorOffset) % Palette.cardColors.length],
                unit: u,
                autofocus: identical(apps[i], autofocus),
                onOpen: () => onOpen(apps[i]),
              ),
            ),
          ),
        );
      },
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
