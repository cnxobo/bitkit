import 'package:bitkit/app/settings/app_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('defaults to system theme and null locale', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    expect(controller.themeMode, ThemeMode.system);
    expect(controller.locale, isNull);
  });

  test('loads saved theme and locale from preferences', () async {
    SharedPreferences.setMockInitialValues({
      'app.theme_mode': 'dark',
      'app.locale_code': 'zh',
    });
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    expect(controller.themeMode, ThemeMode.dark);
    expect(controller.locale?.languageCode, 'zh');
  });

  test('persists theme changes', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    await controller.setThemeMode(ThemeMode.light);

    expect(controller.themeMode, ThemeMode.light);
    expect(prefs.getString('app.theme_mode'), 'light');
  });

  test('persists locale changes and clears system locale', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = AppSettingsController(prefs);

    await controller.setLocale(const Locale('en'));
    expect(controller.locale?.languageCode, 'en');
    expect(prefs.getString('app.locale_code'), 'en');

    await controller.setLocale(null);
    expect(controller.locale, isNull);
    expect(prefs.getString('app.locale_code'), isNull);
  });
}
