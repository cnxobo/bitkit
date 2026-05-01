import 'dart:convert';

class JsonFormatterService {
  const JsonFormatterService();

  String format(String input, {int indent = 2}) {
    final decoded = jsonDecode(input);
    return JsonEncoder.withIndent(' ' * indent).convert(decoded);
  }

  String minify(String input) => jsonEncode(jsonDecode(input));
}
