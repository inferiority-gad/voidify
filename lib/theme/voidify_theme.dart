import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';

class VoidifyColors {
  const VoidifyColors._();

  static const Color amoledBlack = Color(0xFF000000);
  static const Color deepSurface = Color(0xFF0A0A0E);
  static const Color cardSurface = Color(0xFF111116);
  static const Color glassFill = Color(0xCC121218);
  static const Color glassBorder = Color(0x1EFFFFFF);
  static const Color subtleBorder = Color(0x14FFFFFF);
  static const Color textPrimary = Color(0xFFF5F5F7);
  static const Color textSecondary = Color(0xFF9A9AA6);
  static const Color textTertiary = Color(0xFF63636E);
}

class VoidifyTypography {
  const VoidifyTypography._();

  /// Expressive handwritten Pacifico font with bundled offline fallback.
  static TextStyle pacifico({
    double fontSize = 24,
    Color color = VoidifyColors.textPrimary,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.pacifico(
      fontSize: fontSize,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Display heading that respects the user's Pacifico customization toggle.
  static TextStyle heading(
    AppSettings settings, {
    double fontSize = 22,
    Color color = VoidifyColors.textPrimary,
    FontWeight weight = FontWeight.w700,
    double? height,
    double? letterSpacing,
  }) {
    if (settings.usePacificoHeadings) {
      return pacifico(
        fontSize: fontSize,
        color: color,
        height: height ?? 1.2,
        letterSpacing: letterSpacing,
      );
    }
    return TextStyle(
      fontSize: fontSize,
      fontWeight: weight,
      color: color,
      height: height ?? 1.15,
      letterSpacing: letterSpacing ?? -0.4,
    );
  }
}

ThemeData buildVoidifyTheme(AppSettings settings) {
  final primary = Color(settings.accentPreset.primaryHex);
  final secondary = Color(settings.accentPreset.secondaryHex);

  const colorSchemeBase = ColorScheme.dark(
    surface: VoidifyColors.amoledBlack,
    onSurface: VoidifyColors.textPrimary,
    surfaceContainerLowest: VoidifyColors.amoledBlack,
    surfaceContainerLow: VoidifyColors.deepSurface,
    surfaceContainer: VoidifyColors.cardSurface,
    surfaceContainerHigh: Color(0xFF17171F),
    surfaceContainerHighest: Color(0xFF20202B),
    outline: VoidifyColors.glassBorder,
    outlineVariant: VoidifyColors.subtleBorder,
  );

  final scheme = colorSchemeBase.copyWith(
    primary: primary,
    onPrimary: _contrastFor(primary),
    secondary: secondary,
    onSecondary: VoidifyColors.textPrimary,
    tertiary: primary.withValues(alpha: 0.72),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: VoidifyColors.amoledBlack,
    canvasColor: VoidifyColors.amoledBlack,
    colorScheme: scheme,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      foregroundColor: VoidifyColors.textPrimary,
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: VoidifyColors.textPrimary,
      ),
      headlineSmall: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: VoidifyColors.textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: VoidifyColors.textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: VoidifyColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        color: VoidifyColors.textSecondary,
        height: 1.35,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        color: VoidifyColors.textTertiary,
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Color(0xFF0B0B10),
      modalBackgroundColor: Color(0xFF0B0B10),
      showDragHandle: true,
      dragHandleColor: Color(0x44FFFFFF),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xFF101016),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: VoidifyColors.glassBorder),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xFF171720),
      contentTextStyle: const TextStyle(color: VoidifyColors.textPrimary),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: VoidifyColors.glassBorder),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: primary,
      inactiveTrackColor: const Color(0x2EFFFFFF),
      thumbColor: VoidifyColors.textPrimary,
      overlayColor: primary.withValues(alpha: 0.2),
      trackHeight: 3,
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
    ),
  );
}

Color _contrastFor(Color color) {
  final luminance = color.computeLuminance();
  return luminance > 0.45 ? VoidifyColors.amoledBlack : VoidifyColors.textPrimary;
}
