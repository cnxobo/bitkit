import 'package:bitkit/core/services/json_formatter_service.dart';
import 'package:bitkit/core/services/sql_formatter_service.dart';
import 'package:bitkit/core/services/xml_formatter_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('JsonFormatterService', () {
    const formatter = JsonFormatterService();

    test('formats and minifies JSON', () {
      expect(
        formatter.format('{"a":1,"b":[2]}'),
        '{\n  "a": 1,\n  "b": [\n    2\n  ]\n}',
      );
      expect(formatter.format('{"a":1}', indent: 4), '{\n    "a": 1\n}');
      expect(formatter.minify('{\n  "a": 1\n}'), '{"a":1}');
    });

    test('sorts JSON object keys recursively', () {
      expect(
        formatter.format('{"b":2,"a":{"d":4,"c":3}}', sortKeys: true),
        '{\n  "a": {\n    "c": 3,\n    "d": 4\n  },\n  "b": 2\n}',
      );
    });

    test('throws for invalid JSON', () {
      expect(() => formatter.format('{'), throwsFormatException);
    });
  });

  group('XmlFormatterService', () {
    const formatter = XmlFormatterService();

    test('formats and minifies XML', () {
      expect(
        formatter.format('<root><item id="1">x</item></root>'),
        contains('\n  <item'),
      );
      expect(
        formatter.format('<root><item id="1">x</item></root>', indent: 4),
        contains('\n    <item'),
      );
      expect(
        formatter.minify('<root><item>x</item></root>'),
        '<root><item>x</item></root>',
      );
    });

    test('throws for invalid XML', () {
      expect(() => formatter.format('<root>'), throwsA(anything));
    });
  });

  group('SqlFormatterService', () {
    const formatter = SqlFormatterService();

    test('formats SQL keywords and clauses', () {
      expect(
        formatter.format('select id,name from users where id = 1'),
        '  SELECT id,\n  name\nFROM users\nWHERE id = 1',
      );
    });

    test('preserves string literals', () {
      expect(
        formatter.format("select 'from' from users"),
        "  SELECT 'from'\nFROM users",
      );
    });
  });
}
