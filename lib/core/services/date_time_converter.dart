import 'package:intl/intl.dart';

enum RelativeTimeUnit { seconds, minutes, hours, days, months, years }

class RelativeTimeResult {
  final int value;
  final RelativeTimeUnit unit;
  final bool isPast;

  const RelativeTimeResult({
    required this.value,
    required this.unit,
    required this.isPast,
  });
}

class DateTimeConversionResult {
  final DateTime dateTime;
  final String iso8601Utc;
  final String formattedDate;
  final String formattedTime;
  final String dayOfWeek;
  final String timestampMs;
  final String timestampSeconds;
  final RelativeTimeResult relative;

  const DateTimeConversionResult({
    required this.dateTime,
    required this.iso8601Utc,
    required this.formattedDate,
    required this.formattedTime,
    required this.dayOfWeek,
    required this.timestampMs,
    required this.timestampSeconds,
    required this.relative,
  });
}

class DateTimeConverter {
  const DateTimeConverter();

  DateTimeConversionResult convert(
    String input, {
    required String locale,
    DateTime? now,
  }) {
    final dateTime = parse(input);
    return DateTimeConversionResult(
      dateTime: dateTime,
      iso8601Utc: dateTime.toUtc().toIso8601String(),
      formattedDate: DateFormat.yMMMMd(locale).format(dateTime),
      formattedTime: DateFormat.Hms(locale).format(dateTime),
      dayOfWeek: DateFormat.EEEE(locale).format(dateTime),
      timestampMs: dateTime.millisecondsSinceEpoch.toString(),
      timestampSeconds: (dateTime.millisecondsSinceEpoch / 1000).toString(),
      relative: _relativeTime(dateTime, now ?? DateTime.now()),
    );
  }

  DateTime parse(String input) {
    final trimmed = input.trim();
    final numeric = num.tryParse(trimmed);
    if (numeric != null) {
      final absValue = numeric.abs();
      final isMilliseconds = absValue >= 1e11;
      final ms = isMilliseconds ? numeric.toInt() : (numeric * 1000).toInt();
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true).toLocal();
    }
    return DateTime.parse(trimmed);
  }

  RelativeTimeResult _relativeTime(DateTime dateTime, DateTime now) {
    final diff = dateTime.difference(now);
    final absDiff = diff.abs();

    if (absDiff.inSeconds < 60) {
      return RelativeTimeResult(
        value: absDiff.inSeconds,
        unit: RelativeTimeUnit.seconds,
        isPast: diff.isNegative,
      );
    }
    if (absDiff.inMinutes < 60) {
      return RelativeTimeResult(
        value: absDiff.inMinutes,
        unit: RelativeTimeUnit.minutes,
        isPast: diff.isNegative,
      );
    }
    if (absDiff.inHours < 24) {
      return RelativeTimeResult(
        value: absDiff.inHours,
        unit: RelativeTimeUnit.hours,
        isPast: diff.isNegative,
      );
    }
    if (absDiff.inDays < 30) {
      return RelativeTimeResult(
        value: absDiff.inDays,
        unit: RelativeTimeUnit.days,
        isPast: diff.isNegative,
      );
    }
    if (absDiff.inDays < 365) {
      return RelativeTimeResult(
        value: absDiff.inDays ~/ 30,
        unit: RelativeTimeUnit.months,
        isPast: diff.isNegative,
      );
    }
    return RelativeTimeResult(
      value: absDiff.inDays ~/ 365,
      unit: RelativeTimeUnit.years,
      isPast: diff.isNegative,
    );
  }
}
