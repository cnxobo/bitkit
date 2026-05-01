import 'package:bitkit/app/settings/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../test_helpers.dart';

void main() {
  testWidgets('settings page shows saved theme and locale selections', (
    tester,
  ) async {
    await pumpTestApp(
      tester,
      child: const SettingsPage(),
      prefs: {'app.theme_mode': 'dark', 'app.locale_code': 'zh'},
      locale: const Locale('zh'),
    );

    expect(find.text('设置'), findsOneWidget);
    expect(find.text('深色'), findsOneWidget);
    expect(find.text('中文'), findsOneWidget);
  });

  testWidgets('settings page updates theme and locale selection', (
    tester,
  ) async {
    await pumpTestApp(tester, child: const SettingsPage());

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(find.text('Dark'), findsOneWidget);

    await tester.tap(find.text('Chinese'));
    await tester.pumpAndSettle();
    expect(find.text('设置'), findsOneWidget);
  });
}
