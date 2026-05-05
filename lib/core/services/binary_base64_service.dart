import 'dart:convert';
import 'dart:typed_data';

const binaryBase64MaxBytes = 20 * 1024 * 1024;

enum BinaryPreviewKind { image, none }

enum BinaryBase64SourceKind { dataUrl, plainBase64, file }

class BinaryBase64Result {
  final Uint8List bytes;
  final String base64Text;
  final String dataUrl;
  final String mimeType;
  final String? declaredMimeType;
  final String? detectedMimeType;
  final String extension;
  final BinaryPreviewKind previewKind;
  final BinaryBase64SourceKind sourceKind;
  final String? fileName;
  final String? warning;

  const BinaryBase64Result({
    required this.bytes,
    required this.base64Text,
    required this.dataUrl,
    required this.mimeType,
    this.declaredMimeType,
    this.detectedMimeType,
    required this.extension,
    required this.previewKind,
    required this.sourceKind,
    this.fileName,
    this.warning,
  });

  int get byteLength => bytes.length;
  bool get canPreview => previewKind == BinaryPreviewKind.image;
  String get suggestedFileName => fileName ?? 'decoded.$extension';
}

class BinaryBase64Service {
  const BinaryBase64Service({this.maxBytes = binaryBase64MaxBytes});

  final int maxBytes;

  BinaryBase64Result parseText(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Input is empty');
    }

    final dataUrl = _parseDataUrl(trimmed);
    if (dataUrl != null) {
      return _fromBase64(
        dataUrl.base64Text,
        sourceKind: BinaryBase64SourceKind.dataUrl,
        declaredMimeType: dataUrl.mimeType,
      );
    }

