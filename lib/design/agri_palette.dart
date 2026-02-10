import 'package:flutter/material.dart';

class AgriPalette {
  static const Color green900 = Color(0xFF1B5E20);
  static const Color green800 = Color(0xFF2E7D32);
  static const Color green600 = Color(0xFF43A047);
  static const Color green500 = Color(0xFF4CAF50);
  static const Color green300 = Color(0xFF81C784);

  static const Color earth700 = Color(0xFF5D4037);
  static const Color earth600 = Color(0xFF6D4C41);
  static const Color earth500 = Color(0xFF8D6E63);
  static const Color earth400 = Color(0xFFA1887F);

  static const Color surfaceWarm = Color(0xFFFDFCF5);
  static const Color surfaceDark = Color(0xFF0E1511);

  static const Color danger = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF16A34A);

  static LinearGradient backgroundGradient({required bool dark, double t = 0}) {
    if (dark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(const Color(0xFF07130C), const Color(0xFF0C1A12), t)!,
          Color.lerp(const Color(0xFF0B2216), const Color(0xFF1A2E23), t)!,
          Color.lerp(const Color(0xFF23160E), const Color(0xFF1B1A0E), t)!,
        ],
      );
    }

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color.lerp(const Color(0xFFE8F5E9), const Color(0xFFDFF3E2), t)!,
        Color.lerp(const Color(0xFFF1F8E9), const Color(0xFFEAF6EE), t)!,
        Color.lerp(const Color(0xFFFFF8E1), const Color(0xFFF8F2E8), t)!,
      ],
    );
  }
}

