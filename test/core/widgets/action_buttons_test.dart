import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CopyButton exposes shortcut label and handles empty content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: CopyButton(text: '')),
      ),
    );

    expect(find.byTooltip('Copy (Ctrl+C)'), findsOneWidget);

    await tester.tap(find.byTooltip('Copy (Ctrl+C)'));
    await tester.pump();

    expect(find.text('Nothing to copy.'), findsOneWidget);
  });
}
