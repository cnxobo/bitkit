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

  testWidgets(
    'ToolBody uses shorter input and output panels on narrow screens',
    (tester) async {
      await _pumpToolBody(tester, const Size(600, 700));

      final inputSize = tester.getSize(
        find.byKey(const Key('tool_body_input_content')),
      );
      final outputSize = tester.getSize(
        find.byKey(const Key('tool_body_output_content')),
      );
      final outputTop =
          tester
              .getTopLeft(find.byKey(const Key('tool_body_output_content')))
              .dy;

      expect(inputSize.height, lessThan(260));
      expect(outputSize.height, lessThan(240));
      expect(inputSize.height, greaterThan(outputSize.height));
      expect(outputTop, lessThan(360));
    },
  );

  testWidgets('ToolPanel toolbar scrolls horizontally on narrow screens', (
    tester,
  ) async {
    await _pumpToolBody(tester, const Size(320, 700), withToolbar: true);

    expect(find.byKey(const Key('tool_panel_compact_toolbar')), findsWidgets);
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

Future<void> _pumpToolBody(
  WidgetTester tester,
  Size size, {
  bool withToolbar = false,
}) async {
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
          input: InputPanel(
            label: 'Input',
            value: 'hello',
            onChanged: (_) {},
            toolbar: withToolbar ? _WideToolbar() : null,
          ),
          output: OutputPanel(
            label: 'Output',
            value: List.generate(80, (index) => 'line $index').join('\n'),
            toolbar: withToolbar ? _WideToolbar() : null,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _WideToolbar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        6,
        (index) => IconButton(
          icon: Icon(index.isEven ? Icons.copy : Icons.share),
          onPressed: () {},
        ),
      ),
    );
  }
}
