import 'package:flutter/material.dart';

abstract final class ProfilStyle {
  static const maroon = Color(0xFF800020);
  static const roseDark = Color(0xFF9E1B4C);
  static const rose = Color(0xFFB8305F);
  static const blush = Color(0xFFFBE3EA);
  static const blushMuda = Color(0xFFFDF0F3);
  static const muted = Color(0xFF85606C);
  static const teks = Color(0xFF5E1A2E);
  static const garis = Color(0xFFF6E3E8);
  static const cincin = Color(0xFFF0C9D3);

  static List<BoxShadow> get bayangan => [
        BoxShadow(
          color: maroon.withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}
