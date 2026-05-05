import 'package:bitkit/core/services/base64_codec_service.dart';
import 'package:bitkit/core/services/html_entity_codec_service.dart';
import 'package:bitkit/core/services/url_codec_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Base64CodecService', () {
    const codec = Base64CodecService();

    test('encodes and decodes unicode text', () {
      final encoded = codec.encode('hello 世界');

      expect(encoded, 'aGVsbG8g5LiW55WM');
      expect(codec.decode(encoded), 'hello 世界');
    });

    test('supports URL-safe output without padding', () {
      final encoded = codec.encode(
        'hello?',
        variant: Base64Variant.urlSafe,
        includePadding: false,
      );

      expect(encoded, 'aGVsbG8_');
      expect(codec.decode(encoded, variant: Base64Variant.urlSafe), 'hello?');
    });

    test('throws for invalid base64 input', () {
      expect(() => codec.decode('not base64'), throwsFormatException);
    });
  });

  group('UrlCodecService', () {
    const codec = UrlCodecService();

    test('encodes and decodes URL components', () {
      final encoded = codec.encode('a b/中文?x=1');

      expect(encoded, 'a%20b%2F%E4%B8%AD%E6%96%87%3Fx%3D1');
      expect(codec.decode(encoded), 'a b/中文?x=1');
    });

    test('throws for malformed percent encoding', () {
      expect(() => codec.decode('%E4%'), throwsArgumentError);
    });
  });

  group('HtmlEntityCodecService', () {
    const codec = HtmlEntityCodecService();

    test('encodes HTML-sensitive text', () {
      expect(
        codec.encode('<a href="x">&</a>'),
        '&lt;a href="x"&gt;&amp;&lt;/a&gt;',
      );
    });

    test('decodes named, decimal, and hex entities', () {
      expect(
        codec.decode('&lt;b&gt;&#65;&#x41;&nbsp;&lt;/b&gt;'),
        '<b>AA </b>',
      );
    });
  });
}
