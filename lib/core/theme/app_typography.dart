import 'package:flutter/material.dart';

abstract final class AppTypography {
  // Основные стили
  static const hero = TextStyle(
    fontFamily: 'Bruk',
    fontSize: 36,
    fontWeight: FontWeight.w400,
  );

  static const title = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 32,
    fontWeight: FontWeight.w700,
  );

  static const sectionTitle = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 26,
    fontWeight: FontWeight.w700,
  );

  static const body = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 20,
    fontWeight: FontWeight.w500,
  );

  static const secondary = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 16,
    fontWeight: FontWeight.w400,
  );

  static const mini = TextStyle(
    fontFamily: 'Nunito',
    fontSize: 14,
    fontWeight: FontWeight.w400,
  );

  // Material 3 mapping
  static const textTheme = TextTheme(
    displayLarge: hero,
    headlineLarge: title,
    headlineMedium: sectionTitle,
    bodyLarge: body,
    bodyMedium: secondary,
    bodySmall: mini,
  );
}
