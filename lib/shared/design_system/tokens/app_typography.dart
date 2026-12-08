import 'package:flutter/material.dart';

import 'app_palette.dart';

/// Bundled typography system. Uses the local font files shipped in assets.
abstract final class AppTypography {
  static const String displayFont = 'BricolageGrotesque';
  static const String bodyFont = 'Outfit';

  static TextTheme buildTextTheme(Brightness brightness) {
    final palette = brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
    final base =
        (brightness == Brightness.dark ? ThemeData.dark() : ThemeData.light())
            .textTheme;

    TextStyle display(
      TextStyle? style, {
      double? size,
      double? height,
      double spacing = -0.25,
    }) => (style ?? const TextStyle()).copyWith(
      fontFamily: displayFont,
      fontWeight: FontWeight.w700,
      fontSize: size,
      height: height,
      letterSpacing: spacing,
      color: palette.textPrimary,
    );

    TextStyle body(
      TextStyle? style, {
      double? size,
      double? height,
      FontWeight weight = FontWeight.w400,
      Color? color,
    }) => (style ?? const TextStyle()).copyWith(
      fontFamily: bodyFont,
      fontWeight: weight,
      fontSize: size,
      height: height,
      color: color ?? palette.textPrimary,
    );

    return base
        .apply(
          fontFamily: bodyFont,
          bodyColor: palette.textPrimary,
          displayColor: palette.textPrimary,
        )
        .copyWith(
          displayLarge: display(base.displayLarge, size: 32, height: 40 / 32),
          displayMedium: display(base.displayMedium, size: 30, height: 36 / 30),
          displaySmall: display(base.displaySmall, size: 28, height: 36 / 28),
          headlineLarge: display(base.headlineLarge, size: 30, height: 36 / 30),
          headlineMedium: display(
            base.headlineMedium,
            size: 24,
            height: 32 / 24,
          ),
          headlineSmall: display(base.headlineSmall, size: 20, height: 28 / 20),
          titleLarge: display(
            base.titleLarge,
            size: 18,
            height: 24 / 18,
            spacing: 0,
          ),
          titleMedium: body(
            base.titleMedium,
            size: 16,
            height: 22 / 16,
            weight: FontWeight.w600,
          ),
          titleSmall: body(
            base.titleSmall,
            size: 14,
            height: 20 / 14,
            weight: FontWeight.w600,
          ),
          bodyLarge: body(base.bodyLarge, size: 16, height: 24 / 16),
          bodyMedium: body(base.bodyMedium, size: 14, height: 20 / 14),
          bodySmall: body(
            base.bodySmall,
            size: 12,
            height: 18 / 12,
            color: palette.textSecondary,
          ),
          labelLarge: body(
            base.labelLarge,
            size: 14,
            height: 20 / 14,
            weight: FontWeight.w600,
          ),
          labelMedium: body(
            base.labelMedium,
            size: 12,
            height: 16 / 12,
            weight: FontWeight.w600,
          ),
          labelSmall: body(
            base.labelSmall,
            size: 11,
            height: 14 / 11,
            weight: FontWeight.w500,
          ),
        );
  }
}
