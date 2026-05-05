import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ToolScaffold moves actions below the title on narrow screens', (
    tester,
  ) async {
    await _pumpToolScaffold(tester, const Size(390, 700));

    final titleBottom = tester.getBottomLeft(find.text('Base64 编码 / 解码')).dy;
    final actionsTop =
        tester
            .getTopLeft(find.byKey(const Key('tool_scaffold_compact_actions')))
            .dy;

    expect(actionsTop, greaterThan(titleBottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('ToolScaffold keeps actions in the title row on wide screens', (
    tester,
  ) async {
    await _pumpToolScaffold(tester, const Size(1000, 700));

    expect(
      find.byKey(const Key('tool_scaffold_compact_actions')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}

Future<void> _pumpToolScaffold(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: ToolScaffold(
        title: 'Base64 编码 / 解码',
        icon: Icons.lock_outline,
        actions: [
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'standard', label: Text('Standard')),
              ButtonSegment(value: 'urlSafe', label: Text('URL-safe')),
            ],
            selected: const {'standard'},
          ),
        ],
        body: const Placeholder(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
