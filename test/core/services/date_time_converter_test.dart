import 'package:bitkit/core/services/date_time_converter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const converter = DateTimeConverter();

  group('DateTimeConverter', () {
    setUpAll(() async {
      await initializeDateFormatting('en');
    });

    test('converts 10 digit unix seconds', () {
      final result = converter.convert(
        '1704067200',
        locale: 'en',
        now: DateTime.fromMillisecondsSinceEpoch(1704067200000, isUtc: true),
      );

      expect(result.iso8601Utc, '2024-01-01T00:00:00.000Z');
      expect(result.timestampMs, '1704067200000');
      expect(result.timestampSeconds, '1704067200.0');
      expect(result.relative.unit, RelativeTimeUnit.seconds);
      expect(result.relative.value, 0);
    });

    test('converts 13 digit unix milliseconds', () {
      final result = converter.convert(
        '1704067200000',
        locale: 'en',
        now: DateTime.fromMillisecondsSinceEpoch(1704067200000, isUtc: true),
      );

      expect(result.iso8601Utc, '2024-01-01T00:00:00.000Z');
      expect(result.timestampMs, '1704067200000');
    });

    test('parses ISO strings', () {
      final result = converter.convert(
        '2024-01-01T00:00:00Z',
        locale: 'en',
        now: DateTime.utc(2024, 1, 1, 1),
      );

      expect(result.iso8601Utc, '2024-01-01T00:00:00.000Z');
      expect(result.dayOfWeek, isNotEmpty);
      expect(result.relative.isPast, isTrue);
      expect(result.relative.unit, RelativeTimeUnit.hours);
    });

    test('throws for invalid input', () {
      expect(
        () => converter.convert('not-a-date', locale: 'en'),
        throwsFormatException,
      );
    });
  });
}
