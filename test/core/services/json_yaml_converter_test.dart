import 'package:bitkit/core/services/json_yaml_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const converter = JsonYamlConverter();

  group('JsonYamlConverter', () {
    test('converts JSON object to YAML', () {
      final result = converter.jsonToYaml('{"user":"neo","id":1}');

      expect(result, 'user: neo\n\nid: 1');
    });

    test('converts JSON array to YAML', () {
      final result = converter.jsonToYaml('["neo",1,true]');

      expect(result, '- neo\n- 1\n- true');
    });

    test('converts empty JSON object and array to YAML', () {
      expect(converter.jsonToYaml('{}'), '{}');
      expect(converter.jsonToYaml('[]'), '[]');
    });

    test('quotes YAML scalars when needed', () {
      final result = converter.jsonToYaml('{"value":" 1:2 "}');

      expect(result, 'value: " 1:2 "');
    });

    test('converts YAML to pretty JSON', () {
      final result = converter.yamlToJson('user: neo\nid: 1');

      expect(result, '{\n  "user": "neo",\n  "id": 1\n}');
    });

    test('throws for invalid JSON or YAML', () {
      expect(() => converter.jsonToYaml('{'), throwsFormatException);
      expect(() => converter.yamlToJson('a: [unterminated'), throwsA(anything));
    });
  });
}
