import 'package:bitkit/app/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../../test_helpers.dart';

void main() {
  testWidgets('home page defaults to all tools', (tester) async {
    await pumpTestApp(tester, child: const HomePage());

    expect(find.text('All tools'), findsWidgets);
    expect(find.text('JSON ↔ YAML'), findsOneWidget);
    expect(find.text('JWT Decoder'), findsOneWidget);

    final toolCard = tester.getSize(
      find.byKey(const Key('tool_card_json_yaml')),
    );
    expect(toolCard.width, closeTo(toolCard.height, 1));
    expect(toolCard.width, lessThanOrEqualTo(198));

    final cardCenter = tester.getCenter(
      find.byKey(const Key('tool_card_json_yaml')),
    );
    final contentCenter = tester.getCenter(
      find.byKey(const Key('tool_card_content_json_yaml')),
    );
    expect(contentCenter.dx, closeTo(cardCenter.dx, 1));
    expect(contentCenter.dy, closeTo(cardCenter.dy, 1));
  });

  testWidgets('home tool cards stay square on compact screens', (tester) async {
    await pumpTestApp(
      tester,
      child: const HomePage(),
      surfaceSize: const Size(390, 844),
    );

    expect(find.text('JSON ↔ YAML'), findsOneWidget);

    final toolCard = tester.getSize(
      find.byKey(const Key('tool_card_json_yaml')),
    );
    expect(toolCard.width, closeTo(toolCard.height, 1));
    expect(toolCard.width, lessThanOrEqualTo(180));
  });

  testWidgets('switching categories updates visible tools', (tester) async {
    await pumpTestApp(tester, child: const HomePage());

    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();

    expect(find.text('Markdown Preview'), findsOneWidget);
    expect(find.text('JSON ↔ YAML'), findsNothing);
  });

  testWidgets('search filters tools within categories', (tester) async {
    await pumpTestApp(tester, child: const HomePage());

    await tester.enterText(find.byType(SearchBar), 'json');
    await tester.pumpAndSettle();

    expect(find.text('JSON ↔ YAML'), findsOneWidget);
    expect(find.text('JSON Explorer'), findsOneWidget);
    expect(find.text('Date / Time'), findsNothing);
  });

  testWidgets('shows empty state when search has no matches', (tester) async {
    await pumpTestApp(tester, child: const HomePage());

    await tester.enterText(find.byType(SearchBar), 'no-such-tool');
    await tester.pumpAndSettle();

    expect(find.text('No matching tools in this category'), findsOneWidget);
  });

  testWidgets('category chips can return to all tools', (tester) async {
    await pumpTestApp(tester, child: const HomePage());

    await tester.tap(find.text('Text'));
    await tester.pumpAndSettle();
    expect(find.text('JSON ↔ YAML'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'All tools'));
    await tester.pumpAndSettle();
    expect(find.text('JSON ↔ YAML'), findsOneWidget);
  });

  testWidgets('shows recent tools from local preferences', (tester) async {
    await pumpTestApp(
      tester,
      child: const HomePage(),
      prefs: const {
        'home.recent_tools': <String>['jwt_decoder', 'json_formatter'],
      },
    );

    expect(find.text('Recent tools'), findsOneWidget);
    expect(find.text('JWT Decoder'), findsWidgets);
    expect(find.text('JSON Formatter'), findsWidgets);
  });
}
