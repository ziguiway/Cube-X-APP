import 'package:flutter/material.dart';
import 'package:cube_x_app/design/colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppColors.primary is deep indigo', () {
    expect(AppColors.primary, const Color(0xFF1A1A2E));
  });

  test('AppColors.accent is red', () {
    expect(AppColors.accent, const Color(0xFFE94560));
  });

  test('AppColors.success is green', () {
    expect(AppColors.success, const Color(0xFF00C853));
  });

  test('AppColors.background is light gray', () {
    expect(AppColors.background, const Color(0xFFF4F5F8));
  });

  test('AppColors.textPrimary matches primary', () {
    expect(AppColors.textPrimary, AppColors.primary);
  });
}