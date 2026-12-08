import 'package:flutter/material.dart';

/// Palette: https://coolors.co/bcf4f5-b4ebca-d9f2b4-d3fac7-ffb7c3
abstract final class Palette {
  static const aqua = Color(0xFFBCF4F5);
  static const mint = Color(0xFFB4EBCA);
  static const lime = Color(0xFFD9F2B4);
  static const tea = Color(0xFFD3FAC7);
  static const pink = Color(0xFFFFB7C3);

  /// Dark text: readable (WCAG AA) on every palette color.
  static const ink = Color(0xFF1F2A2E);

  /// Thick focus ring, darker than [pink] so it stands out on light cards.
  static const focus = Color(0xFFE2617A);

  static const cardColors = [aqua, mint, lime, tea];
}
