import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:json_path/json_path.dart';

const jsonExplorerSearchLimit = 500;
const jsonExplorerStringJsonSoftLimit = 1024 * 1024;

enum JsonExplorerNodeType { object, array, string, number, boolean, nullValue }

enum JsonExplorerInsightKind {
  url,
  imageUrl,
  dateTime,
  color,
  number,
  boolean,
  nullValue,
  jsonString,
  text,
}

class JsonExplorerParseResult {
  final Object? root;
  final JsonExplorerStats stats;

  const JsonExplorerParseResult({required this.root, required this.stats});
}

class JsonExplorerStats {
  final int nodes;
  final int objects;
  final int arrays;
  final int scalars;
  final int maxDepth;

  const JsonExplorerStats({
    required this.nodes,
    required this.objects,
    required this.arrays,
    required this.scalars,
    required this.maxDepth,
  });
}

class JsonExplorerChild {
  final Object key;
  final Object? value;
  final List<Object> pathSegments;

  const JsonExplorerChild({
    required this.key,
    required this.value,
    required this.pathSegments,
  });
}

class JsonExplorerSearchResult {
  final List<Object> pathSegments;
  final List<Object> parsedSegments;
  final String path;
  final String label;
  final String preview;
  final JsonExplorerNodeType type;

  const JsonExplorerSearchResult({
    required this.pathSegments,
    required this.parsedSegments,
    required this.path,
    required this.label,
    required this.preview,
    required this.type,
  });

  bool get isStringifiedJsonResult => parsedSegments.isNotEmpty;
}

class JsonExplorerPathResult {
  final List<Object> pathSegments;
  final String path;
  final String preview;
  final Object? value;
  final JsonExplorerNodeType type;

  const JsonExplorerPathResult({
    required this.pathSegments,
    required this.path,
    required this.preview,
    required this.value,
    required this.type,
  });
}

class JsonExplorerInsight {
  final JsonExplorerInsightKind kind;
  final String label;
  final String? detail;
  final JsonExplorerTimestampInsight? timestamp;

  const JsonExplorerInsight({
    required this.kind,
    required this.label,
    this.detail,
    this.timestamp,
  });
}

class JsonExplorerTimestampInsight {
  final String rawValue;
  final String unit;
  final String utcIso;
  final String localIso;

  const JsonExplorerTimestampInsight({
    required this.rawValue,
    required this.unit,
    required this.utcIso,
    required this.localIso,
  });
}

class JsonExplorerService {
  const JsonExplorerService();

  Future<JsonExplorerParseResult> parseAsync(String input) {
    if (input.length < 64 * 1024) {
      return SynchronousFuture(parseJsonExplorerSync(input));
    }
    return compute(parseJsonExplorerSync, input);
  }

  JsonExplorerParseResult parse(String input) => parseJsonExplorerSync(input);

  Future<List<JsonExplorerSearchResult>> searchAsync(
    String input,
    String query, {
    int limit = jsonExplorerSearchLimit,
  }) {
    return compute(_searchJsonExplorerSync, {
      'input': input,
      'query': query,
      'limit': limit,
    });
  }

  Future<List<JsonExplorerPathResult>> evaluateJsonPathAsync(
    String input,
    String expression, {
    int limit = jsonExplorerSearchLimit,
  }) {
    return compute(_evaluateJsonPathSync, {
      'input': input,
      'expression': expression,
      'limit': limit,
    });
  }

  List<JsonExplorerChild> childrenOf(
    Object? value,
    List<Object> parentPathSegments,
  ) {
    if (value is Map) {
      return value.entries.map((entry) {
        return JsonExplorerChild(
          key: entry.key.toString(),
          value: entry.value,
          pathSegments: [...parentPathSegments, entry.key.toString()],
        );
      }).toList();
    }
    if (value is List) {
      return List.generate(value.length, (index) {
        return JsonExplorerChild(
          key: index,
          value: value[index],
          pathSegments: [...parentPathSegments, index],
        );
      });
    }
    return const [];
  }

