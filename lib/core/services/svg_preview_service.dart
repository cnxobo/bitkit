import 'dart:convert';

import 'package:xml/xml.dart';

const svgPreviewMaxBytes = 2 * 1024 * 1024;

enum SvgPreviewSourceKind { source, dataUrlUtf8, dataUrlBase64 }

class SvgPreviewResult {
  final String source;
  final String dataUrl;
  final SvgPreviewSourceKind sourceKind;
  final int byteLength;

  const SvgPreviewResult({
    required this.source,
    required this.dataUrl,
    required this.sourceKind,
    required this.byteLength,
  });
}

class SvgPreviewService {
  const SvgPreviewService({this.maxBytes = svgPreviewMaxBytes});

  final int maxBytes;

  SvgPreviewResult parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Input is empty');
    }

    final parsedDataUrl = _parseSvgDataUrl(trimmed);
    final source = parsedDataUrl?.source ?? trimmed;
    final sourceKind = parsedDataUrl?.sourceKind ?? SvgPreviewSourceKind.source;
    _validateSize(source);
    _validateSvg(source);
    _validateSafety(source);

    return SvgPreviewResult(
      source: source,
      dataUrl: toDataUrl(source),
      sourceKind: sourceKind,
      byteLength: utf8.encode(source).length,
    );
  }

  bool looksLikeSvg(String input) {
    try {
      parse(input);
      return true;
    } catch (_) {
      return false;
    }
  }

  bool looksLikeSvgDataUrl(String input) {
    return _parseSvgDataUrl(input.trim()) != null;
  }

  String toDataUrl(String source) {
    return 'data:image/svg+xml;utf8,${Uri.encodeComponent(source)}';
  }

  _ParsedSvgDataUrl? _parseSvgDataUrl(String input) {
    final match = RegExp(
      r'^data:image/svg\+xml((?:;[^,]*)?),(.*)$',
      caseSensitive: false,
      dotAll: true,
    ).firstMatch(input);
    if (match == null) return null;

    final parameters = (match.group(1) ?? '').toLowerCase();
    final payload = match.group(2) ?? '';
    if (parameters
        .split(';')
        .where((part) => part.isNotEmpty)
        .any(
          (part) =>
              part != 'base64' &&
              part != 'utf8' &&
              part != 'charset=utf-8' &&
              part != 'charset=utf8',
        )) {
      throw const FormatException('Unsupported SVG Data URL parameter');
    }

    if (parameters.contains(';base64') || parameters == ';base64') {
      try {
        return _ParsedSvgDataUrl(
          utf8.decode(base64.decode(_normalizePadding(payload.trim()))),
          SvgPreviewSourceKind.dataUrlBase64,
        );
      } catch (_) {
        throw const FormatException('Invalid SVG Base64 Data URL');
      }
    }

    return _ParsedSvgDataUrl(
      Uri.decodeComponent(payload),
      SvgPreviewSourceKind.dataUrlUtf8,
    );
  }

  void _validateSize(String source) {
    final byteLength = utf8.encode(source).length;
    if (byteLength > maxBytes) {
      throw FormatException('SVG is larger than ${_formatBytes(maxBytes)}.');
    }
  }

  void _validateSvg(String source) {
    final document = XmlDocument.parse(source);
    if (document.rootElement.name.local.toLowerCase() != 'svg') {
      throw const FormatException('Root element must be <svg>.');
    }
  }

  void _validateSafety(String source) {
    final document = XmlDocument.parse(source);
    for (final element in document.descendants.whereType<XmlElement>()) {
      final tagName = element.name.local.toLowerCase();
      if (tagName == 'script') {
        throw const FormatException('SVG script elements are not allowed.');
      }
      if (tagName == 'foreignobject') {
        throw const FormatException(
          'SVG foreignObject elements are not allowed.',
        );
      }
      for (final attribute in element.attributes) {
        final attrName = attribute.name.local.toLowerCase();
        final value = attribute.value.trim().toLowerCase();
        if (value.startsWith('javascript:')) {
          throw const FormatException('SVG javascript URLs are not allowed.');
        }
        if ((attrName == 'href' || attrName == 'src') &&
            (value.startsWith('http://') || value.startsWith('https://'))) {
          throw const FormatException(
            'External SVG resources are not allowed.',
          );
        }
      }
    }
  }

  String _normalizePadding(String input) {
    final compact = input.replaceAll(RegExp(r'\s+'), '');
    final remainder = compact.length % 4;
    if (remainder == 0) return compact;
    if (remainder == 1) {
      throw const FormatException('Invalid Base64 length');
    }
    return compact.padRight(compact.length + 4 - remainder, '=');
  }
}

class _ParsedSvgDataUrl {
  final String source;
  final SvgPreviewSourceKind sourceKind;

  const _ParsedSvgDataUrl(this.source, this.sourceKind);
}

String formatSvgBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(1)} MB';
}

String _formatBytes(int bytes) => formatSvgBytes(bytes);
