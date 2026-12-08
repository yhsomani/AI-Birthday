import 'package:flutter/material.dart';

/// Semantic color roles shared by the Android Birthday Autopilot experience.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.accent,
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.onDanger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.info,
    required this.shadow,
    required this.scrim,
    required this.skeletonBase,
    required this.skeletonHighlight,
    required this.whatsappGreen,
    required this.onWhatsappGreen,
  });

  final Color background, surface, surfaceAlt, border;
  final Color textPrimary, textSecondary;
  final Color primary, onPrimary, primaryContainer, onPrimaryContainer, accent;
  final Color success, onSuccess, warning, onWarning;
  final Color warningContainer, onWarningContainer;
  final Color danger, onDanger, dangerContainer, onDangerContainer, info;
  final Color shadow, scrim, skeletonBase, skeletonHighlight;
  final Color whatsappGreen, onWhatsappGreen;

  /// Cool, calm teal palette from the Android Autopilot prototype.
  static const light = AppPalette(
    background: Color(0xFFF8FAFA),
    surface: Color(0xFFFFFFFF),
    surfaceAlt: Color(0xFFECEEEE),
    border: Color(0xFFBFC8C9),
    textPrimary: Color(0xFF191C1D),
    textSecondary: Color(0xFF3F484A),
    primary: Color(0xFF004349),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD7EDEF),
    onPrimaryContainer: Color(0xFF00363B),
    accent: Color(0xFF477A7F),
    success: Color(0xFF166534),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFF8A4B08),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFFF3D9),
    onWarningContainer: Color(0xFF653600),
    danger: Color(0xFFB3261E),
    onDanger: Color(0xFFFFFFFF),
    dangerContainer: Color(0xFFFFDAD6),
    onDangerContainer: Color(0xFF410002),
    info: Color(0xFF1769AA),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    skeletonBase: Color(0xFFE6EAEA),
    skeletonHighlight: Color(0xFFF4F7F7),
    whatsappGreen: Color(0xFF075E54),
    onWhatsappGreen: Color(0xFFFFFFFF),
  );

  /// Dark companion preserves the same teal identity and readable contrast.
  static const dark = AppPalette(
    background: Color(0xFF101819),
    surface: Color(0xFF182224),
    surfaceAlt: Color(0xFF253234),
    border: Color(0xFF3B4B4D),
    textPrimary: Color(0xFFE9F0F0),
    textSecondary: Color(0xFFB7C4C5),
    primary: Color(0xFF80C5CA),
    onPrimary: Color(0xFF00363B),
    primaryContainer: Color(0xFF164C51),
    onPrimaryContainer: Color(0xFFB8EAED),
    accent: Color(0xFF9CCED1),
    success: Color(0xFF86D6A0),
    onSuccess: Color(0xFF052812),
    warning: Color(0xFFF5C36D),
    onWarning: Color(0xFF2B1900),
    warningContainer: Color(0xFF49300C),
    onWarningContainer: Color(0xFFFFDFA8),
    danger: Color(0xFFFFB4AB),
    onDanger: Color(0xFF690005),
    dangerContainer: Color(0xFF690005),
    onDangerContainer: Color(0xFFFFDAD6),
    info: Color(0xFF8DC7F1),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    skeletonBase: Color(0xFF253234),
    skeletonHighlight: Color(0xFF354648),
    whatsappGreen: Color(0xFF075E54),
    onWhatsappGreen: Color(0xFFFFFFFF),
  );

  @override
  AppPalette copyWith({
    Color? background, Color? surface, Color? surfaceAlt, Color? border,
    Color? textPrimary, Color? textSecondary, Color? primary, Color? onPrimary,
    Color? primaryContainer, Color? onPrimaryContainer, Color? accent,
    Color? success, Color? onSuccess, Color? warning, Color? onWarning,
    Color? warningContainer, Color? onWarningContainer, Color? danger,
    Color? onDanger, Color? dangerContainer, Color? onDangerContainer,
    Color? info, Color? shadow, Color? scrim, Color? skeletonBase,
    Color? skeletonHighlight, Color? whatsappGreen, Color? onWhatsappGreen,
  }) => AppPalette(
    background: background ?? this.background, surface: surface ?? this.surface,
    surfaceAlt: surfaceAlt ?? this.surfaceAlt, border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    primary: primary ?? this.primary, onPrimary: onPrimary ?? this.onPrimary,
    primaryContainer: primaryContainer ?? this.primaryContainer,
    onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
    accent: accent ?? this.accent, success: success ?? this.success,
    onSuccess: onSuccess ?? this.onSuccess, warning: warning ?? this.warning,
    onWarning: onWarning ?? this.onWarning,
    warningContainer: warningContainer ?? this.warningContainer,
    onWarningContainer: onWarningContainer ?? this.onWarningContainer,
    danger: danger ?? this.danger, onDanger: onDanger ?? this.onDanger,
    dangerContainer: dangerContainer ?? this.dangerContainer,
    onDangerContainer: onDangerContainer ?? this.onDangerContainer,
    info: info ?? this.info, shadow: shadow ?? this.shadow,
    scrim: scrim ?? this.scrim, skeletonBase: skeletonBase ?? this.skeletonBase,
    skeletonHighlight: skeletonHighlight ?? this.skeletonHighlight,
    whatsappGreen: whatsappGreen ?? this.whatsappGreen,
    onWhatsappGreen: onWhatsappGreen ?? this.onWhatsappGreen,
  );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background:c(background,other.background), surface:c(surface,other.surface),
      surfaceAlt:c(surfaceAlt,other.surfaceAlt), border:c(border,other.border),
      textPrimary:c(textPrimary,other.textPrimary),
      textSecondary:c(textSecondary,other.textSecondary),
      primary:c(primary,other.primary), onPrimary:c(onPrimary,other.onPrimary),
      primaryContainer:c(primaryContainer,other.primaryContainer),
      onPrimaryContainer:c(onPrimaryContainer,other.onPrimaryContainer),
      accent:c(accent,other.accent), success:c(success,other.success),
      onSuccess:c(onSuccess,other.onSuccess), warning:c(warning,other.warning),
      onWarning:c(onWarning,other.onWarning),
      warningContainer:c(warningContainer,other.warningContainer),
      onWarningContainer:c(onWarningContainer,other.onWarningContainer),
      danger:c(danger,other.danger), onDanger:c(onDanger,other.onDanger),
      dangerContainer:c(dangerContainer,other.dangerContainer),
      onDangerContainer:c(onDangerContainer,other.onDangerContainer),
      info:c(info,other.info), shadow:c(shadow,other.shadow), scrim:c(scrim,other.scrim),
      skeletonBase:c(skeletonBase,other.skeletonBase),
      skeletonHighlight:c(skeletonHighlight,other.skeletonHighlight),
      whatsappGreen:c(whatsappGreen,other.whatsappGreen),
      onWhatsappGreen:c(onWhatsappGreen,other.onWhatsappGreen),
    );
  }
}

/// Active theme palette, with a brightness-aware fallback for isolated widgets.
extension AppPaletteAccess on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>() ??
      (Theme.of(this).brightness == Brightness.dark ? AppPalette.dark : AppPalette.light);
}