  int childCountOf(Object? value) {
    if (value is Map) return value.length;
    if (value is List) return value.length;
    return 0;
  }

  JsonExplorerChild? childAt(
    Object? value,
    List<Object> parentPathSegments,
    int index,
  ) {
    if (index < 0) return null;
    if (value is Map) {
      if (index >= value.length) return null;
      final entry = value.entries.elementAt(index);
      final key = entry.key.toString();
      return JsonExplorerChild(
        key: key,
        value: entry.value,
        pathSegments: [...parentPathSegments, key],
      );
    }
    if (value is List) {
      if (index >= value.length) return null;
      return JsonExplorerChild(
        key: index,
        value: value[index],
        pathSegments: [...parentPathSegments, index],
      );
    }
    return null;
  }

  Object? valueAt(Object? root, List<Object> pathSegments) {
    Object? current = root;
    for (final segment in pathSegments) {
      if (current is Map && segment is String) {
        current = current[segment];
      } else if (current is List && segment is int) {
        if (segment < 0 || segment >= current.length) return null;
        current = current[segment];
      } else {
        return null;
      }
    }
    return current;
  }

  Object? parsedValueAt(Object? root, JsonExplorerSearchResult result) {
    final realValue = valueAt(root, result.pathSegments);
    if (realValue is! String) return null;
    final parsed = parseStringifiedJson(realValue);
    if (parsed == null) return null;
    return valueAt(parsed, result.parsedSegments);
  }

  Object? parseStringifiedJson(String value) {
    final trimmed = value.trim();
    if (!_startsLikeJsonContainer(trimmed)) return null;
    final decoded = jsonDecode(trimmed);
    if (decoded is Map || decoded is List) return decoded;
    return null;
  }

  bool looksLikeStringifiedJson(String value) {
    final trimmed = value.trim();
    if (!_startsLikeJsonContainer(trimmed)) return false;
    try {
      final decoded = jsonDecode(trimmed);
      return decoded is Map || decoded is List;
    } catch (_) {
      return false;
    }
  }

  JsonExplorerNodeType typeOf(Object? value) => jsonExplorerTypeOf(value);

  String formatPath(List<Object> pathSegments) {
    return jsonExplorerPath(pathSegments);
  }

  String formatVirtualPath(
    List<Object> pathSegments,
    List<Object> parsedSegments,
  ) {
    final realPath = jsonExplorerPath(pathSegments);
    if (parsedSegments.isEmpty) return realPath;
    return '$realPath -> parsed ${jsonExplorerPath(parsedSegments)}';
  }

  String preview(Object? value, {int maxLength = 96}) {
    return jsonExplorerPreview(value, maxLength: maxLength);
  }

  String pretty(Object? value) {
    return const JsonEncoder.withIndent('  ').convert(value);
  }

  JsonExplorerInsight insightFor(Object? value) {
    if (value == null) {
      return const JsonExplorerInsight(
        kind: JsonExplorerInsightKind.nullValue,
        label: 'null',
      );
    }
    if (value is bool) {
      return const JsonExplorerInsight(
        kind: JsonExplorerInsightKind.boolean,
        label: 'boolean',
      );
    }
    if (value is num) {
      final timestamp = _timestampInsightForNumber(value);
      return JsonExplorerInsight(
        kind: JsonExplorerInsightKind.number,
        label: 'number',
        detail: value.toString(),
        timestamp: timestamp,
      );
    }
    if (value is! String) {
      return JsonExplorerInsight(
        label: typeLabel(value),
        kind: JsonExplorerInsightKind.text,
      );
    }

    if (looksLikeStringifiedJson(value)) {
      return const JsonExplorerInsight(
        kind: JsonExplorerInsightKind.jsonString,
        label: 'JSON string',
      );
    }

    final trimmed = value.trim();
    if (_looksLikeHexColor(trimmed)) {
      return JsonExplorerInsight(
        kind: JsonExplorerInsightKind.color,
        label: 'color',
        detail: _normalizeHexColor(trimmed),
      );
    }

    final parsedDate = DateTime.tryParse(trimmed);
    if (parsedDate != null &&
        (trimmed.contains('-') ||
            trimmed.contains('T') ||
            trimmed.contains(':'))) {
      return JsonExplorerInsight(
        kind: JsonExplorerInsightKind.dateTime,
        label: 'date/time',
        detail: parsedDate.toLocal().toIso8601String(),
      );
    }

    final timestamp = _timestampInsightForString(trimmed);
    if (timestamp != null) {
      return JsonExplorerInsight(
        kind: JsonExplorerInsightKind.text,
        label: 'string',
        detail: trimmed,
        timestamp: timestamp,
      );
    }

    final uri = Uri.tryParse(trimmed);
    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      final image = _looksLikeImageUrl(uri.path);
      return JsonExplorerInsight(
        kind:
            image
                ? JsonExplorerInsightKind.imageUrl
                : JsonExplorerInsightKind.url,
        label: image ? 'image URL' : 'URL',
        detail: trimmed,
      );
    }

