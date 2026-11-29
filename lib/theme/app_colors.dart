import 'package:flutter/material.dart';
import '../app_state.dart';

/// Theme-aware color tokens for Saathi, registered as a [ThemeExtension]
/// on both light and dark [ThemeData].
/// Light mode colors match the original palette identically.
/// Dark mode uses a warm, calm deep-teal/charcoal palette.
@immutable
class SaathiColors extends ThemeExtension<SaathiColors> {
  final Color background;
  final Color surface;
  final Color border;
  final Color primary;
  final Color deepTeal;
  final Color softTealSurface;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;
  final Color dangerSurface;
  final Color dangerBorder;
  final Color sosButton;
  final Color sosButtonActive;
  final Color headerGradientStart;
  final Color headerGradientEnd;

  const SaathiColors({
    required this.background,
    required this.surface,
    required this.border,
    required this.primary,
    required this.deepTeal,
    required this.softTealSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    required this.dangerSurface,
    required this.dangerBorder,
    required this.sosButton,
    required this.sosButtonActive,
    required this.headerGradientStart,
    required this.headerGradientEnd,
  });

  static const SaathiColors light = SaathiColors(
    background: Color(0xFFFDF6EC),
    surface: Colors.white,
    border: Color(0xFFD6E8E4),
    primary: Color(0xFF0D9488),
    deepTeal: Color(0xFF134E4A),
    softTealSurface: Color(0xFFE6F4F1),
    textPrimary: Color(0xFF134E4A),
    textSecondary: Color(0xFF57534E),
    textMuted: Color(0xFF78716C),
    success: Colors.green,
    warning: Color(0xFFEA580C),
    danger: Color(0xFFDC2626),
    dangerSurface: Color(0xFFFDECEA),
    dangerBorder: Color(0xFFF5C6C0),
    sosButton: Color(0xFFDC2626),
    sosButtonActive: Color(0xFF991B1B),
    headerGradientStart: Color(0xFF134E4A),
    headerGradientEnd: Color(0xFF0D9488),
  );

  static const SaathiColors dark = SaathiColors(
    background: Color(0xFF14201E),
    surface: Color(0xFF1C2B28),
    border: Color(0xFF2E3F3C),
    primary: Color(0xFF14B8A6),
    deepTeal: Color(0xFF0D9488),
    softTealSurface: Color(0xFF113B38),
    textPrimary: Color(0xFFF3F4F6),
    textSecondary: Color(0xFF9CA3AF),
    textMuted: Color(0xFF9CA3AF),
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    dangerSurface: Color(0xFF381C1E),
    dangerBorder: Color(0xFF6B2C30),
    sosButton: Color(0xFFDC2626),
    sosButtonActive: Color(0xFF991B1B),
    headerGradientStart: Color(0xFF113B38),
    headerGradientEnd: Color(0xFF0D9488),
  );

  @override
  SaathiColors copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? primary,
    Color? deepTeal,
    Color? softTealSurface,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? success,
    Color? warning,
    Color? danger,
    Color? dangerSurface,
    Color? dangerBorder,
    Color? sosButton,
    Color? sosButtonActive,
    Color? headerGradientStart,
    Color? headerGradientEnd,
  }) {
    return SaathiColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      primary: primary ?? this.primary,
      deepTeal: deepTeal ?? this.deepTeal,
      softTealSurface: softTealSurface ?? this.softTealSurface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      dangerBorder: dangerBorder ?? this.dangerBorder,
      sosButton: sosButton ?? this.sosButton,
      sosButtonActive: sosButtonActive ?? this.sosButtonActive,
      headerGradientStart: headerGradientStart ?? this.headerGradientStart,
      headerGradientEnd: headerGradientEnd ?? this.headerGradientEnd,
    );
  }

  @override
  SaathiColors lerp(ThemeExtension<SaathiColors>? other, double t) {
    if (other is! SaathiColors) return this;
    return SaathiColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      border: Color.lerp(border, other.border, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      deepTeal: Color.lerp(deepTeal, other.deepTeal, t)!,
      softTealSurface: Color.lerp(softTealSurface, other.softTealSurface, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerSurface: Color.lerp(dangerSurface, other.dangerSurface, t)!,
      dangerBorder: Color.lerp(dangerBorder, other.dangerBorder, t)!,
      sosButton: Color.lerp(sosButton, other.sosButton, t)!,
      sosButtonActive: Color.lerp(sosButtonActive, other.sosButtonActive, t)!,
      headerGradientStart: Color.lerp(headerGradientStart, other.headerGradientStart, t)!,
      headerGradientEnd: Color.lerp(headerGradientEnd, other.headerGradientEnd, t)!,
    );
  }
}

/// Shared color accessors for Saathi.
/// Prefer [AppColors.of(context)] inside widgets so colors automatically follow
/// the active [ThemeData] brightness.
class AppColors {
  /// Resolve the theme-aware [SaathiColors] from the widget's [BuildContext].
  static SaathiColors of(BuildContext context) {
    final ext = Theme.of(context).extension<SaathiColors>();
    if (ext != null) return ext;
    return Theme.of(context).brightness == Brightness.dark
        ? SaathiColors.dark
        : SaathiColors.light;
  }

  static bool isDarkContext(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Light palette constants (preserved verbatim)
  static const Color background = Color(0xFFFDF6EC);
  static const Color primary = Color(0xFF0D9488);
  static const Color primaryDark = Color(0xFF134E4A);
  static const Color textSecondary = Color(0xFF57534E);
  static const Color textMuted = Color(0xFF78716C);
  static const Color cardBorder = Color(0xFFD6E8E4);
  static const Color chipBackground = Color(0xFFE6F4F1);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFF991B1B);

  // Dark palette constants
  static const Color darkBackground = Color(0xFF14201E);
  static const Color darkCard = Color(0xFF1C2B28);
  static const Color darkBorder = Color(0xFF2E3F3C);
  static const Color darkPrimary = Color(0xFF14B8A6);
  static const Color darkDeepTeal = Color(0xFF0D9488);
  static const Color darkChip = Color(0xFF113B38);
  static const Color darkTextPrimary = Color(0xFFF3F4F6);
  static const Color darkTextSecondary = Color(0xFF9CA3AF);
  static const Color darkTextMuted = Color(0xFF9CA3AF);
  static const Color darkSuccess = Color(0xFF4ADE80);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkDanger = Color(0xFFF87171);

  // Adaptive getters
  static bool get isDark => AppState.themeMode.value == ThemeMode.dark;
  static Color get cardBackground => isDark ? darkCard : Colors.white;
  static Color get adaptiveBackground => isDark ? darkBackground : background;
  static Color get adaptiveBorder => isDark ? darkBorder : cardBorder;
  static Color get adaptiveChip => isDark ? darkChip : chipBackground;
  static Color get adaptivePrimary => isDark ? darkPrimary : primary;
  static Color get adaptivePrimaryDark => isDark ? darkTextPrimary : primaryDark;
  static Color get adaptiveTextSecondary => isDark ? darkTextSecondary : textSecondary;
  static Color get adaptiveTextMuted => isDark ? darkTextMuted : textMuted;
  static Color get adaptiveDanger => isDark ? darkDanger : danger;
}
