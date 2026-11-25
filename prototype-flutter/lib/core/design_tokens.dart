import 'package:flutter/material.dart';

/// Charte CiteConnect « airy » : un bleu professionnel décliné en tons clairs,
/// des fonds aérés, des angles généreux et des ombres douces pour une
/// sensation de souplesse et de facilité d'utilisation.
abstract final class DesignTokens {
  // --- Palette : bleu dominant + tons clairs + sémantique ---
  static const Color primary = Color(0xFF3277B5);
  static const Color primaryDeep = Color(0xFF245F93);
  static const Color accentLight = Color(0xFF8AB7DE);
  static const Color sky = Color(0xFFE1EEF9);
  static const Color primarySoft = Color(0xFFEFF6FD);

  static const Color ink = Color(0xFF183047);
  static const Color inkSecondary = Color(0xFF5D7184);
  static const Color inkMuted = Color(0xFF8A9CAD);

  static const Color surface = Color(0xFFF6F9FC);
  static const Color card = Color(0xFFFFFFFF);
  static const Color divider = Color(0xFFE4EDF5);
  static const Color cardBorder = Color(0xFFEAF1F7);

  static const Color darkPanel = Color(0xFF10233A);
  static const Color darkCard = Color(0xFF18314E);
  static const Color textOnDark = Color(0xFFA9BCCD);

  static const Color success = Color(0xFF17A673);
  static const Color warning = Color(0xFFF2A33C);
  static const Color danger = Color(0xFFE5484D);
  static const Color info = Color(0xFF1878E0);

  // --- Échelle typographique ---
  static const double screenTitle = 28;
  static const double sectionHeading = 16;
  static const double tileValue = 15;
  static const double tileLabel = 13;
  static const double caption = 12;
  static const double tabLabel = 10.5;

  // --- Rythme visuel : angles plus arrondis, respiration accrue ---
  static const double pageGutter = 20;
  static const double cardRadius = 20;
  static const double iconTileRadius = 14;
  static const double sheetRadius = 26;
  static const double pillRadius = 999;
  static const double cardPadding = 16;
  static const double gapSection = 24;
  static const double gapTile = 12;

  /// Ombre douce teintée bleu : les cartes semblent flotter légèrement.
  static List<BoxShadow> get softShadow => const [
        BoxShadow(
          color: Color(0x0F3277B5),
          blurRadius: 24,
          offset: Offset(0, 10),
        ),
        BoxShadow(
          color: Color(0x080F233A),
          blurRadius: 6,
          offset: Offset(0, 2),
        ),
      ];

  /// Dégradé clair des en-têtes et cartes mises en avant.
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFECF5FD), Color(0xFFF9FCFF)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6CA6D8), Color(0xFF3277B5)],
  );
}
