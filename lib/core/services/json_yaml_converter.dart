import 'dart:convert';

import 'package:yaml/yaml.dart';

class JsonYamlConverter {
  const JsonYamlConverter();

  String jsonToYaml(String input) {
    final decoded = jsonDecode(input);
    return _toYaml(decoded).trimRight();
  }

  String yamlToJson(String input) {
    final yaml = loadYaml(input);
    final dartObject = _yamlNodeToDart(yaml);
    return const JsonEncoder.withIndent('  ').convert(dartObject);
  }

  String _toYaml(dynamic value, [int indent = 0]) {
    final buffer = StringBuffer();
    final prefix = '  ' * indent;

    if (value is Map) {
      if (value.isEmpty) {
        buffer.writeln('{}');
      } else {
        var first = true;
        for (final entry in value.entries) {
          if (!first) buffer.writeln();
          first = false;
          final entryValue = entry.value;
          if (entryValue is Map ||
              (entryValue is List && entryValue.isNotEmpty)) {
            buffer.writeln('$prefix${entry.key}:');
            buffer.write(_toYaml(entryValue, indent + 1));
          } else {
            buffer.writeln('$prefix${entry.key}: ${_scalarValue(entryValue)}');
          }
        }
      }
    } else if (value is List) {
      if (value.isEmpty) {
        buffer.writeln('[]');
      } else {
        for (final item in value) {
          if (item is Map || item is List) {
            buffer.writeln('$prefix-');
            buffer.write(_toYaml(item, indent + 1));
          } else {
            buffer.writeln('$prefix- ${_scalarValue(item)}');
          }
        }
      }
    } else {
      buffer.writeln('$prefix${_scalarValue(value)}');
    }

    return buffer.toString();
  }

  String _scalarValue(dynamic value) {
    if (value == null) return 'null';
    if (value is bool || value is num) return value.toString();
    if (value is String) {
      final needsQuoting =
          value.isEmpty ||
          value.trim() != value ||
          value.contains(RegExp(r'[:#\n\r{}[\],&*?|>!%@`"]')) ||
          RegExp(
            r'^(null|true|false|~)$',
            caseSensitive: false,
          ).hasMatch(value) ||
          num.tryParse(value) != null;
      if (!needsQuoting) return value;
      final escaped = value
          .replaceAll('\\', '\\\\')
          .replaceAll('"', '\\"')
          .replaceAll('\n', r'\n')
          .replaceAll('\r', r'\r')
          .replaceAll('\t', r'\t');
      return '"$escaped"';
    }
    return value.toString();
  }

  dynamic _yamlNodeToDart(dynamic node) {
    if (node is YamlMap) {
      final map = <String, dynamic>{};
      for (final entry in node.entries) {
        map[entry.key.toString()] = _yamlNodeToDart(entry.value);
      }
      return map;
    }
    if (node is YamlList) {
      return node.nodes.map(_yamlNodeToDart).toList();
    }
    if (node is YamlScalar) {
      return node.value;
    }
    return node;
  }
}
