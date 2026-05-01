import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/features/formatters/json_explorer/json_explorer_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('starts on the JSON input guide', (tester) async {
    await _pumpExplorer(tester, const JsonExplorerPage());

    expect(find.text('Start with JSON'), findsOneWidget);
    expect(find.text('JSON Explorer'), findsOneWidget);
    expect(find.text('Browse'), findsNothing);
  });

  testWidgets('parses input and enters Finder-style exploration', (
    tester,
  ) async {
    await _pumpExplorer(tester, const JsonExplorerPage());

    await tester.enterText(
      find.byType(EditableText).first,
      '{"payload":"{\\"name\\":\\"Ada\\"}","image":"https://example.com/a.png"}',
    );
    await tester.tap(find.text('Parse'));
    await tester.pump();

    expect(find.text('payload'), findsOneWidget);
    expect(find.text('Change JSON'), findsOneWidget);
    expect(_visibleHorizontalScrollbarFinder(), findsOneWidget);

    await tester.tap(find.text('payload'));
    await tester.pump();

    expect(find.text('Expand JSON string'), findsOneWidget);
    await tester.tap(find.text('Expand JSON string'));
    await tester.pump();

    expect(find.text('Parsed string'), findsOneWidget);
    expect(find.text('name'), findsOneWidget);
  });

  testWidgets('prefill enters exploration and change JSON returns to input', (
    tester,
  ) async {
    await _pumpExplorer(
      tester,
      const JsonExplorerPage(
        initialInput: '{"image":"https://example.com/a.png"}',
      ),
    );

    expect(find.text('image'), findsOneWidget);

    await tester.tap(find.text('Change JSON'));
    await tester.pump();

    expect(find.text('Start with JSON'), findsOneWidget);
    expect(find.textContaining('https://example.com/a.png'), findsOneWidget);
  });

  testWidgets('auto-loads image preview after selecting image URL', (
    tester,
  ) async {
    await _pumpExplorer(
      tester,
      const JsonExplorerPage(
        initialInput: '{"image":"https://example.com/a.png"}',
      ),
    );

    await tester.tap(find.text('image'));
    await tester.pump();

    expect(find.text('Open URL'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Preview image'), findsNothing);
  });
}

Finder _visibleHorizontalScrollbarFinder() {
  return find.byWidgetPredicate((widget) {
    return widget is Scrollbar &&
        widget.thumbVisibility == true &&
        widget.trackVisibility == true &&
        widget.scrollbarOrientation == ScrollbarOrientation.bottom;
  });
}

Future<void> _pumpExplorer(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(1400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
  await tester.pump();
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pump();
}
