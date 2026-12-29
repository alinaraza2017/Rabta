import 'package:material_ui/material_ui.dart';

/// Emerald & Gold palette. Exposed as a [ThemeExtension] so widgets read
/// colours from the active theme and never hard-code them.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.accent,
    required this.onAccent,
    required this.background,
    required this.surface,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.success,
    required this.warning,
    required this.error,
    required this.ai,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color accent;
  final Color onAccent;
  final Color background;
  final Color surface;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color success;
  final Color warning;
  final Color error;
  final Color ai;

  static const light = AppColors(
    primary: Color(0xFF0F4C3A),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFE6F0EC),
    accent: Color(0xFFC8963E),
    onAccent: Color(0xFF1C1917),
    background: Color(0xFFF7F6F2),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE5E2DA),
    textPrimary: Color(0xFF1C1917),
    textSecondary: Color(0xFF6B665E),
    success: Color(0xFF2E7D4F),
    warning: Color(0xFFB7791F),
    error: Color(0xFFA3312A),
    ai: Color(0xFF6B4E9B),
  );

  static const dark = AppColors(
    primary: Color(0xFF3FA27F),
    onPrimary: Color(0xFF0B1511),
    primaryContainer: Color(0xFF1D3A30),
    accent: Color(0xFFD9AE5F),
    onAccent: Color(0xFF1C1917),
    background: Color(0xFF121412),
    surface: Color(0xFF1B1E1C),
    border: Color(0xFF2A2E2B),
    textPrimary: Color(0xFFEDEBE6),
    textSecondary: Color(0xFFA8A39A),
    success: Color(0xFF5DB181),
    warning: Color(0xFFD9A04A),
    error: Color(0xFFD9695F),
    ai: Color(0xFFA78BD0),
  );

  /// Pipeline stage colours (theme independent brand tokens).
  static const stageToContact = Color(0xFF8A857C);
  static const stageContacted = Color(0xFFC8963E);
  static const stageReplied = Color(0xFF6B4E9B);
  static const stageNegotiating = Color(0xFFB7791F);
  static const stageMouSigned = Color(0xFF0F4C3A);
  static const stageDelivered = Color(0xFF2E7D4F);
  static const stageLost = Color(0xFFA3312A);

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      border: mix(border, other.border),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      success: mix(success, other.success),
      warning: mix(warning, other.warning),
      error: mix(error, other.error),
      ai: mix(ai, other.ai),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
}
