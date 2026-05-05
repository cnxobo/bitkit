import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color accent;
  final Color onAccent;
  final Color accentContainer;
  final Color onAccentContainer;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color pageBackground;
  final Color sidebarBackground;
  final Color panelBackground;
  final Color subtleBackground;
  final Color elevatedBackground;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textMuted;
  final Color selectedIndicator;
  final Color codeBackground;
  final Color scrim;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color danger;
  final Color dangerContainer;
  final Color onDangerContainer;

  const AppPalette({
    required this.accent,
    required this.onAccent,
    required this.accentContainer,
    required this.onAccentContainer,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.pageBackground,
    required this.sidebarBackground,
    required this.panelBackground,
    required this.subtleBackground,
    required this.elevatedBackground,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textMuted,
    required this.selectedIndicator,
    required this.codeBackground,
    required this.scrim,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.danger,
    required this.dangerContainer,
    required this.onDangerContainer,
  });

  factory AppPalette.fromColorScheme(ColorScheme colorScheme) {
    return AppPalette(
      accent: colorScheme.primary,
      onAccent: colorScheme.onPrimary,
      accentContainer: colorScheme.primaryContainer,
      onAccentContainer: colorScheme.onPrimaryContainer,
      secondaryContainer: colorScheme.secondaryContainer,
      onSecondaryContainer: colorScheme.onSecondaryContainer,
      pageBackground: colorScheme.surface,
      sidebarBackground: colorScheme.surfaceContainerLowest,
      panelBackground: colorScheme.surfaceContainerLow,
      subtleBackground: colorScheme.surfaceContainer,
      elevatedBackground: colorScheme.surfaceContainerHigh,
      border: colorScheme.outlineVariant,
      borderStrong: colorScheme.outline,
      textPrimary: colorScheme.onSurface,
      textMuted: colorScheme.onSurfaceVariant,
      selectedIndicator: colorScheme.primary,
      codeBackground: colorScheme.surfaceContainerHighest,
      scrim: colorScheme.surface.withValues(alpha: 0.62),
      success: colorScheme.primary,
      successContainer: colorScheme.primaryContainer,
      onSuccessContainer: colorScheme.onPrimaryContainer,
      danger: colorScheme.error,
      dangerContainer: colorScheme.errorContainer,
      onDangerContainer: colorScheme.onErrorContainer,
    );
  }

  @override
  AppPalette copyWith({
    Color? accent,
    Color? onAccent,
    Color? accentContainer,
    Color? onAccentContainer,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? pageBackground,
    Color? sidebarBackground,
    Color? panelBackground,
    Color? subtleBackground,
    Color? elevatedBackground,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textMuted,
    Color? selectedIndicator,
    Color? codeBackground,
    Color? scrim,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? danger,
    Color? dangerContainer,
    Color? onDangerContainer,
  }) {
    return AppPalette(
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentContainer: accentContainer ?? this.accentContainer,
      onAccentContainer: onAccentContainer ?? this.onAccentContainer,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      pageBackground: pageBackground ?? this.pageBackground,
      sidebarBackground: sidebarBackground ?? this.sidebarBackground,
      panelBackground: panelBackground ?? this.panelBackground,
      subtleBackground: subtleBackground ?? this.subtleBackground,
      elevatedBackground: elevatedBackground ?? this.elevatedBackground,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      selectedIndicator: selectedIndicator ?? this.selectedIndicator,
      codeBackground: codeBackground ?? this.codeBackground,
      scrim: scrim ?? this.scrim,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      onDangerContainer: onDangerContainer ?? this.onDangerContainer,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      accentContainer: Color.lerp(accentContainer, other.accentContainer, t)!,
      onAccentContainer:
          Color.lerp(onAccentContainer, other.onAccentContainer, t)!,
      secondaryContainer:
          Color.lerp(secondaryContainer, other.secondaryContainer, t)!,
      onSecondaryContainer:
          Color.lerp(onSecondaryContainer, other.onSecondaryContainer, t)!,
      pageBackground: Color.lerp(pageBackground, other.pageBackground, t)!,
      sidebarBackground:
          Color.lerp(sidebarBackground, other.sidebarBackground, t)!,
      panelBackground: Color.lerp(panelBackground, other.panelBackground, t)!,
      subtleBackground:
          Color.lerp(subtleBackground, other.subtleBackground, t)!,
      elevatedBackground:
          Color.lerp(elevatedBackground, other.elevatedBackground, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      selectedIndicator:
          Color.lerp(selectedIndicator, other.selectedIndicator, t)!,
      codeBackground: Color.lerp(codeBackground, other.codeBackground, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      onDangerContainer:
          Color.lerp(onDangerContainer, other.onDangerContainer, t)!,
    );
  }
}

extension AppThemeTokens on ThemeData {
  AppPalette get palette =>
      extension<AppPalette>() ?? AppPalette.fromColorScheme(colorScheme);
}

class AppBreakpoints {
  static const compact = 720.0;
  static const wide = 900.0;
}

class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;

  static double pageHorizontal(BuildContext context) {
    return MediaQuery.sizeOf(context).width < AppBreakpoints.compact ? 16 : 44;
  }

  static double pageTop(BuildContext context) {
    return MediaQuery.sizeOf(context).width < AppBreakpoints.compact ? 20 : 42;
  }
}

class AppRadii {
  static const sm = 4.0;
  static const md = 6.0;
  static const lg = 8.0;

  static BorderRadius get smRadius => BorderRadius.circular(sm);
  static BorderRadius get mdRadius => BorderRadius.circular(md);
  static BorderRadius get lgRadius => BorderRadius.circular(lg);
}

class AppControlSize {
  static const iconButton = 40.0;
  static const sidebarItem = 42.0;
  static const searchHeight = 40.0;
}