    return _fromBase64(trimmed, sourceKind: BinaryBase64SourceKind.plainBase64);
  }

  BinaryBase64Result fromFileBytes(Uint8List bytes, {String? fileName}) {
    _checkSize(bytes);
    final detectedMimeType = detectMimeType(bytes);
    final extensionMimeType = _mimeTypeFromFileName(fileName);
    final mimeType =
        detectedMimeType ?? extensionMimeType ?? 'application/octet-stream';
    final base64Text = base64Encode(bytes);
    return BinaryBase64Result(
      bytes: bytes,
      base64Text: base64Text,
      dataUrl: _buildDataUrl(mimeType, base64Text),
      mimeType: mimeType,
      detectedMimeType: detectedMimeType,
      extension: extensionForMimeType(mimeType),
      previewKind: _previewKindForMimeType(mimeType),
      sourceKind: BinaryBase64SourceKind.file,
      fileName: fileName,
    );
  }

  bool looksLikeDataUrl(String input) => _parseDataUrl(input.trim()) != null;

  bool looksLikeImageBase64(String input) {
    try {
      final result = _fromBase64(
        input,
        sourceKind: BinaryBase64SourceKind.plainBase64,
      );
      return result.canPreview;
    } catch (_) {
      return false;
    }
  }

  String? detectMimeType(Uint8List bytes) {
    if (_startsWith(bytes, [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
      return 'image/png';
    }
    if (_startsWith(bytes, [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
    if (_startsWith(bytes, ascii.encode('GIF87a')) ||
        _startsWith(bytes, ascii.encode('GIF89a'))) {
      return 'image/gif';
    }
    if (_startsWith(bytes, ascii.encode('RIFF')) &&
        bytes.length >= 12 &&
        _matchesAt(bytes, 8, ascii.encode('WEBP'))) {
      return 'image/webp';
    }
    if (_startsWith(bytes, ascii.encode('BM'))) return 'image/bmp';
    if (_startsWith(bytes, [0x00, 0x00, 0x01, 0x00])) {
      return 'image/x-icon';
    }
    return null;
  }

  String extensionForMimeType(String mimeType) {
    return switch (mimeType.toLowerCase()) {
      'image/png' => 'png',
      'image/jpeg' => 'jpg',
      'image/gif' => 'gif',
      'image/webp' => 'webp',
      'image/bmp' => 'bmp',
      'image/x-icon' || 'image/vnd.microsoft.icon' => 'ico',
      'application/pdf' => 'pdf',
      _ => 'bin',
    };
  }

  BinaryBase64Result _fromBase64(
    String input, {
    required BinaryBase64SourceKind sourceKind,
    String? declaredMimeType,
  }) {
    final compact = input.replaceAll(RegExp(r'\s+'), '');
    if (compact.isEmpty) {
      throw const FormatException('Base64 is empty');
    }
    final normalized = _normalizePadding(compact);
    final bytes = Uint8List.fromList(base64.decode(normalized));
    _checkSize(bytes);

    final detectedMimeType = detectMimeType(bytes);
    final mimeType =
        detectedMimeType ?? declaredMimeType ?? 'application/octet-stream';
    final warning =
        declaredMimeType != null &&
                detectedMimeType != null &&
                declaredMimeType.toLowerCase() != detectedMimeType.toLowerCase()
            ? 'Declared MIME type is $declaredMimeType, but bytes look like $detectedMimeType.'
            : null;

    return BinaryBase64Result(
      bytes: bytes,
      base64Text: compact,
      dataUrl: _buildDataUrl(mimeType, compact),
      mimeType: mimeType,
      declaredMimeType: declaredMimeType,
      detectedMimeType: detectedMimeType,
      extension: extensionForMimeType(mimeType),
      previewKind: _previewKindForMimeType(mimeType),
      sourceKind: sourceKind,
      warning: warning,
    );
  }

  _ParsedDataUrl? _parseDataUrl(String input) {
    final match = RegExp(
      r'^data:([^;,]+);base64,(.*)$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(input);
    if (match == null) return null;
    return _ParsedDataUrl(
      match.group(1)!.trim().toLowerCase(),
      match.group(2)!.trim(),
    );
  }

  String _normalizePadding(String input) {
    final remainder = input.length % 4;
    if (remainder == 0) return input;
    if (remainder == 1) {
      throw const FormatException('Invalid Base64 length');
    }
    return input.padRight(input.length + 4 - remainder, '=');
  }

  void _checkSize(Uint8List bytes) {
    if (bytes.isEmpty) throw const FormatException('Decoded file is empty');
    if (bytes.length > maxBytes) {
      throw FormatException(
        'Decoded file is larger than ${_formatBytes(maxBytes)}.',
      );
    }
  }

  String _buildDataUrl(String mimeType, String base64Text) {
    return 'data:$mimeType;base64,$base64Text';
  }

  String? _mimeTypeFromFileName(String? fileName) {
    final lower = fileName?.toLowerCase();
    if (lower == null) return null;
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) return 'image/jpeg';
    if (lower.endsWith('.gif')) return 'image/gif';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.bmp')) return 'image/bmp';
    if (lower.endsWith('.ico')) return 'image/x-icon';
    if (lower.endsWith('.pdf')) return 'application/pdf';
    return null;
  }

  BinaryPreviewKind _previewKindForMimeType(String mimeType) {
    return switch (mimeType.toLowerCase()) {
      'image/png' ||
      'image/jpeg' ||
      'image/gif' ||
      'image/webp' ||
      'image/bmp' ||
      'image/x-icon' ||
      'image/vnd.microsoft.icon' => BinaryPreviewKind.image,
      _ => BinaryPreviewKind.none,
    };
  }

  bool _startsWith(Uint8List bytes, List<int> prefix) {
    if (bytes.length < prefix.length) return false;
    for (var i = 0; i < prefix.length; i++) {
      if (bytes[i] != prefix[i]) return false;
    }
    return true;
  }

  bool _matchesAt(Uint8List bytes, int offset, List<int> value) {
    if (bytes.length < offset + value.length) return false;
    for (var i = 0; i < value.length; i++) {
      if (bytes[offset + i] != value[i]) return false;
    }
    return true;
  }
}

class _ParsedDataUrl {
  final String mimeType;
  final String base64Text;

  const _ParsedDataUrl(this.mimeType, this.base64Text);
}

String formatBinaryBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1)} MB';
}

String _formatBytes(int bytes) => formatBinaryBytes(bytes);
