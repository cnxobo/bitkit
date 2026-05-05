import 'dart:convert';

class JsonFormatterService {
  const JsonFormatterService();

  String format(String input, {int indent = 2, bool sortKeys = false}) {
    final decoded = jsonDecode(input);
    return JsonEncoder.withIndent(
      ' ' * indent,
    ).convert(sortKeys ? _sortJson(decoded) : decoded);
  }

  String minify(String input, {bool sortKeys = false}) {
    final decoded = jsonDecode(input);
    return jsonEncode(sortKeys ? _sortJson(decoded) : decoded);
  }

  Object? _sortJson(Object? value) {
    if (value is Map) {
      final sortedKeys =
          value.keys.map((key) => key.toString()).toList()..sort();
      return {for (final key in sortedKeys) key: _sortJson(value[key])};
    }
    if (value is List) {
      return value.map(_sortJson).toList();
    }
    return value;
  }
}
