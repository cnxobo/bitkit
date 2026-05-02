import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ToolBody keeps input and output content at equal height', (
    tester,
  ) async {
    await _pumpToolBody(tester, const Size(1200, 500));

    final inputSize = tester.getSize(
      find.byKey(const Key('tool_body_input_content')),
    );
    final outputSize = tester.getSize(
      find.byKey(const Key('tool_body_output_content')),
    );

    expect(inputSize.height, outputSize.height);
  });

  testWidgets('ToolBody content grows with taller windows', (tester) async {
    await _pumpToolBody(tester, const Size(1200, 500));
    final defaultHeight =
        tester.getSize(find.byKey(const Key('tool_body_input_content'))).height;

    await _pumpToolBody(tester, const Size(1200, 700));
    final tallerHeight =
        tester.getSize(find.byKey(const Key('tool_body_input_content'))).height;

    expect(tallerHeight, greaterThan(defaultHeight));
  });

  testWidgets('ToolBody stacks panels on narrow screens without overflow', (
    tester,
  ) async {
    await _pumpToolBody(tester, const Size(600, 700));

    final inputTop =
        tester.getTopLeft(find.byKey(const Key('tool_body_input_content'))).dy;
    final outputTop =
        tester.getTopLeft(find.byKey(const Key('tool_body_output_content'))).dy;

    expect(outputTop, greaterThan(inputTop));
    expect(tester.takeException(), isNull);
  });

  testWidgets('OutputPanel keeps long content inside a stable scrollable box', (
    tester,
  ) async {
    await _pumpToolBody(tester, const Size(1200, 500));

    final outputFinder = find.byKey(const Key('tool_body_output_content'));
    final before = tester.getSize(outputFinder);

    expect(
      find.descendant(
        of: outputFinder,
        matching: find.byType(SingleChildScrollView),
      ),
      findsOneWidget,
    );

    await tester.drag(
      find.descendant(
        of: outputFinder,
        matching: find.byType(SingleChildScrollView),
      ),
      const Offset(0, -120),
    );
    await tester.pump();

    expect(tester.getSize(outputFinder), before);
  });

  testWidgets('Input and output panels show stable text status', (
    tester,
  ) async {
    await _pumpToolBody(tester, const Size(1200, 500));

    expect(find.text('5 chars · 1 lines'), findsOneWidget);
    expect(find.text('629 chars · 80 lines'), findsOneWidget);
  });
}

Future<void> _pumpToolBody(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: ToolBody(
          input: InputPanel(label: 'Input', value: 'hello', onChanged: (_) {}),
          output: OutputPanel(
            label: 'Output',
            value: List.generate(80, (index) => 'line $index').join('\n'),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
