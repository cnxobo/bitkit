import 'package:bitkit/core/services/code_string_extractor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const extractor = CodeStringExtractor();

  group('CodeStringExtractor', () {
    test('extracts concatenated JSON strings', () {
      const input = '"{\\"user\\":" + "\\"neo\\",\\"id\\":1}"';

      final result = extractor.extract(input);

      expect(result.text, '{"user":"neo","id":1}');
      expect(result.segmentCount, 2);
      expect(result.kind, ExtractedContentKind.json);
      expect(result.usedQuotedExtraction, isTrue);
    });

    test('extracts SQL from concatenated code fragments', () {
      const input = '"SELECT * " + "FROM users " + "WHERE id = 1"';

      final result = extractor.extract(input);

      expect(result.text, 'SELECT * FROM users WHERE id = 1');
      expect(result.segmentCount, 3);
      expect(result.kind, ExtractedContentKind.sql);
    });

    test('supports raw strings', () {
      const input = r'r"{\"path\":\"C:\\temp\\demo\"}"';

      final result = extractor.extract(input);

      expect(result.text, r'{\"path\":\"C:\\temp\\demo\"}');
      expect(result.segmentCount, 1);
      expect(result.kind, ExtractedContentKind.text);
    });

    test('supports C# verbatim strings', () {
      const input = '@"SELECT * FROM ""users"" WHERE name = ""Neo"""';

      final result = extractor.extract(input);

      expect(result.text, 'SELECT * FROM "users" WHERE name = "Neo"');
      expect(result.kind, ExtractedContentKind.sql);
    });

    test('supports triple quoted strings', () {
      const input = '"""{"items":[1,2,3]}"""';

      final result = extractor.extract(input);

      expect(result.text, '{"items":[1,2,3]}');
      expect(result.kind, ExtractedContentKind.json);
    });

    test('falls back to raw text when no quoted strings are found', () {
      const input = 'SELECT * FROM users';

      final result = extractor.extract(input);

      expect(result.text, 'SELECT * FROM users');
      expect(result.segmentCount, 0);
      expect(result.usedQuotedExtraction, isFalse);
      expect(result.kind, ExtractedContentKind.sql);
    });
  });
}
