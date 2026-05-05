import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';

class AppTheme {
  static const _primary = Color(0xFF303030);
  static const _lightPalette = AppPalette(
    accent: Color(0xFF303030),
    onAccent: Colors.white,
    accentContainer: Color(0xFFE6E6E6),
    onAccentContainer: Color(0xFF1D1D1D),
    secondaryContainer: Color(0xFFF0F0F0),
    onSecondaryContainer: Color(0xFF1D1D1D),
    pageBackground: Color(0xFFFAFAFA),
    sidebarBackground: Color(0xFFF4F4F4),
    panelBackground: Color(0xFFFFFFFF),
    subtleBackground: Color(0xFFF7F7F7),
    elevatedBackground: Color(0xFFF0F0F0),
    border: Color(0xFFDADADA),
    borderStrong: Color(0xFF8A8A8A),
    textPrimary: Color(0xFF1D1D1D),
    textMuted: Color(0xFF666666),
    selectedIndicator: Color(0xFF303030),
    codeBackground: Color(0xFFE6E6E6),
    scrim: Color(0x9EFAFAFA),
    success: Color(0xFF2F5D3A),
    successContainer: Color(0xFFE5EFE7),
    onSuccessContainer: Color(0xFF17351E),
    danger: Color(0xFF8F3330),
    dangerContainer: Color(0xFFF3E4E2),
    onDangerContainer: Color(0xFF4B1715),
  );
  static const _darkPalette = AppPalette(
    accent: Color(0xFFE8E8E8),
    onAccent: Color(0xFF1D1D1D),
    accentContainer: Color(0xFF3A3A3A),
    onAccentContainer: Color(0xFFF1F1F1),
    secondaryContainer: Color(0xFF303030),
    onSecondaryContainer: Color(0xFFEDEDED),
    pageBackground: Color(0xFF121212),
    sidebarBackground: Color(0xFF0C0C0C),
    panelBackground: Color(0xFF1A1A1A),
    subtleBackground: Color(0xFF202020),
    elevatedBackground: Color(0xFF2A2A2A),
    border: Color(0xFF444444),
    borderStrong: Color(0xFF8E8E8E),
    textPrimary: Color(0xFFEDEDED),
    textMuted: Color(0xFFC7C7C7),
    selectedIndicator: Color(0xFFE8E8E8),
    codeBackground: Color(0xFF363636),
    scrim: Color(0x9E121212),
    success: Color(0xFF9AC7A2),
    successContainer: Color(0xFF213E28),
    onSuccessContainer: Color(0xFFDFF1E2),
    danger: Color(0xFFFFB4AB),
    dangerContainer: Color(0xFF5A2320),
    onDangerContainer: Color(0xFFFFDAD6),
  );

