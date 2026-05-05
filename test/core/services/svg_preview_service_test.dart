import 'dart:convert';

import 'package:bitkit/core/services/svg_preview_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SvgPreviewService', () {
    const svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="10" height="10"><rect width="10" height="10"/></svg>';

    test('parses raw SVG source', () {
      const service = SvgPreviewService();

      final result = service.parse(svg);

      expect(result.source, svg);
      expect(result.sourceKind, SvgPreviewSourceKind.source);
      expect(result.dataUrl, startsWith('data:image/svg+xml;utf8,'));
    });

    test('parses UTF-8 SVG Data URL', () {
      const service = SvgPreviewService();
      final encoded = Uri.encodeComponent(svg);

      final result = service.parse('data:image/svg+xml;utf8,$encoded');

      expect(result.source, svg);
      expect(result.sourceKind, SvgPreviewSourceKind.dataUrlUtf8);
    });

    test('parses SVG Data URL without parameters', () {
      const service = SvgPreviewService();
      final encoded = Uri.encodeComponent(svg);

      final result = service.parse('data:image/svg+xml,$encoded');

      expect(result.source, svg);
      expect(result.sourceKind, SvgPreviewSourceKind.dataUrlUtf8);
    });

    test('parses Base64 SVG Data URL', () {
      const service = SvgPreviewService();
      final encoded = base64Encode(utf8.encode(svg));

      final result = service.parse('data:image/svg+xml;base64,$encoded');

      expect(result.source, svg);
      expect(result.sourceKind, SvgPreviewSourceKind.dataUrlBase64);
    });

    test('rejects non-SVG XML', () {
      const service = SvgPreviewService();

      expect(() => service.parse('<root />'), throwsFormatException);
    });

    test('rejects invalid Base64 Data URL', () {
      const service = SvgPreviewService();

      expect(
        () => service.parse('data:image/svg+xml;base64,not base64 !!!'),
        throwsFormatException,
      );
    });

    test('rejects dangerous SVG content', () {
      const service = SvgPreviewService();

      expect(
        () => service.parse('<svg><script>alert(1)</script></svg>'),
        throwsFormatException,
      );
      expect(
        () => service.parse('<svg><foreignObject /></svg>'),
        throwsFormatException,
      );
      expect(
        () => service.parse('<svg><a href="javascript:alert(1)" /></svg>'),
        throwsFormatException,
      );
      expect(
        () => service.parse(
          '<svg><image href="https://example.com/a.png" /></svg>',
        ),
        throwsFormatException,
      );
    });

    test('rejects content over max size', () {
      const service = SvgPreviewService(maxBytes: 8);

      expect(() => service.parse(svg), throwsFormatException);
    });
  });
}
