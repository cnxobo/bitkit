import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';

class AppTheme {
  static const _seedColor = Color(0xFF0067C0);

  static ThemeData light() {
    final colorScheme = const ColorScheme.light(
      primary: _seedColor,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFD8EAFF),
      onPrimaryContainer: Color(0xFF00365F),
      secondary: Color(0xFF5F5D64),
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE9E6EE),
      onSecondaryContainer: Color(0xFF1F1B24),
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      errorContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      surface: Color(0xFFFCF9F8),
      onSurface: Color(0xFF1B1B1F),
      surfaceContainerLowest: Color(0xFFF8EFEB),
      surfaceContainerLow: Color(0xFFFFFFFF),
      surfaceContainer: Color(0xFFFAF7F6),
      surfaceContainerHigh: Color(0xFFF3F0EF),
      surfaceContainerHighest: Color(0xFFECE8E7),
      onSurfaceVariant: Color(0xFF5F5B5B),
      outline: Color(0xFF8B8787),
      outlineVariant: Color(0xFFE5E0DF),
    );
    return _buildTheme(colorScheme);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: Brightness.dark,
    );
    return _buildTheme(colorScheme);
  }

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final baseTheme = ThemeData(colorScheme: colorScheme, useMaterial3: true);
    final textTheme = _applyFontFallbacks(baseTheme.textTheme);
    final primaryTextTheme = _applyFontFallbacks(baseTheme.primaryTextTheme);

    final radius = AppRadii.mdRadius;

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      textTheme: textTheme,
      primaryTextTheme: primaryTextTheme,
      scaffoldBackgroundColor: colorScheme.surface,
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
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
      ),
      dividerTheme: DividerThemeData(color: colorScheme.outlineVariant),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: colorScheme.primary, width: 1.4),
        ),
      ),
      cardTheme: CardTheme(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        color: colorScheme.surfaceContainerLow,
        margin: EdgeInsets.zero,
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(
          colorScheme.surfaceContainerLow,
        ),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        side: WidgetStatePropertyAll(
          BorderSide(color: colorScheme.outlineVariant),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: radius),
        ),
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: 12),
        ),
        textStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
        ),
        hintStyle: WidgetStatePropertyAll(
          textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          foregroundColor: colorScheme.onSurface,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: radius),
          side: BorderSide(color: colorScheme.outlineVariant),
          foregroundColor: colorScheme.onSurface,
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
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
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
