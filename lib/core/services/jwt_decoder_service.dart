import 'dart:convert';

import 'package:crypto/crypto.dart';

enum JwtAlgorithm {
  hs256('HS256'),
  hs384('HS384'),
  hs512('HS512');

  final String name;
  const JwtAlgorithm(this.name);

  Hash get hash {
    switch (this) {
      case JwtAlgorithm.hs256:
        return sha256;
      case JwtAlgorithm.hs384:
        return sha384;
      case JwtAlgorithm.hs512:
        return sha512;
    }
  }
}

class JwtDecodeResult {
  final Map<String, dynamic> header;
  final Map<String, dynamic> payload;
  final String signature;
  final bool isExpired;
  final DateTime? expiryDate;
  final DateTime? issuedAt;
  final DateTime? notBefore;

  const JwtDecodeResult({
    required this.header,
    required this.payload,
    required this.signature,
    required this.isExpired,
    this.expiryDate,
    this.issuedAt,
    this.notBefore,
  });
}

class JwtDecoderService {
  const JwtDecoderService();

  String create({
    required Map<String, dynamic> header,
    required Map<String, dynamic> payload,
    required JwtAlgorithm algorithm,
    required String secret,
  }) {
    if (secret.isEmpty) {
      throw ArgumentError.value(secret, 'secret', 'Secret cannot be empty');
    }

    final effectiveHeader = <String, dynamic>{
      'typ': 'JWT',
      ...header,
      'alg': algorithm.name,
    };
    final encodedHeader = _encodeJsonPart(effectiveHeader);
    final encodedPayload = _encodeJsonPart(payload);
    final signingInput = '$encodedHeader.$encodedPayload';
    final signature = Hmac(
      algorithm.hash,
      utf8.encode(secret),
    ).convert(utf8.encode(signingInput));

    return '$signingInput.${_encodeBytes(signature.bytes)}';
  }

  JwtDecodeResult decode(String token, {DateTime? now}) {
    final trimmed = token.trim();
    final parts = trimmed.split('.');
    if (parts.length != 3) {
      throw const FormatException(
        'Invalid JWT: expected 3 dot-separated parts',
      );
    }

    final header = _decodeJsonPart(parts[0], 'header');
    final payload = _decodeJsonPart(parts[1], 'payload');
    final expiryDate = _jwtNumericDate(payload['exp']);

    return JwtDecodeResult(
      header: header,
      payload: payload,
      signature: parts[2],
      isExpired:
          expiryDate != null && (now ?? DateTime.now()).isAfter(expiryDate),
      expiryDate: expiryDate,
      issuedAt: _jwtNumericDate(payload['iat']),
      notBefore: _jwtNumericDate(payload['nbf']),
    );
  }

  Map<String, dynamic> _decodeJsonPart(String value, String label) {
    final decoded = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(value))),
    );
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
    throw FormatException('Invalid JWT $label: expected a JSON object');
  }

  String _encodeJsonPart(Map<String, dynamic> value) {
    return _encodeBytes(utf8.encode(jsonEncode(value)));
  }

  String _encodeBytes(List<int> bytes) {
    return base64Url.encode(bytes).replaceAll(RegExp(r'=+$'), '');
  }

  DateTime? _jwtNumericDate(Object? value) {
    return value is num
        ? DateTime.fromMillisecondsSinceEpoch(value.toInt() * 1000)
        : null;
  }
}