    return const JsonExplorerInsight(
      kind: JsonExplorerInsightKind.text,
      label: 'string',
    );
  }
}

JsonExplorerParseResult parseJsonExplorerSync(String input) {
  final decoded = jsonDecode(input);
  final stats = _JsonStatsBuilder()..visit(decoded);
  return JsonExplorerParseResult(root: decoded, stats: stats.build());
}

JsonExplorerNodeType jsonExplorerTypeOf(Object? value) {
  if (value is Map) return JsonExplorerNodeType.object;
  if (value is List) return JsonExplorerNodeType.array;
  if (value is String) return JsonExplorerNodeType.string;
  if (value is num) return JsonExplorerNodeType.number;
  if (value is bool) return JsonExplorerNodeType.boolean;
  return JsonExplorerNodeType.nullValue;
}

String typeLabel(Object? value) {
  return switch (jsonExplorerTypeOf(value)) {
    JsonExplorerNodeType.object => 'object',
    JsonExplorerNodeType.array => 'array',
    JsonExplorerNodeType.string => 'string',
    JsonExplorerNodeType.number => 'number',
    JsonExplorerNodeType.boolean => 'boolean',
    JsonExplorerNodeType.nullValue => 'null',
  };
}

String jsonExplorerPath(List<Object> pathSegments) {
  if (pathSegments.isEmpty) return r'$';
  return r'$' + pathSegments.map(_pathSegment).join();
}

String jsonExplorerPreview(Object? value, {int maxLength = 96}) {
  final preview = switch (value) {
    Map value => '{${value.length} keys}',
    List value => '[${value.length} items]',
    String value => value,
    null => 'null',
    _ => value.toString(),
  };
  final compact = preview.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (compact.length <= maxLength) return compact;
  return '${compact.substring(0, maxLength - 1)}…';
}

