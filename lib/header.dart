import 'dart:async';

import 'package:flutter/material.dart';

import 'greeting.dart';
import 'theme.dart';

/// Greeting, date and a big clock. Ticks once per minute, on the minute.
class Header extends StatefulWidget {
  const Header({
    super.key,
    required this.unit,
    this.action,
    this.trailing,
    this.now = DateTime.now,
  });

  final double unit;

  /// Shown above the clock (the settings button).
  final Widget? action;

  /// Shown under the clock (the weather, in phase 3).
  final Widget? trailing;

  /// Injectable clock for tests.
  final DateTime Function() now;

  @override
  State<Header> createState() => _HeaderState();
}

class _HeaderState extends State<Header> {
  late DateTime _now = widget.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _scheduleTick();
  }

  void _scheduleTick() {
    final now = widget.now();
    final nextMinute = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute + 1,
    );
    _timer = Timer(nextMinute.difference(now), () {
      if (!mounted) return;
      setState(() => _now = widget.now());
      _scheduleTick();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greetingFor(_now),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Palette.ink,
                  fontSize: u * 7.5,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              SizedBox(height: u * 1.5),
              Text(
                dateLine(_now),
                style: TextStyle(
                  color: Palette.ink.withValues(alpha: 0.8),
                  fontSize: u * 4.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: u * 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (widget.action != null) ...[
              widget.action!,
              SizedBox(height: u * 1),
            ],
            Text(
              clockText(_now),
              style: TextStyle(
                color: Palette.ink,
                fontSize: u * 13,
                fontWeight: FontWeight.w300,
                height: 1.0,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (widget.trailing != null) ...[
              SizedBox(height: u * 1),
              widget.trailing!,
            ],
          ],
        ),
      ],
    );
  }
}
