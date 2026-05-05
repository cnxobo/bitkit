import 'dart:convert';

import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const suggester = ClipboardToolSuggester();

  group('ClipboardToolSuggester', () {
    test('auto-opens JWT decoder for JWT content', () {
      const jwt =
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.'
          'eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6Ik5lbyIsImlhdCI6MTUxNjIzOTAyMn0.'
          'SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';

      final match = suggester.analyze(jwt);

      expect(match.type, ClipboardMatchType.autoOpen);
      expect(match.primaryToolId, 'jwt_decoder');
      expect(match.reason, ClipboardMatchReason.jwt);
    });

    test('suggests JSON formatter for JSON content', () {
      const json = '{"user":"neo","id":1}';

      final match = suggester.analyze(json);

      expect(match.type, ClipboardMatchType.suggest);
      expect(match.primaryToolId, 'json_explorer');
      expect(
        match.alternativeToolIds,
        containsAll(['json_formatter', 'json_yaml', 'json_path']),
      );
      expect(match.reason, ClipboardMatchReason.json);
    });

    test('suggests JSON/YAML converter for YAML map content', () {
      const yaml = 'user: neo\nid: 1';

      final match = suggester.analyze(yaml);

      expect(match.type, ClipboardMatchType.suggest);
      expect(match.primaryToolId, 'json_yaml');
      expect(match.reason, ClipboardMatchReason.yaml);
    });

    test('suggests JSON/YAML converter for YAML list content', () {
      const yaml = 'users:\n  - neo\n  - trinity';

      final match = suggester.analyze(yaml);

      expect(match.type, ClipboardMatchType.suggest);
      expect(match.primaryToolId, 'json_yaml');
      expect(match.reason, ClipboardMatchReason.yaml);
    });

    test('auto-opens SVG preview for raw SVG source', () {
      const svg =
          '<svg xmlns="http://www.w3.org/2000/svg"><circle r="4"/></svg>';

      final match = suggester.analyze(svg);

      expect(match.type, ClipboardMatchType.autoOpen);
      expect(match.primaryToolId, 'svg_preview');
      expect(match.reason, ClipboardMatchReason.svg);
    });

    test('auto-opens SVG preview before binary Base64 for SVG data URL', () {
      final encoded = base64Encode(
        utf8.encode('<svg xmlns="http://www.w3.org/2000/svg" />'),
      );

      final match = suggester.analyze('data:image/svg+xml;base64,$encoded');

      expect(match.type, ClipboardMatchType.autoOpen);
      expect(match.primaryToolId, 'svg_preview');
      expect(match.reason, ClipboardMatchReason.svg);
    });

    test('keeps ordinary XML on XML formatter', () {
      const xml = '<root><child>value</child></root>';

      final match = suggester.analyze(xml);

      expect(match.type, ClipboardMatchType.suggest);
      expect(match.primaryToolId, 'xml_formatter');
      expect(match.reason, ClipboardMatchReason.xml);
    });

    test('does not misclassify documentation with URL as YAML', () {
      const text =
          'Claude Code - Zhipu AI docs\n'
          'https://docs.bigmodel.cn/cn/coding-plan/tool/claude\n'
          'apikey 11b3d20a0c22421aa01d6afadf87654f.example';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.none);
    });

    test('does not misclassify colon-heavy prose as YAML', () {
      const text =
          'Release notes:\n'
          'Please check the staging environment before deploy.\n'
          'Owner: platform team';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.none);
    });

    test('suggests code string builder for ordinary multiline text', () {
      const text =
          'First line of a message\n'
          'Second line keeps indentation\n'
          'Third line is enough signal';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.suggest);
      expect(match.primaryToolId, 'code_string_builder');
      expect(match.reason, ClipboardMatchReason.multilineText);
    });

    test('suggests code extractor for escaped code strings', () {
      const code = '"SELECT * " + "FROM users " + "WHERE id = 1"';

      final match = suggester.analyze(code);

      expect(match.type, ClipboardMatchType.suggest);
      expect(match.primaryToolId, 'code_extractor');
      expect(match.alternativeToolIds, contains('sql_formatter'));
      expect(match.reason, ClipboardMatchReason.codeString);
    });

    test('ignores low-signal plain text', () {
      const text = 'hello team lets sync tomorrow';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.none);
      expect(match.primaryToolId, isNull);
    });

    test('auto-opens Base64 encoder for unicode text content', () {
      const text =
          '5L2g5b6I6L+R77yM5Lmf5b6I6L+c77yM5Zyo6ISR5rW36YeM77yM5Lmf5Zyo5b+D6YeM77yM5ZSv54us5LiN5Zyo5oiR6Lqr6L6544CC';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.autoOpen);
      expect(match.primaryToolId, 'base64_encoder');
      expect(match.reason, ClipboardMatchReason.base64);
    });

    test('auto-opens binary Base64 tool for image data URL', () {
      const text =
          'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.autoOpen);
      expect(match.primaryToolId, 'binary_base64');
      expect(match.reason, ClipboardMatchReason.binaryBase64);
    });

    test('auto-opens binary Base64 tool for image Base64 content', () {
      const text =
          'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.autoOpen);
      expect(match.primaryToolId, 'binary_base64');
      expect(match.reason, ClipboardMatchReason.binaryBase64);
    });

    test('does not misclassify short random text as base64', () {
      const text = 'YWJjZA==';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.none);
    });
  });
}
