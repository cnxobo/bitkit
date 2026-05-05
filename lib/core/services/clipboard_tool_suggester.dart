import 'dart:convert';

import 'package:bitkit/core/services/binary_base64_service.dart';
import 'package:bitkit/core/services/code_string_extractor.dart';
import 'package:bitkit/core/services/svg_preview_service.dart';
import 'package:xml/xml.dart';
import 'package:yaml/yaml.dart';

enum ClipboardMatchType { autoOpen, suggest, none }

enum ClipboardMatchReason {
  jwt,
  base64,
  binaryBase64,
  colorHex,
  dateTime,
  json,
  yaml,
  xml,
  svg,
  sql,
  markdown,
  url,
  codeString,
  multilineText,
}

class ClipboardToolMatch {
  final ClipboardMatchType type;
  final String? primaryToolId;
  final List<String> alternativeToolIds;
  final ClipboardMatchReason? reason;

  const ClipboardToolMatch._({
    required this.type,
    this.primaryToolId,
    this.alternativeToolIds = const [],
    this.reason,
  });

  const ClipboardToolMatch.autoOpen({
    required String toolId,
    required ClipboardMatchReason reason,
  }) : this._(
         type: ClipboardMatchType.autoOpen,
         primaryToolId: toolId,
         reason: reason,
       );

  const ClipboardToolMatch.suggest({
    required String toolId,
    required ClipboardMatchReason reason,
    List<String> alternatives = const [],
  }) : this._(
         type: ClipboardMatchType.suggest,
         primaryToolId: toolId,
         alternativeToolIds: alternatives,
         reason: reason,
       );

  const ClipboardToolMatch.none() : this._(type: ClipboardMatchType.none);
}

class ClipboardToolSuggester {
  const ClipboardToolSuggester({CodeStringExtractor? extractor})
    : _extractor = extractor ?? const CodeStringExtractor();

  final CodeStringExtractor _extractor;
  static const _binaryBase64 = BinaryBase64Service();
  static const _svgPreview = SvgPreviewService();

  ClipboardToolMatch analyze(String rawInput) {
    final input = rawInput.trim();
    if (input.isEmpty || input.length < 3) {
      return const ClipboardToolMatch.none();
    }

    if (_looksLikeJwt(input)) {
      return const ClipboardToolMatch.autoOpen(
        toolId: 'jwt_decoder',
        reason: ClipboardMatchReason.jwt,
      );
    }

    if (_looksLikeHexColor(input)) {
      return const ClipboardToolMatch.autoOpen(
        toolId: 'color_picker',
        reason: ClipboardMatchReason.colorHex,
      );
    }

    if (_looksLikeDateTime(input)) {
      return const ClipboardToolMatch.autoOpen(
        toolId: 'date_time',
        reason: ClipboardMatchReason.dateTime,
      );
    }

    if (_looksLikeSvg(input)) {
      return const ClipboardToolMatch.autoOpen(
        toolId: 'svg_preview',
        reason: ClipboardMatchReason.svg,
      );
    }

    if (_looksLikeBinaryBase64(input)) {
      return const ClipboardToolMatch.autoOpen(
        toolId: 'binary_base64',
        reason: ClipboardMatchReason.binaryBase64,
      );
    }

    if (_looksLikeBase64(input)) {
      return const ClipboardToolMatch.autoOpen(
        toolId: 'base64_encoder',
        reason: ClipboardMatchReason.base64,
      );
    }

    if (_looksLikeJson(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'json_explorer',
        reason: ClipboardMatchReason.json,
        alternatives: ['json_formatter', 'json_yaml', 'json_path'],
      );
    }

    if (_looksLikeXml(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'xml_formatter',
        reason: ClipboardMatchReason.xml,
      );
    }

    if (_looksLikeYaml(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'json_yaml',
        reason: ClipboardMatchReason.yaml,
      );
    }

    if (_looksLikeSql(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'sql_formatter',
        reason: ClipboardMatchReason.sql,
      );
    }

    if (_looksLikeMarkdown(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'markdown_preview',
        reason: ClipboardMatchReason.markdown,
      );
    }

    if (_looksLikeUrl(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'url_encoder',
        reason: ClipboardMatchReason.url,
      );
    }

    final extraction = _extractor.extract(input);
    if (_looksLikeCodeString(input, extraction)) {
      final alternatives = switch (extraction.kind) {
        ExtractedContentKind.json => ['json_formatter'],
        ExtractedContentKind.sql => ['sql_formatter'],
        ExtractedContentKind.xml => ['xml_formatter'],
        ExtractedContentKind.text => const <String>[],
      };
      return ClipboardToolMatch.suggest(
        toolId: 'code_extractor',
        reason: ClipboardMatchReason.codeString,
        alternatives: alternatives,
      );
    }

    if (_looksLikeMultilineText(input)) {
      return const ClipboardToolMatch.suggest(
        toolId: 'code_string_builder',
        reason: ClipboardMatchReason.multilineText,
      );
    }

    return const ClipboardToolMatch.none();
  }

