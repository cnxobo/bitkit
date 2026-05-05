import 'dart:async';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:intl/intl.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/date_time_converter.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class DateTimePage extends StatefulWidget {
  final String? initialInput;

  const DateTimePage({super.key, this.initialInput});

  @override
  State<DateTimePage> createState() => _DateTimePageState();
}

class _DateTimePageState extends State<DateTimePage> {
  static const _converter = DateTimeConverter();

  String _input = '';
  List<_DateTimeResult> _results = [];
  String? _error;
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _convert();
      });
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void didUpdateWidget(covariant DateTimePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _convert();
      });
    } else {
      setState(() {
        _results = [];
        _error = null;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _convert() {
    final l10n = AppLocalizations.of(context)!;
    if (_input.trim().isEmpty) {
      setState(() {
        _results = [];
        _error = null;
      });
      return;
    }
    try {
      final locale = Localizations.localeOf(context).toString();
      final result = _converter.convert(_input, locale: locale, now: _now);

      setState(() {
        _results = [
          _DateTimeResult(l10n.labelIso8601, result.iso8601Utc),
          _DateTimeResult(l10n.labelDate, result.formattedDate),
          _DateTimeResult(l10n.labelTime, result.formattedTime),
          _DateTimeResult(l10n.labelDayOfWeek, result.dayOfWeek),
          _DateTimeResult(l10n.labelRelative, _relativeTime(result.relative)),
          _DateTimeResult(l10n.labelTimestampMs, result.timestampMs),
          _DateTimeResult(l10n.labelTimestampSeconds, result.timestampSeconds),
        ];
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = l10n.errorInvalidDateTime;
        _results = [];
      });
    }
  }

  String _relativeTime(RelativeTimeResult relative) {
    final l10n = AppLocalizations.of(context)!;
    final suffix = relative.isPast ? l10n.relativeAgo : l10n.relativeFromNow;

    switch (relative.unit) {
      case RelativeTimeUnit.seconds:
        return l10n.relativeSeconds(relative.value, suffix);
      case RelativeTimeUnit.minutes:
        return l10n.relativeMinutes(relative.value, suffix);
      case RelativeTimeUnit.hours:
        return l10n.relativeHours(relative.value, suffix);
      case RelativeTimeUnit.days:
        return l10n.relativeDays(relative.value, suffix);
      case RelativeTimeUnit.months:
        return l10n.relativeMonths(relative.value, suffix);
      case RelativeTimeUnit.years:
        return l10n.relativeYears(relative.value, suffix);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ToolScaffold(
      title: l10n.toolDateTime,
      icon: Icons.access_time,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current time display
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      l10n.labelCurrentTime,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.palette.accent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      DateFormat.yMMMMd().add_Hms().format(_now),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_now.millisecondsSinceEpoch}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        color: theme.palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Input
            InputPanel(
              label: l10n.inputLabel,
              hint: l10n.hintDateTimeInput,
              value: _input,
              onChanged: (v) {
                setState(() => _input = v);
                _convert();
              },
              maxLines: 3,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasteButton(
                    onPasted: (v) {
                      setState(() => _input = v);
                      _convert();
                    },
                  ),
                  ClearButton(
                    onCleared: () {
                      setState(() {
                        _input = '';
                        _results = [];
                        _error = null;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Error
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.palette.dangerContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(
                    color: theme.palette.onDangerContainer,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                ),
              ),
            // Results
            ..._results.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    dense: true,
                    title: Text(
                      r.label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.palette.accent,
                      ),
                    ),
                    subtitle: SelectableText(
                      r.value,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                    ),
                    trailing: CopyButton(text: r.value),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DateTimeResult {
  final String label;
  final String value;
  _DateTimeResult(this.label, this.value);
}
