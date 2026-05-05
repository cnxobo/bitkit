import 'dart:convert';

import 'package:bitkit/core/services/jwt_decoder_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = JwtDecoderService();

  String token(Map<String, dynamic> payload) {
    String encodePart(Map<String, dynamic> value) {
      return base64Url
          .encode(utf8.encode(jsonEncode(value)))
          .replaceAll('=', '');
    }

    return '${encodePart({'alg': 'HS256', 'typ': 'JWT'})}.${encodePart(payload)}.signature';
  }

  group('JwtDecoderService', () {
    test('decodes header, payload, and signature', () {
      final result = service.decode(
        token({'sub': '123', 'name': 'Neo', 'exp': 1893456000}),
        now: DateTime.utc(2024),
      );

      expect(result.header['alg'], 'HS256');
      expect(result.payload['name'], 'Neo');
      expect(result.signature, 'signature');
      expect(result.isExpired, isFalse);
      expect(
        result.expiryDate,
        DateTime.fromMillisecondsSinceEpoch(1893456000 * 1000),
      );
    });

    test('allows JWT payload without exp', () {
      final result = service.decode(
        token({'sub': '123', 'name': 'Neo'}),
        now: DateTime.utc(2024),
      );

      expect(result.isExpired, isFalse);
      expect(result.expiryDate, isNull);
    });

    test('marks expired JWTs as expired', () {
      final result = service.decode(
        token({'exp': 946684800}),
        now: DateTime.utc(2024),
      );

      expect(result.isExpired, isTrue);
    });

    test('decodes optional iat and nbf numeric dates', () {
      final result = service.decode(
        token({'iat': 1704067200, 'nbf': 1704070800}),
        now: DateTime.utc(2024),
      );

      expect(
        result.issuedAt,
        DateTime.fromMillisecondsSinceEpoch(1704067200 * 1000),
      );
      expect(
        result.notBefore,
        DateTime.fromMillisecondsSinceEpoch(1704070800 * 1000),
      );
    });

    test('ignores non-numeric date claims', () {
      final result = service.decode(
        token({'exp': 'soon', 'iat': null, 'nbf': 'later'}),
        now: DateTime.utc(2024),
      );

      expect(result.expiryDate, isNull);
      expect(result.issuedAt, isNull);
      expect(result.notBefore, isNull);
      expect(result.isExpired, isFalse);
    });

    test('throws for invalid dot-separated structure', () {
      expect(() => service.decode('abc.def'), throwsFormatException);
    });

    test('throws for invalid base64 or json parts', () {
      expect(
        () => service.decode('not-json.not-json.sig'),
        throwsFormatException,
      );
    });

    test('creates HMAC signed JWTs that can be decoded', () {
      for (final algorithm in JwtAlgorithm.values) {
        final created = service.create(
          header: {'typ': 'JWT'},
          payload: {'sub': '123', 'name': algorithm.name},
          algorithm: algorithm,
          secret: 'secret',
        );

        final result = service.decode(created, now: DateTime.utc(2024));

        expect(result.header['alg'], algorithm.name);
        expect(result.payload['name'], algorithm.name);
        expect(result.signature, isNotEmpty);
      }
    });

    test('throws when creating with an empty secret', () {
      expect(
        () => service.create(
          header: {},
          payload: {},
          algorithm: JwtAlgorithm.hs256,
          secret: '',
        ),
        throwsArgumentError,
      );
    });
  });
}
