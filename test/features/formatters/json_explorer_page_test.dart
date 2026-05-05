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

  testWidgets('defers formatted output for large root values', (tester) async {
    final input =
        '{${List.generate(60, (index) => '"key$index":$index').join(',')}}';

    await _pumpExplorer(tester, JsonExplorerPage(initialInput: input));

    expect(find.text('Show formatted value'), findsOneWidget);
    expect(
      find.textContaining('Formatted output is deferred for large values.'),
      findsOneWidget,
    );
  });

  testWidgets('shows timestamp details for epoch numbers', (tester) async {
    await _pumpExplorer(
      tester,
      const JsonExplorerPage(initialInput: '{"ts":1749456432000}'),
    );

    await tester.tap(find.text('ts'));
    await tester.pump();

    expect(find.text('Raw value'), findsOneWidget);
    expect(find.text('1749456432000'), findsWidgets);
    expect(find.text('UTC time'), findsOneWidget);
    expect(find.text('Local time'), findsOneWidget);
  });

  testWidgets('breadcrumbs navigate back to shallower columns', (tester) async {
    await _pumpExplorer(
      tester,
      const JsonExplorerPage(
        initialInput: '{"user":{"profile":{"name":"Ada"}}}',
      ),
    );

    await tester.tap(find.text('user'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('profile'));
    await tester.pumpAndSettle();

    expect(find.text('profile'), findsWidgets);

    await tester.tap(find.text(r'$').first);
    await tester.pumpAndSettle();

    expect(find.text('profile'), findsNothing);
  });

  testWidgets('double-taps JSON string nodes to expand them', (tester) async {
    await _pumpExplorer(
      tester,
      const JsonExplorerPage(
        initialInput: '{"payload":"{\\"name\\":\\"Ada\\"}"}',
      ),
    );

    final payloadCenter = tester.getCenter(find.text('payload'));
    await tester.tapAt(payloadCenter);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(payloadCenter);
    await tester.pumpAndSettle();

    expect(find.text('Parsed string'), findsOneWidget);
    expect(find.text('name'), findsOneWidget);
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
