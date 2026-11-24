import 'package:flutter/material.dart';

abstract final class AppColorScheme {
  static const light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF665789),
    onPrimary: Color(0xFFFDF7FF),
    primaryContainer: Color(0xFFD6C3FC),
    onPrimaryContainer: Color(0xFF4A3C6B),

    secondary: Color(0xFF635C71),
    onSecondary: Color(0xFFFDF7FF),
    secondaryContainer: Color(0xFFE9DEF8),
    onSecondaryContainer: Color(0xFF554E63),

    tertiary: Color(0xFF7C526F),
    onTertiary: Color(0xFFFFF7F9),
    tertiaryContainer: Color(0xFFFEC7EA),
    onTertiaryContainer: Color(0xFF663E5A),

    error: Color(0xFFA8364B),
    onError: Color(0xFFFFF7F7),
    errorContainer: Color(0xFFF97386),
    onErrorContainer: Color(0xFF6E0523),

    surface: Color(0xFFFEF7FE),
    onSurface: Color(0xFF34313A),
    surfaceContainerHighest: Color(0xFFE7E0EC),
    onSurfaceVariant: Color(0xFF625D67),
    outline: Color(0xFF7E7983),
    outlineVariant: Color(0xFFB6B0BB),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF0F0D12),
    onInverseSurface: Color(0xFFA09BA1),
    inversePrimary: Color(0xFFD6C3FC),
    surfaceTint: Color(0xFF665789),

    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8F1FA),
    surfaceContainer: Color(0xFFF2ECF5),
    surfaceContainerHigh: Color(0xFFEDE6F0),
  );

  static const dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFCEBFEC),
    onPrimary: Color(0xFF453A5E),
    primaryContainer: Color(0xFF584C72),
    onPrimaryContainer: Color(0xFFEADEFF),

    secondary: Color(0xFFCCC2DB),
    onSecondary: Color(0xFF433D51),
    secondaryContainer: Color(0xFF3F384C),
    onSecondaryContainer: Color(0xFFC5BBD4),

    tertiary: Color(0xFFFFDBF0),
    onTertiary: Color(0xFF6F4663),
    tertiaryContainer: Color(0xFFFEC7EA),
    onTertiaryContainer: Color(0xFF663E5A),

    error: Color(0xFFF97386),
    onError: Color(0xFF490013),
    errorContainer: Color(0xFF871C34),
    onErrorContainer: Color(0xFFFF97A3),

    surface: Color(0xFF0F0D12),
    onSurface: Color(0xFFEAE3EF),
    surfaceContainerHighest: Color(0xFF27242D),
    onSurfaceVariant: Color(0xFFAFA9B4),
    outline: Color(0xFF78737E),
    outlineVariant: Color(0xFF4A4650),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFFEF7FE),
    onInverseSurface: Color(0xFF575459),
    inversePrimary: Color(0xFF65597F),
    surfaceTint: Color(0xFFCEBFEC),

    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF141218),
    surfaceContainer: Color(0xFF1B181F),
    surfaceContainerHigh: Color(0xFF211E26),
  );
}
