class UrlCodecService {
  const UrlCodecService();

  String encode(String input) => Uri.encodeComponent(input);

  String decode(String input) => Uri.decodeComponent(input);
}
