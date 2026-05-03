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

    test('does not misclassify short random text as base64', () {
      const text = 'YWJjZA==';

      final match = suggester.analyze(text);

      expect(match.type, ClipboardMatchType.none);
    });
  });
}
