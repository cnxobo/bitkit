import 'dart:convert';

class HtmlEntityCodecService {
  const HtmlEntityCodecService();

  static const Map<String, String> _htmlEntities = {
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&quot;': '"',
    '&#39;': "'",
    '&apos;': "'",
    '&nbsp;': ' ',
  };

  String encode(String input) =>
      HtmlEscape(HtmlEscapeMode.element).convert(input);

  String decode(String input) {
    var result = input;
    for (final entry in _htmlEntities.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    result = result.replaceAllMapped(
      RegExp(r'&#(\d+);'),
      (match) => String.fromCharCode(int.parse(match.group(1)!)),
    );
    result = result.replaceAllMapped(
      RegExp(r'&#x([0-9a-fA-F]+);'),
      (match) => String.fromCharCode(int.parse(match.group(1)!, radix: 16)),
    );
    return result;
  }
}
