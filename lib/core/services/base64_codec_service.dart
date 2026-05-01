import 'dart:convert';

class Base64CodecService {
  const Base64CodecService();

  String encode(String input) => base64Encode(utf8.encode(input));

  String decode(String input) => utf8.decode(base64Decode(input.trim()));
}
