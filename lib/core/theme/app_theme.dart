import 'package:flutter/material.dart';
import 'package:flutter_schedule/core/theme/app_typography.dart';
import 'app_color_scheme.dart';

abstract final class AppTheme {
  static ThemeData light = ThemeData(
    useMaterial3: true,
    colorScheme: AppColorScheme.light,
    textTheme: AppTypography.textTheme,
  );

  static ThemeData dark = ThemeData(
    useMaterial3: true,
    colorScheme: AppColorScheme.dark,
    textTheme: AppTypography.textTheme,
  );
}