  bool _looksLikeJwt(String input) {
    final parts = input.split('.');
    if (parts.length != 3) return false;
    try {
      final header = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[0]))),
      );
      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      return header is Map && payload is Map;
    } catch (_) {
      return false;
    }
  }

  bool _looksLikeBase64(String input) {
    final compact = input.replaceAll(RegExp(r'\s+'), '');
    if (compact.length < 16 || compact.length % 4 != 0) return false;
    if (!RegExp(r'^[A-Za-z0-9+/]+={0,2}$').hasMatch(compact)) return false;
    try {
      final bytes = base64.decode(compact);
      if (bytes.length < 8) return false;
      final decoded = utf8.decode(bytes, allowMalformed: true);
      return _printableRatio(decoded) >= 0.85;
    } catch (_) {
      return false;
    }
  }

  bool _looksLikeBinaryBase64(String input) {
    return _binaryBase64.looksLikeDataUrl(input) ||
        _binaryBase64.looksLikeImageBase64(input);
  }

  bool _looksLikeSvg(String input) => _svgPreview.looksLikeSvg(input);

  bool _looksLikeHexColor(String input) {
    return RegExp(r'^#?(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6})$').hasMatch(input);
  }

  bool _looksLikeDateTime(String input) {
    final epochMatch = RegExp(r'^\d{10}(\d{3})?$').firstMatch(input);
    if (epochMatch != null) {
      final value = int.tryParse(input);
      if (value == null) return false;
      final millis = input.length == 13 ? value : value * 1000;
      final dt = DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
      return dt.year >= 2000 && dt.year <= 2100;
    }

    if (!(input.contains('-') || input.contains('T') || input.contains(':'))) {
      return false;
    }
    final parsed = DateTime.tryParse(input);
    return parsed != null;
  }

  bool _looksLikeJson(String input) {
    if (!(input.startsWith('{') || input.startsWith('['))) return false;
    try {
      final decoded = jsonDecode(input);
      return decoded is Map || decoded is List;
    } catch (_) {
      return false;
    }
  }

  bool _looksLikeXml(String input) {
    if (!input.startsWith('<') || !input.contains('>')) return false;
    try {
      XmlDocument.parse(input);
      return true;
    } catch (_) {
      return false;
    }
  }

  bool _looksLikeYaml(String input) {
    if (_looksLikeJson(input) || _looksLikeXml(input)) return false;
    if (!input.contains(':') || !input.contains('\n')) return false;
    try {
      final parsed = loadYaml(input);
      return parsed is YamlMap || parsed is YamlList;
    } catch (_) {
      return false;
    }
  }

  bool _looksLikeSql(String input) {
    final normalized = input.trimLeft().toUpperCase();
    const keywords = [
      'SELECT ',
      'INSERT ',
      'UPDATE ',
      'DELETE ',
      'CREATE ',
      'ALTER ',
      'DROP ',
      'WITH ',
    ];
    return keywords.any(normalized.startsWith) &&
        (input.contains(' from ') ||
            input.contains(' FROM ') ||
            input.contains(';') ||
            input.contains('\n'));
  }

  bool _looksLikeMarkdown(String input) {
    final indicators = [
      RegExp(r'^\s{0,3}#{1,6}\s+\S+', multiLine: true),
      RegExp(r'^\s*[-*+]\s+\S+', multiLine: true),
      RegExp(r'^\s*\d+\.\s+\S+', multiLine: true),
      RegExp(r'```[\s\S]+```'),
      RegExp(r'\[.+\]\(.+\)'),
    ];
    final score = indicators.where((pattern) => pattern.hasMatch(input)).length;
    return score >= 2;
  }

  bool _looksLikeUrl(String input) {
    final uri = Uri.tryParse(input);
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  bool _looksLikeCodeString(String rawInput, CodeExtractionResult extraction) {
    if (!extraction.usedQuotedExtraction || extraction.text.isEmpty) {
      return false;
    }
    final hasEscapes =
        rawInput.contains(r'\"') ||
        rawInput.contains(r"\'") ||
        rawInput.contains(r'\n') ||
        rawInput.contains(r'\t') ||
        rawInput.contains(r'\\');
    final hasConcatenation =
        rawInput.contains('+') ||
        rawInput.contains('""') ||
        rawInput.contains("''") ||
        rawInput.contains('"""') ||
        rawInput.contains("'''") ||
        rawInput.contains(r'@$') ||
        rawInput.contains('@"') ||
        rawInput.contains("r'") ||
        rawInput.contains('r"') ||
        rawInput.contains('`');

    if (!(hasEscapes || hasConcatenation || extraction.segmentCount > 1)) {
      return false;
    }

    return extraction.text.trim() != rawInput.trim();
  }

  bool _looksLikeMultilineText(String input) {
    if (input.length < 20 || !input.contains('\n')) return false;
    if (RegExp(r'https?://').hasMatch(input)) return false;
    if (input.contains(':')) return false;
    final nonEmptyLines =
        input.split('\n').where((line) => line.trim().isNotEmpty).length;
    return nonEmptyLines >= 2;
  }

  double _printableRatio(String value) {
    if (value.isEmpty) return 0;
    final printableCount =
        value.runes.where((rune) {
          if (rune == 0xFFFD) return false;
          if (rune == 9 || rune == 10 || rune == 13) return true;
          if (rune < 32 || (rune >= 0x7F && rune <= 0x9F)) return false;
          return true;
        }).length;
    return printableCount / value.runes.length;
  }
}
