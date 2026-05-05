import 'dart:convert';

enum Base64Variant { standard, urlSafe }

class Base64CodecService {
  const Base64CodecService();

  String encode(
    String input, {
    Base64Variant variant = Base64Variant.standard,
    bool includePadding = true,
  }) {
    final bytes = utf8.encode(input);
    final encoded =
        variant == Base64Variant.urlSafe
            ? base64UrlEncode(bytes)
            : base64Encode(bytes);
    return includePadding ? encoded : encoded.replaceAll(RegExp(r'=+$'), '');
  }

  String decode(
    String input, {
    Base64Variant variant = Base64Variant.standard,
  }) {
    final normalized = _normalizePadding(input.trim());
    final bytes =
        variant == Base64Variant.urlSafe
            ? base64Url.decode(normalized)
            : base64.decode(normalized);
    return utf8.decode(bytes);
  }

  String _normalizePadding(String input) {
    final remainder = input.length % 4;
    if (remainder == 0) return input;
    if (remainder == 1) {
      throw const FormatException('Invalid Base64 length');
    }
    return input.padRight(input.length + 4 - remainder, '=');
  }
}
