import 'package:bitkit/main.dart';
import 'package:bitkit/app/home/clipboard_suggestion_controller.dart';
import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:bitkit/app/settings/app_settings_controller.dart';

void main() {
  testWidgets('startup checks clipboard once when suggestions are enabled', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final clipboardController = _CountingClipboardSuggestionController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => clipboardController,
          ),
        ],
        child: const BitKitApp(),
      ),
    );
    await tester.pump();

    expect(clipboardController.activationChecks, 1);
  });

  testWidgets('startup skips clipboard check when suggestions are disabled', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({
      'app.clipboard_suggestions_enabled': false,
    });
    final prefs = await SharedPreferences.getInstance();
    final clipboardController = _CountingClipboardSuggestionController();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => clipboardController,
          ),
        ],
        child: const BitKitApp(),
      ),
    );
    await tester.pump();

    expect(clipboardController.activationChecks, 0);
  });

  testWidgets('App shell renders side navigation and tools', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => _CountingClipboardSuggestionController(),
          ),
        ],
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

  testWidgets('Compact shell opens categories from the app bar drawer', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => _CountingClipboardSuggestionController(),
          ),
        ],
        child: const BitKitApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(ChoiceChip, 'Converters'), findsNothing);
    expect(find.byTooltip('Expand categories'), findsOneWidget);

    await tester.tap(find.byTooltip('Expand categories'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsOneWidget);
    expect(find.text('All tools'), findsWidgets);
    expect(find.text('Converters'), findsOneWidget);

    await tester.tap(find.text('Converters'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('Converters'), findsOneWidget);
    expect(find.text('JSON ↔ YAML'), findsOneWidget);
    expect(find.text('JWT Decoder'), findsNothing);
  });

  testWidgets('Compact shell drawer can switch categories from a tool route', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => _CountingClipboardSuggestionController(),
          ),
        ],
        child: const BitKitApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('JWT Decoder'));
    await tester.tap(find.text('JWT Decoder'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Expand categories'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();

    expect(find.byType(Drawer), findsNothing);
    expect(find.text('Text'), findsOneWidget);
    expect(find.text('Markdown Preview'), findsOneWidget);
    expect(find.text('JWT Decoder'), findsNothing);
  });

  testWidgets('App shell keeps navigation visible on tool routes', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => _CountingClipboardSuggestionController(),
          ),
        ],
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

  testWidgets('Global shortcuts open settings and focus search', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clipboardSuggestionProvider.overrideWith(
            (ref) => _CountingClipboardSuggestionController(),
          ),
        ],
        child: const BitKitApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.comma);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(find.text('Theme'), findsWidgets);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();

    expect(find.text('All tools'), findsWidgets);
    expect(find.text('Theme'), findsNothing);
  });
}

class _CountingClipboardSuggestionController
    extends ClipboardSuggestionController {
  _CountingClipboardSuggestionController()
    : super(const ClipboardToolSuggester());

  int activationChecks = 0;

  @override
  Future<void> handleWindowActivated() async {
    activationChecks += 1;
  }
}
