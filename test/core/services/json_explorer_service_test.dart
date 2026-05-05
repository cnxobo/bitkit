import 'package:bitkit/core/services/json_explorer_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const service = JsonExplorerService();

  group('JsonExplorerService', () {
    test('parses JSON and computes stats', () {
      final result = service.parse(
        '{"user":{"name":"Ada","active":true},"items":[1,2]}',
      );

      expect(result.stats.nodes, 7);
      expect(result.stats.objects, 2);
      expect(result.stats.arrays, 1);
      expect(result.stats.maxDepth, 2);
    });

    test('formats JSONPath from path segments', () {
      expect(
        service.formatPath(['user', 'items', 0, "display'name"]),
        r"$['user']['items'][0]['display\'name']",
      );
    });

    test('gets children and values by path', () {
      final result = service.parse('{"users":[{"name":"Ada"}]}');
      final users = service.valueAt(result.root, ['users']);
      final children = service.childrenOf(users, ['users']);

      expect(children.single.key, 0);
      expect(service.valueAt(result.root, ['users', 0, 'name']), 'Ada');
    });

    test('gets child count and child by index lazily', () {
      final result = service.parse('{"users":[{"name":"Ada"},{"name":"Lin"}]}');
      final users = service.valueAt(result.root, ['users']);

      expect(service.childCountOf(users), 2);

      final child = service.childAt(users, ['users'], 1);
      expect(child?.key, 1);
      expect(child?.pathSegments, ['users', 1]);
      expect(child?.value, {'name': 'Lin'});
    });

    test('detects and parses stringified JSON on demand', () {
      const value = '{"role":"admin","flags":[true]}';

      expect(service.looksLikeStringifiedJson(value), isTrue);
      final parsed = service.parseStringifiedJson(value) as Map;

      expect(parsed['role'], 'admin');
      expect(
        service.insightFor(value).kind,
        JsonExplorerInsightKind.jsonString,
      );
    });

    test('searches real and stringified JSON values with a limit', () async {
      final input = '{"payload":"{\\"user\\":{\\"name\\":\\"Ada\\"}}"}';

      final results = await service.searchAsync(input, 'Ada', limit: 10);

      expect(results, isNotEmpty);
      expect(results.any((result) => result.isStringifiedJsonResult), isTrue);
    });

    test('evaluates JSONPath and returns path segments', () async {
      final results = await service.evaluateJsonPathAsync(
        '{"users":[{"name":"Ada"}]}',
        r'$.users[0].name',
      );

      expect(results.single.value, 'Ada');
      expect(results.single.pathSegments, ['users', 0, 'name']);
    });

    test('detects rich value insights', () {
      expect(
        service.insightFor('https://example.com/image.png').kind,
        JsonExplorerInsightKind.imageUrl,
      );
      expect(service.insightFor('#abc').kind, JsonExplorerInsightKind.color);
      expect(
        service.insightFor('2026-04-30T08:30:00Z').kind,
        JsonExplorerInsightKind.dateTime,
      );
    });

    test('detects epoch timestamps without changing numeric type', () {
      final millis = service.insightFor(1749456432000);
      final seconds = service.insightFor(1749456432);
      final smallNumber = service.insightFor(42);
      final stringTimestamp = service.insightFor('1749456432000');

      expect(millis.kind, JsonExplorerInsightKind.number);
      expect(millis.timestamp?.unit, 'milliseconds');
      expect(millis.timestamp?.rawValue, '1749456432000');
      expect(millis.timestamp?.utcIso, startsWith('2025-06-09T'));

      expect(seconds.timestamp?.unit, 'seconds');
      expect(seconds.timestamp?.utcIso, startsWith('2025-06-09T'));

      expect(smallNumber.timestamp, isNull);
      expect(stringTimestamp.kind, JsonExplorerInsightKind.text);
      expect(stringTimestamp.timestamp?.unit, 'milliseconds');
    });
  });
}
