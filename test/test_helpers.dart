import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/settings/app_settings_controller.dart';
import 'package:bitkit/app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> createMockPrefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

Future<void> pumpTestApp(
  WidgetTester tester, {
  required Widget child,
  Map<String, Object> prefs = const {},
  Locale? locale,
  Size surfaceSize = const Size(1280, 900),
}) async {
  final binding = tester.binding;
  await binding.setSurfaceSize(surfaceSize);
  final sharedPrefs = await createMockPrefs(prefs);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(sharedPrefs)],
      child: Consumer(
        builder: (context, ref, _) {
          final settings = ref.watch(appSettingsProvider);
          return MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: settings.themeMode,
            locale: locale ?? settings.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: child,
          );
        },
      ),
    ),
  );

  await tester.pumpAndSettle();
}
