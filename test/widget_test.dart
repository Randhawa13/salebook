// Smoke tests for SaleBook.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:salebook/core/constants/app_colors.dart';

void main() {
  test('Brand palette is defined', () {
    expect(AppColors.primary, isA<Color>());
    expect(AppColors.success, isA<Color>());
    expect(AppColors.danger, isA<Color>());
  });

  test('Light and dark surfaces differ', () {
    expect(AppColors.surface, isNot(equals(AppColors.background)));
  });
}
