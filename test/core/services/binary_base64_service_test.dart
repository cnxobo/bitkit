import 'dart:convert';
import 'dart:typed_data';

import 'package:bitkit/core/services/binary_base64_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('BinaryBase64Service', () {
    const pngBase64 =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';

    test('parses image data URL', () {
      const service = BinaryBase64Service();

      final result = service.parseText('data:image/png;base64,$pngBase64');

      expect(result.mimeType, 'image/png');
      expect(result.base64Text, pngBase64);
      expect(result.canPreview, isTrue);
      expect(result.dataUrl, startsWith('data:image/png;base64,'));
    });

    test('detects image MIME from plain Base64 magic bytes', () {
      const service = BinaryBase64Service();

      final result = service.parseText(pngBase64);

      expect(result.mimeType, 'image/png');
      expect(result.detectedMimeType, 'image/png');
      expect(result.extension, 'png');
    });

    test('warns when declared MIME conflicts with detected bytes', () {
      const service = BinaryBase64Service();

      final result = service.parseText('data:image/jpeg;base64,$pngBase64');

      expect(result.mimeType, 'image/png');
      expect(result.warning, contains('image/jpeg'));
      expect(result.warning, contains('image/png'));
    });

    test('detects common image magic bytes', () {
      const service = BinaryBase64Service();

      expect(
        service.detectMimeType(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00])),
        'image/jpeg',
      );
      expect(
        service.detectMimeType(Uint8List.fromList(ascii.encode('GIF89a'))),
        'image/gif',
      );
      expect(
        service.detectMimeType(
          Uint8List.fromList([
            ...ascii.encode('RIFF'),
            0,
            0,
            0,
            0,
            ...ascii.encode('WEBP'),
          ]),
        ),
        'image/webp',
      );
      expect(
        service.detectMimeType(Uint8List.fromList(ascii.encode('BM'))),
        'image/bmp',
      );
      expect(
        service.detectMimeType(Uint8List.fromList([0, 0, 1, 0, 1])),
        'image/x-icon',
      );
    });

    test('rejects invalid Base64', () {
      const service = BinaryBase64Service();

      expect(() => service.parseText('not base64 !!!'), throwsFormatException);
    });

    test('rejects decoded bytes over max size', () {
      const service = BinaryBase64Service(maxBytes: 2);
      final encoded = base64Encode([1, 2, 3]);

      expect(() => service.parseText(encoded), throwsFormatException);
    });
  });
}
