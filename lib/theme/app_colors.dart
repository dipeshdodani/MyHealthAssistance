import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF080C20);
  static const Color surface = Color(0xFF0F1330);
  static const Color cardBg = Color(0xFF141836);
  static const Color cardBg2 = Color(0xFF1A1F3A);

  // Brand
  static const Color cyan = Color(0xFF00E5FF);
  static const Color cyanDark = Color(0xFF00B4D8);
  static const Color purple = Color(0xFF7C3AED);
  static const Color purpleLight = Color(0xFFA855F7);
  static const Color blue = Color(0xFF3B82F6);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF43F5E);
  static const Color dangerLight = Color(0xFFFB7185);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8892B0);
  static const Color textMuted = Color(0xFF4A5568);

  // Borders
  static const Color border = Color(0xFF1E2347);
  static const Color borderLight = Color(0xFF2D3561);

  // Gradients
  static const List<Color> primaryGradient = [cyan, purple];
  static const List<Color> cyanGradient = [Color(0xFF00E5FF), Color(0xFF0077B6)];
  static const List<Color> purpleGradient = [Color(0xFF7C3AED), Color(0xFFC026D3)];
  static const List<Color> successGradient = [Color(0xFF10B981), Color(0xFF059669)];
  static const List<Color> dangerGradient = [Color(0xFFF43F5E), Color(0xFFBE123C)];
  static const List<Color> warningGradient = [Color(0xFFF59E0B), Color(0xFFD97706)];
  static const List<Color> darkCardGradient = [Color(0xFF1A1F3A), Color(0xFF0F1229)];
  static const List<Color> glassGradient = [
    Color(0x22FFFFFF),
    Color(0x0AFFFFFF),
  ];

  static LinearGradient get primaryLinear => const LinearGradient(
        colors: primaryGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get cyanLinear => const LinearGradient(
        colors: cyanGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get purpleLinear => const LinearGradient(
        colors: purpleGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get successLinear => const LinearGradient(
        colors: successGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get dangerLinear => const LinearGradient(
        colors: dangerGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get warningLinear => const LinearGradient(
        colors: warningGradient,
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get darkCardLinear => const LinearGradient(
        colors: darkCardGradient,
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
}
