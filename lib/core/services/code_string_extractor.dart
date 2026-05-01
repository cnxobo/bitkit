import 'dart:convert';

import 'package:xml/xml.dart';

enum ExtractedContentKind { json, sql, xml, text }

class CodeExtractionResult {
  final String text;
  final int segmentCount;
  final ExtractedContentKind kind;
  final List<String> warnings;
  final bool usedQuotedExtraction;

  const CodeExtractionResult({
    required this.text,
    required this.segmentCount,
    required this.kind,
    this.warnings = const [],
    this.usedQuotedExtraction = false,
  });
}

class CodeStringExtractor {
  const CodeStringExtractor();

  CodeExtractionResult extract(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const CodeExtractionResult(
        text: '',
        segmentCount: 0,
        kind: ExtractedContentKind.text,
      );
    }

    final segments = _extractQuotedSegments(trimmed);
    final warnings = <String>[];

    if (segments.isEmpty) {
      final normalized = _normalizeFallback(trimmed);
      return CodeExtractionResult(
        text: normalized,
        segmentCount: 0,
        kind: _detectKind(normalized),
        warnings: const [],
        usedQuotedExtraction: false,
      );
    }

    final extracted = segments.join();
    final normalized = extracted.trim();
    if (normalized.isEmpty) {
      warnings.add('empty');
    }

    return CodeExtractionResult(
      text: normalized,
      segmentCount: segments.length,
      kind: _detectKind(normalized),
      warnings: warnings,
      usedQuotedExtraction: true,
    );
  }

  List<String> _extractQuotedSegments(String input) {
    final segments = <String>[];
    int index = 0;

    while (index < input.length) {
      final stringStart = _findStringStart(input, index);
      if (stringStart == null) {
        index++;
        continue;
      }

      final parsed = _parseStringLiteral(input, stringStart);
      if (parsed == null) {
        index = stringStart + 1;
        continue;
      }

      segments.add(parsed.value);
      index = parsed.nextIndex;
    }

    return segments;
  }

  int? _findStringStart(String input, int index) {
    final current = input[index];
    if (current == '"' || current == '\'' || current == '`') {
      return index;
    }
    if ((current == 'r' || current == 'R' || current == '@') &&
        index + 1 < input.length) {
      final next = input[index + 1];
      if (next == '"' || next == '\'' || next == '`' || next == '@') {
        return index;
      }
    }
    if (current == r'$' && index + 1 < input.length) {
      final next = input[index + 1];
      if (next == '"' || next == '\'' || next == '`') {
        return index;
      }
    }
    return null;
  }

  _ParsedString? _parseStringLiteral(String input, int start) {
    var index = start;
    var raw = false;
    var verbatim = false;

    if (index < input.length &&
        (input[index] == 'r' || input[index] == 'R' || input[index] == r'$')) {
      if (input[index] != r'$') {
        raw = true;
      }
      index++;
    }

    if (index < input.length && input[index] == '@') {
      verbatim = true;
      raw = true;
      index++;
    }

    if (index >= input.length) return null;

    final quote = input[index];
    if (quote != '"' && quote != '\'' && quote != '`') {
      return null;
    }

    final tripleQuoted =
        index + 2 < input.length &&
        input[index + 1] == quote &&
        input[index + 2] == quote;
    index += tripleQuoted ? 3 : 1;

    final buffer = StringBuffer();
    while (index < input.length) {
      if (tripleQuoted) {
        if (index + 2 < input.length &&
            input[index] == quote &&
            input[index + 1] == quote &&
            input[index + 2] == quote) {
          return _ParsedString(buffer.toString(), index + 3);
        }
      } else if (input[index] == quote &&
          !(raw && _hasEscapePrefix(input, index))) {
        if (verbatim &&
            quote == '"' &&
            index + 1 < input.length &&
            input[index + 1] == '"') {
          buffer.write('"');
          index += 2;
          continue;
        }
        if (quote == '\'' &&
            index + 1 < input.length &&
            input[index + 1] == '\'' &&
            !_hasEscapePrefix(input, index)) {
          buffer.write('\'');
          index += 2;
          continue;
        }
        return _ParsedString(buffer.toString(), index + 1);
      }

      final ch = input[index];
      if (!raw && ch == '\\') {
        if (index + 1 >= input.length) {
          buffer.write(ch);
          index++;
          continue;
        }
        final next = input[index + 1];
        buffer.write(_decodeEscape(next));
        index += 2;
        continue;
      }

      if (quote == '`' && ch == r'$') {
        // Template literals with interpolation are too dynamic to reconstruct reliably.
        if (index + 1 < input.length &&
            (input[index + 1] == '{' ||
                RegExp(r'[A-Za-z_]').hasMatch(input[index + 1]))) {
          return _ParsedString(buffer.toString(), index);
        }
      }

      buffer.write(ch);
      index++;
    }

    return _ParsedString(buffer.toString(), index);
  }

  bool _hasEscapePrefix(String input, int quoteIndex) {
    var slashCount = 0;
    var cursor = quoteIndex - 1;
    while (cursor >= 0 && input[cursor] == '\\') {
      slashCount++;
      cursor--;
    }
    return slashCount.isOdd;
  }

  String _decodeEscape(String next) {
    switch (next) {
      case 'n':
        return '\n';
      case 'r':
        return '\r';
      case 't':
        return '\t';
      case '\\':
        return '\\';
      case '"':
        return '"';
      case '\'':
        return '\'';
      case '`':
        return '`';
      default:
        return next;
    }
  }

  String _normalizeFallback(String input) {
    var normalized = input.trim();
    normalized = normalized.replaceAll(RegExp(r'^\(+|\)+$'), '');
    normalized = normalized.replaceAll(RegExp(r'^\[+|\]+$'), '');
    return normalized.trim();
  }

  ExtractedContentKind _detectKind(String text) {
    if (text.isEmpty) return ExtractedContentKind.text;

    try {
      final decoded = jsonDecode(text);
      if (decoded is Map || decoded is List) {
        return ExtractedContentKind.json;
      }
    } catch (_) {}

    try {
      XmlDocument.parse(text);
      return ExtractedContentKind.xml;
    } catch (_) {}

    if (_looksLikeSql(text)) {
      return ExtractedContentKind.sql;
    }

    return ExtractedContentKind.text;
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
        (normalized.contains(' FROM ') ||
            normalized.contains(' VALUES ') ||
            normalized.contains(' SET ') ||
            normalized.contains(';') ||
            normalized.contains('\n'));
  }
}

class _ParsedString {
  final String value;
  final int nextIndex;

  const _ParsedString(this.value, this.nextIndex);
}
