import 'package:cube_x_app/design/typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTypography.buildTheme', () {
    late TextTheme base;
    late TextTheme theme;

    setUp(() {
      base = ThemeData.light().textTheme;
      theme = AppTypography.buildTheme(base);
    });

    test('returns a TextTheme with all required styles', () {
      expect(theme.displaySmall, isNotNull);
      expect(theme.headlineMedium, isNotNull);
      expect(theme.titleLarge, isNotNull);
      expect(theme.titleMedium, isNotNull);
      expect(theme.bodyLarge, isNotNull);
      expect(theme.bodyMedium, isNotNull);
      expect(theme.bodySmall, isNotNull);
      expect(theme.labelLarge, isNotNull);
      expect(theme.labelSmall, isNotNull);
    });

    test('displaySmall has bold weight and tight letter spacing', () {
      expect(theme.displaySmall!.fontWeight, FontWeight.w700);
      expect(theme.displaySmall!.letterSpacing, -0.5);
    });

    test('headlineMedium has semi-bold weight', () {
      expect(theme.headlineMedium!.fontWeight, FontWeight.w600);
    });

    test('titleLarge has semi-bold weight and tight letter spacing', () {
      expect(theme.titleLarge!.fontWeight, FontWeight.w600);
      expect(theme.titleLarge!.letterSpacing, -0.2);
    });

    test('titleMedium has semi-bold weight', () {
      expect(theme.titleMedium!.fontWeight, FontWeight.w600);
    });

    test('bodyLarge has 1.5 line height', () {
      expect(theme.bodyLarge!.height, 1.5);
    });

    test('bodyMedium has 1.5 line height', () {
      expect(theme.bodyMedium!.height, 1.5);
    });

    test('bodySmall has muted color', () {
      expect(theme.bodySmall!.color, const Color(0xFF999999));
    });

    test('labelLarge has semi-bold weight and letter spacing', () {
      expect(theme.labelLarge!.fontWeight, FontWeight.w600);
      expect(theme.labelLarge!.letterSpacing, 0.5);
    });

    test('labelSmall has medium weight and wide letter spacing', () {
      expect(theme.labelSmall!.fontWeight, FontWeight.w500);
      expect(theme.labelSmall!.letterSpacing, 1.0);
    });

    test('preserves unmodified styles from base theme', () {
      // displayLarge should be unchanged from the base
      expect(theme.displayLarge, base.displayLarge);
    });

    test('returns a new TextTheme without mutating the base', () {
      expect(base.bodyMedium!.height, isNot(1.5));
    });
  });
}
