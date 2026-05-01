import 'package:bitkit/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bitkit/app/settings/app_settings_controller.dart';

void main() {
  testWidgets('App shell renders DevToys navigation and tools', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const BitKitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('All tools'), findsWidgets);
    expect(find.byTooltip('Collapse categories'), findsOneWidget);
    expect(find.text('Converters'), findsOneWidget);
    expect(find.text('JSON ↔ YAML'), findsOneWidget);

    await tester.tap(find.byTooltip('Collapse categories'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Expand categories'), findsOneWidget);
  });

  testWidgets('App shell keeps navigation visible on tool routes', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const BitKitApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Encoders / Decoders'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('JWT Decoder'));
    await tester.tap(find.text('JWT Decoder'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Collapse categories'), findsOneWidget);
    expect(find.text('Encoders / Decoders'), findsWidgets);
    expect(find.text('JWT Decoder'), findsWidgets);
  });
}
