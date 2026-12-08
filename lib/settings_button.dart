import 'package:flutter/material.dart';

import 'theme.dart';

/// Small gear above the clock that opens Android settings.
/// Discreet on purpose: reachable with the remote, but not eye-catching.
class SettingsButton extends StatefulWidget {
  const SettingsButton({
    super.key,
    required this.unit,
    required this.onPressed,
  });

  final double unit;
  final VoidCallback onPressed;

  @override
  State<SettingsButton> createState() => _SettingsButtonState();
}

class _SettingsButtonState extends State<SettingsButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final size = u * 6.5;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _focused ? Palette.pink : Colors.white.withValues(alpha: 0.45),
        border: Border.all(
          color: _focused ? Palette.focus : Colors.transparent,
          width: u * 0.8,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          focusColor: Colors.transparent,
          onFocusChange: (f) => setState(() => _focused = f),
          onTap: widget.onPressed,
          child: Semantics(
            label: 'Configurações',
            button: true,
            child: Icon(
              Icons.settings_rounded,
              size: u * 3.8,
              color: Palette.ink.withValues(alpha: _focused ? 1 : 0.6),
            ),
          ),
        ),
      ),
    );
  }
}
