import 'package:material_ui/material_ui.dart';

/// Tokens couleurs stricts du système de design Dusk (AMOLED sans lumière bleue).
abstract final class DuskColors {
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF000000);
  static const Color surfaceContainerLow = Color(0xFF0B0B0D);
  static const Color surfaceContainer = Color(0xFF121215);
  static const Color surfaceContainerHigh = Color(0xFF1A1A1F);

  static const Color onBackground = Color(0xFFE5E0D8);
  static const Color onSurface = Color(0xFFE5E0D8);
  static const Color onSurfaceVariant = Color(0xFF8C877E);

  /// Terracotta ambré doux (crises) — aucun rouge vif.
  static const Color primary = Color(0xFFD17B54);
  static const Color onPrimary = Color(0xFF000000);
  static const Color primaryContainer = Color(0xFF360F00);
  static const Color onPrimaryContainer = Color(0xFFFFDBCD);

  /// Vert sauge doux (traitement de fond / observance).
  static const Color secondary = Color(0xFF6B9E7E);
  static const Color onSecondary = Color(0xFF000000);
  static const Color secondaryContainer = Color(0xFF1D5035);
  static const Color onSecondaryContainer = Color(0xFFB9EFCB);

  static const Color outline = Color(0xFF8C877E);
  static const Color outlineVariant = Color(0xFF222228);
}

/// Thème Material 3 AMOLED ultra-sombre optimisé photophobie.
abstract final class DuskTheme {
  static ThemeData dark() {
    const ColorScheme colorScheme = ColorScheme.dark(
      surface: DuskColors.surface,
      onSurface: DuskColors.onSurface,
      onSurfaceVariant: DuskColors.onSurfaceVariant,
      surfaceContainerLowest: DuskColors.background,
      surfaceContainerLow: DuskColors.surfaceContainerLow,
      surfaceContainer: DuskColors.surfaceContainer,
      surfaceContainerHigh: DuskColors.surfaceContainerHigh,
      primary: DuskColors.primary,
      onPrimary: DuskColors.onPrimary,
      primaryContainer: DuskColors.primaryContainer,
      onPrimaryContainer: DuskColors.onPrimaryContainer,
      secondary: DuskColors.secondary,
      onSecondary: DuskColors.onSecondary,
      secondaryContainer: DuskColors.secondaryContainer,
      onSecondaryContainer: DuskColors.onSecondaryContainer,
      error: DuskColors.primary,
      onError: DuskColors.onPrimary,
      outline: DuskColors.outline,
      outlineVariant: DuskColors.outlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'AtkinsonHyperlegible',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: DuskColors.background,
      canvasColor: DuskColors.background,
      cardTheme: const CardThemeData(
        color: DuskColors.surfaceContainer,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: DuskColors.outlineVariant, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: DuskColors.outlineVariant,
        thickness: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: DuskColors.background,
        foregroundColor: DuskColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
    );
  }
}