String _pathSegment(Object segment) {
  if (segment is int) return '[$segment]';
  final escaped = segment
      .toString()
      .replaceAll(r'\', r'\\')
      .replaceAll('\b', r'\b')
      .replaceAll('\f', r'\f')
      .replaceAll('\n', r'\n')
      .replaceAll('\r', r'\r')
      .replaceAll('\t', r'\t')
      .replaceAll("'", r"\'");
  return "['$escaped']";
}

List<JsonExplorerSearchResult> _searchJsonExplorerSync(
  Map<String, Object?> args,
) {
  final input = args['input']! as String;
  final query = (args['query']! as String).trim().toLowerCase();
  final limit = args['limit']! as int;
  if (query.isEmpty) return const [];

  final root = jsonDecode(input);
  final results = <JsonExplorerSearchResult>[];
  _visitForSearch(root, const [], query, limit, results);
  return results;
}

void _visitForSearch(
  Object? value,
  List<Object> pathSegments,
  String query,
  int limit,
  List<JsonExplorerSearchResult> results,
) {
  if (results.length >= limit) return;

  final path = jsonExplorerPath(pathSegments);
  final key = pathSegments.isEmpty ? r'$' : pathSegments.last.toString();
  final preview = jsonExplorerPreview(value);
  final haystack = '$path $key $preview ${typeLabel(value)}'.toLowerCase();
  if (haystack.contains(query)) {
    results.add(
      JsonExplorerSearchResult(
        pathSegments: pathSegments,
        parsedSegments: const [],
        path: path,
        label: key,
        preview: preview,
        type: jsonExplorerTypeOf(value),
      ),
    );
  }

  if (value is Map) {
    for (final entry in value.entries) {
      _visitForSearch(
        entry.value,
        [...pathSegments, entry.key.toString()],
        query,
        limit,
        results,
      );
      if (results.length >= limit) return;
    }
  } else if (value is List) {
    for (var index = 0; index < value.length; index++) {
      _visitForSearch(
        value[index],
        [...pathSegments, index],
        query,
        limit,
        results,
      );
      if (results.length >= limit) return;
    }
  } else if (value is String &&
      value.length <= jsonExplorerStringJsonSoftLimit) {
    final parsed = _tryParseStringJson(value);
    if (parsed != null) {
      _visitParsedStringForSearch(
        parsed,
        pathSegments,
        const [],
        query,
        limit,
        results,
      );
    }
  }
}

void _visitParsedStringForSearch(
  Object? value,
  List<Object> realPathSegments,
  List<Object> parsedSegments,
  String query,
  int limit,
  List<JsonExplorerSearchResult> results,
) {
  if (results.length >= limit) return;

  final virtualPath =
      '${jsonExplorerPath(realPathSegments)} -> parsed ${jsonExplorerPath(parsedSegments)}';
  final key =
      parsedSegments.isEmpty ? 'parsed' : parsedSegments.last.toString();
  final preview = jsonExplorerPreview(value);
  final haystack =
      '$virtualPath $key $preview ${typeLabel(value)}'.toLowerCase();
  if (haystack.contains(query)) {
    results.add(
      JsonExplorerSearchResult(
        pathSegments: realPathSegments,
        parsedSegments: parsedSegments,
        path: virtualPath,
        label: key,
        preview: preview,
        type: jsonExplorerTypeOf(value),
      ),
    );
  }

  if (value is Map) {
    for (final entry in value.entries) {
      _visitParsedStringForSearch(
        entry.value,
        realPathSegments,
        [...parsedSegments, entry.key.toString()],
        query,
        limit,
        results,
      );
      if (results.length >= limit) return;
    }
  } else if (value is List) {
    for (var index = 0; index < value.length; index++) {
      _visitParsedStringForSearch(
        value[index],
        realPathSegments,
        [...parsedSegments, index],
        query,
        limit,
        results,
      );
      if (results.length >= limit) return;
    }
  }
}

List<JsonExplorerPathResult> _evaluateJsonPathSync(Map<String, Object?> args) {
  final input = args['input']! as String;
  final expression = (args['expression']! as String).trim();
  final limit = args['limit']! as int;
  if (expression.isEmpty) return const [];

  final root = jsonDecode(input);
  final path = JsonPath(expression);
  return path.read(root).take(limit).map((match) {
    final pathText = match.path;
    return JsonExplorerPathResult(
      pathSegments: _parseNormalizedJsonPath(pathText),
      path: pathText,
      preview: jsonExplorerPreview(match.value),
      value: match.value,
      type: jsonExplorerTypeOf(match.value),
    );
  }).toList();
}

List<Object> _parseNormalizedJsonPath(String path) {
  if (path == r'$') return const [];
  final segments = <Object>[];
  var index = 1;
  while (index < path.length) {
    if (path[index] != '[') break;
    final close = _findSegmentClose(path, index);
    if (close == -1) break;
    final content = path.substring(index + 1, close);
    if (content.startsWith("'") && content.endsWith("'")) {
      segments.add(_unescapePathName(content.substring(1, content.length - 1)));
    } else {
      final parsed = int.tryParse(content);
      if (parsed == null) break;
      segments.add(parsed);
    }
    index = close + 1;
  }
  return segments;
}

int _findSegmentClose(String path, int openIndex) {
  var escaped = false;
  var quoted = false;
  for (var i = openIndex + 1; i < path.length; i++) {
    final char = path[i];
    if (escaped) {
      escaped = false;
      continue;
    }
    if (char == r'\') {
      escaped = true;
      continue;
    }
    if (char == "'") quoted = !quoted;
    if (char == ']' && !quoted) return i;
  }
  return -1;
}

String _unescapePathName(String input) {
  return input
      .replaceAll(r"\'", "'")
      .replaceAll(r'\t', '\t')
      .replaceAll(r'\r', '\r')
      .replaceAll(r'\n', '\n')
      .replaceAll(r'\f', '\f')
      .replaceAll(r'\b', '\b')
      .replaceAll(r'\\', r'\');
}

Object? _tryParseStringJson(String value) {
  final trimmed = value.trim();
  if (!_startsLikeJsonContainer(trimmed)) return null;
  try {
    final decoded = jsonDecode(trimmed);
    if (decoded is Map || decoded is List) return decoded;
  } catch (_) {
    return null;
  }
  return null;
}

bool _startsLikeJsonContainer(String value) {
  return (value.startsWith('{') && value.endsWith('}')) ||
      (value.startsWith('[') && value.endsWith(']'));
}

bool _looksLikeHexColor(String input) {
  return RegExp(r'^#?(?:[0-9a-fA-F]{3}|[0-9a-fA-F]{6})$').hasMatch(input);
}

String _normalizeHexColor(String input) {
  var hex = input.startsWith('#') ? input.substring(1) : input;
  if (hex.length == 3) {
    hex = hex.split('').map((char) => '$char$char').join();
  }
  return '#${hex.toUpperCase()}';
}

bool _looksLikeImageUrl(String path) {
  final lower = path.toLowerCase();
  return lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg') ||
      lower.endsWith('.gif') ||
      lower.endsWith('.webp') ||
      lower.endsWith('.bmp');
}

JsonExplorerTimestampInsight? _timestampInsightForString(String value) {
  if (!RegExp(r'^\d{10}(\d{3})?$').hasMatch(value)) return null;
  final parsed = int.tryParse(value);
  if (parsed == null) return null;
  return _timestampInsightForInt(parsed, rawValue: value);
}

JsonExplorerTimestampInsight? _timestampInsightForNumber(num value) {
  if (!value.isFinite || value % 1 != 0) return null;
  final rawValue = value is int ? value.toString() : value.toStringAsFixed(0);
  return _timestampInsightForInt(value.toInt(), rawValue: rawValue);
}

JsonExplorerTimestampInsight? _timestampInsightForInt(
  int value, {
  required String rawValue,
}) {
  final unit = value >= 1000000000000 ? 'milliseconds' : 'seconds';
  final milliseconds = unit == 'milliseconds' ? value : value * 1000;
  final min = DateTime.utc(2000).millisecondsSinceEpoch;
  final max = DateTime.utc(2100).millisecondsSinceEpoch;
  if (milliseconds < min || milliseconds > max) return null;

  final utc = DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);
  return JsonExplorerTimestampInsight(
    rawValue: rawValue,
    unit: unit,
    utcIso: utc.toIso8601String(),
    localIso: utc.toLocal().toIso8601String(),
  );
}

class _JsonStatsBuilder {
  int nodes = 0;
  int objects = 0;
  int arrays = 0;
  int scalars = 0;
  int maxDepth = 0;

  void visit(Object? value, [int depth = 0]) {
    nodes++;
    if (depth > maxDepth) maxDepth = depth;
    if (value is Map) {
      objects++;
      for (final child in value.values) {
        visit(child, depth + 1);
      }
    } else if (value is List) {
      arrays++;
      for (final child in value) {
        visit(child, depth + 1);
      }
    } else {
      scalars++;
    }
  }

  JsonExplorerStats build() {
    return JsonExplorerStats(
      nodes: nodes,
      objects: objects,
      arrays: arrays,
      scalars: scalars,
      maxDepth: maxDepth,
    );
  }
}
