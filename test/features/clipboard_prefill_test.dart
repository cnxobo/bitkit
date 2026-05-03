import 'package:bitkit/features/color/color_picker/color_picker_page.dart';
import 'package:bitkit/features/converters/code_string_extractor/code_string_extractor_page.dart';
import 'package:bitkit/features/converters/date_time/date_time_page.dart';
import 'package:bitkit/features/converters/json_yaml/json_yaml_page.dart';
import 'package:bitkit/features/encoders/base64_encoder/base64_encoder_page.dart';
import 'package:bitkit/features/encoders/url_encoder/url_encoder_page.dart';
import 'package:bitkit/features/formatters/xml_formatter/xml_formatter_page.dart';
import 'package:bitkit/features/text/markdown_preview/markdown_preview_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_helpers.dart';

void main() {
  testWidgets('Base64 prefill decodes immediately', (tester) async {
    await pumpTestApp(
      tester,
      child: const Base64EncoderPage(
        initialInput:
            '5L2g5b6I6L+R77yM5Lmf5b6I6L+c77yM5Zyo6ISR5rW36YeM77yM5Lmf5Zyo5b+D6YeM77yM5ZSv54us5LiN5Zyo5oiR6Lqr6L6544CC',
        initialDecode: true,
      ),
    );

    expect(find.text('你很近，也很远，在脑海里，也在心里，唯独不在我身边。'), findsOneWidget);
  });

  testWidgets('URL prefill encodes immediately', (tester) async {
    await pumpTestApp(
      tester,
      child: const UrlEncoderPage(initialInput: 'https://xobo.org/a?x=1'),
    );

    expect(find.text('https%3A%2F%2Fxobo.org%2Fa%3Fx%3D1'), findsOneWidget);
  });

  testWidgets('YAML prefill converts to JSON immediately', (tester) async {
    await pumpTestApp(
      tester,
      child: const JsonYamlPage(
        initialInput: 'name: Neo',
        initialYamlToJson: true,
      ),
    );

    expect(find.textContaining('"name": "Neo"'), findsOneWidget);
  });

  testWidgets('XML prefill formats immediately', (tester) async {
    await pumpTestApp(
      tester,
      child: const XmlFormatterPage(
        initialInput: '<root><child>v</child></root>',
      ),
    );

    expect(find.textContaining('<child>v</child>'), findsOneWidget);
  });

  testWidgets('Date/time prefill converts immediately', (tester) async {
    await pumpTestApp(
      tester,
      child: const DateTimePage(initialInput: '1700000000'),
    );

    expect(find.text('1700000000.0'), findsOneWidget);
  });

  testWidgets('Color prefill updates the picker value', (tester) async {
    await pumpTestApp(
      tester,
      child: const ColorPickerPage(initialInput: '#ff0000'),
    );

    expect(find.text('#FF0000'), findsWidgets);
  });

  testWidgets('Markdown prefill replaces the sample', (tester) async {
    await pumpTestApp(
      tester,
      child: const MarkdownPreviewPage(initialInput: '# Clipboard title'),
    );

    expect(find.text('Clipboard title'), findsWidgets);
  });

  testWidgets('Code string prefill extracts immediately', (tester) async {
    await pumpTestApp(
      tester,
      child: const CodeStringExtractorPage(
        initialInput: '"SELECT * " + "FROM users"',
      ),
    );

    expect(find.text('SELECT * FROM users'), findsOneWidget);
  });
}
