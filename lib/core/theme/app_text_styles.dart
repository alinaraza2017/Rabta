import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Inter type scale. Colours are applied by the theme.
abstract final class AppTextStyles {
  static final display = GoogleFonts.inter(
    fontSize: 28,
    fontWeight: FontWeight.w700,
  );
  static final title = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
  );
  static final subtitle = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
  );
  static final body = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  // A separate style: copyWith(fontWeight:) would fake the bold weight instead
  // of using the SemiBold font file.
  static final bodyStrong = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );
  static final caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
  );

  static TextTheme textTheme(Color primary, Color secondary) => TextTheme(
    displaySmall: display.copyWith(color: primary),
    headlineSmall: title.copyWith(color: primary),
    titleLarge: title.copyWith(color: primary),
    titleMedium: subtitle.copyWith(color: primary),
    titleSmall: bodyStrong.copyWith(color: primary),
    bodyLarge: body.copyWith(color: primary),
    bodyMedium: body.copyWith(color: primary),
    bodySmall: caption.copyWith(color: secondary),
    labelLarge: bodyStrong.copyWith(color: primary),
    labelMedium: caption.copyWith(color: secondary),
    labelSmall: caption.copyWith(color: secondary),
  );
}
