import 'package:flutter/material.dart';

import 'apps_service.dart';
import 'theme.dart';

/// A big, remote-friendly app button: grows and gets a thick ring when focused.
class AppTile extends StatefulWidget {
  const AppTile({
    super.key,
    required this.app,
    required this.color,
    required this.onOpen,
    required this.unit,
    this.featured = false,
    this.autofocus = false,
    this.subtitle,
    this.focusNode,
  });

  final InstalledApp app;
  final Color color;
  final VoidCallback onOpen;

  /// Layout unit (screen-height based) so sizes look the same on any TV.
  final double unit;
  final bool featured;
  final bool autofocus;
  final String? subtitle;
  final FocusNode? focusNode;

  @override
  State<AppTile> createState() => _AppTileState();
}

class _AppTileState extends State<AppTile> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final u = widget.unit;
    final radius = BorderRadius.circular(u * 4);
    final image = widget.app.banner ?? widget.app.icon;
    final labelStyle = TextStyle(
      color: Palette.ink,
      fontSize: u * (widget.featured ? 5.6 : 3.0),
      fontWeight: FontWeight.w700,
      height: 1.1,
    );

    return AnimatedScale(
      scale: _focused ? 1.08 : 1.0,
      duration: const Duration(milliseconds: 120),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          color: widget.color,
          borderRadius: radius,
          border: Border.all(
            color: _focused ? Palette.focus : Colors.transparent,
            width: u * 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: _focused ? 0.28 : 0.12),
              blurRadius: u * (_focused ? 6 : 3),
              offset: Offset(0, u * 1.2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            autofocus: widget.autofocus,
            focusNode: widget.focusNode,
            borderRadius: radius,
            focusColor: Colors.transparent,
            onFocusChange: (f) {
              setState(() => _focused = f);
              // Keep the selected card fully on screen, zoom included.
              if (f) {
                Scrollable.ensureVisible(
                  context,
                  alignment: 0.5,
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                );
              }
            },
            onTap: widget.onOpen,
            child: Padding(
              padding: EdgeInsets.all(u * (widget.featured ? 2.5 : 1.6)),
              child: widget.featured
                  ? Row(
                      children: [
                        if (image != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(u * 2.5),
                            child: Image.memory(
                              image,
                              height: u * 18,
                              gaplessPlayback: true,
                            ),
                          ),
                        SizedBox(width: u * 4),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.app.label,
                                style: labelStyle,
                                maxLines: 1,
                              ),
                              if (widget.subtitle != null) ...[
                                SizedBox(height: u * 1.5),
                                Text(
                                  widget.subtitle!,
                                  style: labelStyle.copyWith(
                                    fontSize: u * 3.6,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: image != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(u * 2),
                                  child: Image.memory(
                                    image,
                                    fit: BoxFit.contain,
                                    gaplessPlayback: true,
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                        SizedBox(height: u * 1.2),
                        // Shrinks long names to fit instead of cutting them ("Play St...").
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            widget.app.label,
                            style: labelStyle,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