  static ThemeData light() {
    final colorScheme = const ColorScheme.light(
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE6E6E6),
      onPrimaryContainer: Color(0xFF1D1D1D),
      secondary: Color(0xFF666666),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFF0F0F0),
      onSecondaryContainer: Color(0xFF1D1D1D),
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFFAFAFA),
      onSurface: Color(0xFF1D1D1D),
      surfaceContainerLowest: Color(0xFFF4F4F4),
      surfaceContainerLow: Color(0xFFFFFFFF),
      surfaceContainer: Color(0xFFF7F7F7),
      surfaceContainerHigh: Color(0xFFF0F0F0),
      surfaceContainerHighest: Color(0xFFE6E6E6),
      onSurfaceVariant: Color(0xFF666666),
      outline: Color(0xFF8A8A8A),
      outlineVariant: Color(0xFFDADADA),
    );
    return _buildTheme(colorScheme, _lightPalette);
  }

  static ThemeData dark() {
    final colorScheme = const ColorScheme.dark(
      primary: Color(0xFFE8E8E8),
      onPrimary: Color(0xFF1D1D1D),
      primaryContainer: Color(0xFF3A3A3A),
      onPrimaryContainer: Color(0xFFF1F1F1),
      secondary: Color(0xFFC7C7C7),
      onSecondary: Color(0xFF1D1D1D),
      secondaryContainer: Color(0xFF303030),
      onSecondaryContainer: Color(0xFFEDEDED),
      error: Color(0xFFFFB4AB),
      onError: Color(0xFF690005),
      errorContainer: Color(0xFF93000A),
      onErrorContainer: Color(0xFFFFDAD6),
      surface: Color(0xFF121212),
      onSurface: Color(0xFFEDEDED),
      surfaceContainerLowest: Color(0xFF0C0C0C),
      surfaceContainerLow: Color(0xFF1A1A1A),
      surfaceContainer: Color(0xFF202020),
      surfaceContainerHigh: Color(0xFF2A2A2A),
      surfaceContainerHighest: Color(0xFF363636),
      onSurfaceVariant: Color(0xFFC7C7C7),
      outline: Color(0xFF8E8E8E),
      outlineVariant: Color(0xFF444444),
    );
    return _buildTheme(colorScheme, _darkPalette);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme, AppPalette palette) {
    final baseTheme = ThemeData(colorScheme: colorScheme, useMaterial3: true);
    final textTheme = _applyFontFallbacks(baseTheme.textTheme);
    final primaryTextTheme = _applyFontFallbacks(baseTheme.primaryTextTheme);

    final radius = AppRadii.mdRadius;

    return ThemeData(
      colorScheme: colorScheme,
      extensions: [palette],
      useMaterial3: true,
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
      scaffoldBackgroundColor: palette.pageBackground,
      cupertinoOverrideTheme: CupertinoThemeData(
        textTheme: CupertinoTextThemeData(
          textStyle: _cupertinoTextStyle(colorScheme.onSurface),
          navTitleTextStyle: _cupertinoTextStyle(
            colorScheme.onSurface,
            fontSize: 17,
            fontWeight: FontWeight.w600,
          ),
          navLargeTitleTextStyle: _cupertinoTextStyle(
            colorScheme.onSurface,
            fontSize: 34,
            fontWeight: FontWeight.w700,
          ),
          navActionTextStyle: _cupertinoTextStyle(
            colorScheme.primary,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
          actionTextStyle: _cupertinoTextStyle(
            colorScheme.primary,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
          tabLabelTextStyle: _cupertinoTextStyle(
            colorScheme.onSurface,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: palette.pageBackground,
        foregroundColor: palette.textPrimary,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(color: palette.border),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.panelBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.accent, width: 1.4),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
        color: palette.panelBackground,
        margin: EdgeInsets.zero,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(palette.panelBackground),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStatePropertyAll(BorderSide(color: palette.border)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radius),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(color: palette.textPrimary),
        ),
        hintStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(color: palette.textMuted),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          foregroundColor: palette.textPrimary,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: palette.border),
          foregroundColor: palette.textPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: palette.border),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.border),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accentContainer,
        foregroundColor: palette.onAccentContainer,
      ),
    );
  }

  static List<String> get _fontFamilyFallback {
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
        return const [
          'Microsoft YaHei UI',
          'Microsoft YaHei',
          'Segoe UI Variable',
          'Segoe UI',
          'Arial Unicode MS',
        ];
      case TargetPlatform.android:
        return const [
          'Noto Sans CJK SC',
          'Noto Sans SC',
          'Roboto',
          'Droid Sans Fallback',
        ];
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return const [
          'PingFang SC',
          'SF Pro Text',
          'Helvetica Neue',
          'Arial Unicode MS',
        ];
      case TargetPlatform.linux:
        return const [
          'Noto Sans CJK SC',
          'Noto Sans SC',
          'WenQuanYi Micro Hei',
          'DejaVu Sans',
        ];
      case TargetPlatform.fuchsia:
        return const ['Noto Sans CJK SC', 'Noto Sans SC', 'sans-serif'];
    }
  }

  static TextTheme _applyFontFallbacks(TextTheme textTheme) {
    return TextTheme(
      displayLarge: _mergeFontFallback(textTheme.displayLarge),
      displayMedium: _mergeFontFallback(textTheme.displayMedium),
      displaySmall: _mergeFontFallback(textTheme.displaySmall),
      headlineLarge: _mergeFontFallback(textTheme.headlineLarge),
      headlineMedium: _mergeFontFallback(textTheme.headlineMedium),
      headlineSmall: _mergeFontFallback(textTheme.headlineSmall),
      titleLarge: _mergeFontFallback(textTheme.titleLarge),
      titleMedium: _mergeFontFallback(textTheme.titleMedium),
      titleSmall: _mergeFontFallback(textTheme.titleSmall),
      bodyLarge: _mergeFontFallback(textTheme.bodyLarge),
      bodyMedium: _mergeFontFallback(textTheme.bodyMedium),
      bodySmall: _mergeFontFallback(textTheme.bodySmall),
      labelLarge: _mergeFontFallback(textTheme.labelLarge),
      labelMedium: _mergeFontFallback(textTheme.labelMedium),
      labelSmall: _mergeFontFallback(textTheme.labelSmall),
    );
  }

  static TextStyle? _mergeFontFallback(TextStyle? style) {
    if (style == null) return null;
    return style.copyWith(
      fontFamilyFallback: _fontFamilyFallback,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }

  static TextStyle _cupertinoTextStyle(
    Color color, {
    double? fontSize,
    FontWeight? fontWeight,
  }) {
    return TextStyle(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontFamilyFallback: _fontFamilyFallback,
      leadingDistribution: TextLeadingDistribution.even,
    );
  }
}
