import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  /// Returns the app's text theme built on DM Sans via Google Fonts.
  static TextTheme get textTheme => _buildTheme(GoogleFonts.dmSansTextTheme());

  /// Builds the customized [TextTheme] from the given [base].
  ///
  /// Exposed for testing so callers can supply a [TextTheme] without
  /// triggering Google Fonts network requests.
  @visibleForTesting
  static TextTheme buildTheme(TextTheme base) => _buildTheme(base);

  static TextTheme _buildTheme(TextTheme base) {
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        height: 1.5,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        height: 1.5,
      ),
      bodySmall: base.bodySmall?.copyWith(
        color: const Color(0xFF999999),
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontWeight: FontWeight.w500,
        letterSpacing: 1.0,
      ),
    );
  }

  static TextStyle get mono => GoogleFonts.jetBrainsMono(
        fontSize: 13,
        fontWeight: FontWeight.w500,
      );

  static TextStyle get monoLarge => GoogleFonts.jetBrainsMono(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      );
}
