import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class RegexTesterPage extends StatefulWidget {
  const RegexTesterPage({super.key});

  @override
  State<RegexTesterPage> createState() => _RegexTesterPageState();
}

class _RegexTesterPageState extends State<RegexTesterPage> {
  final _patternController = TextEditingController();
  final _testStringController = TextEditingController();
  bool _caseInsensitive = false;
  bool _multiline = false;
  bool _dotAll = false;

  RegExp? _regex;
  String? _error;
  List<RegExpMatch> _matches = [];

  void _evaluate() {
    final pattern = _patternController.text;
    final testString = _testStringController.text;

    if (pattern.isEmpty) {
      setState(() {
        _regex = null;
        _error = null;
        _matches = [];
      });
      return;
    }

    try {
      final regex = RegExp(
        pattern,
        caseSensitive: !_caseInsensitive,
        multiLine: _multiline,
        dotAll: _dotAll,
      );
      final matches = regex.allMatches(testString).toList();
      setState(() {
        _regex = regex;
        _error = null;
        _matches = matches;
      });
    } catch (e) {
      setState(() {
        _regex = null;
        _error = e.toString();
        _matches = [];
      });
    }
  }

  List<TextSpan> _buildHighlightedSpans() {
    final text = _testStringController.text;
    if (_matches.isEmpty || text.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      return [
        TextSpan(
          text: text.isEmpty ? l10n.messageRegexPreviewPlaceholder : text,
        ),
      ];
    }

    final theme = Theme.of(context);
    final spans = <TextSpan>[];
    int lastEnd = 0;

    for (final match in _matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      spans.add(
        TextSpan(
          text: text.substring(match.start, match.end),
          style: TextStyle(
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.3),
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      lastEnd = match.end;
    }
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasPattern = _patternController.text.isNotEmpty;
    final hasError = _error != null;

    return ToolScaffold(
      title: l10n.toolRegexTester,
      icon: Icons.code,
      actions: [
        ClearButton(
          onCleared: () {
            _patternController.clear();
            _testStringController.clear();
            setState(() {
              _regex = null;
              _error = null;
              _matches = [];
            });
          },
        ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _RegexStatusChip(
                  label:
                      hasError
                          ? l10n.errorInvalidInput
                          : hasPattern
                          ? l10n.matchCount(_matches.length)
                          : l10n.labelPattern,
                  icon:
                      hasError
                          ? Icons.error_outline
                          : hasPattern
                          ? Icons.check_circle_outline
                          : Icons.code,
                  color:
                      hasError
                          ? theme.colorScheme.errorContainer
                          : hasPattern
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHigh,
                  foregroundColor:
                      hasError
                          ? theme.colorScheme.onErrorContainer
                          : hasPattern
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurface,
                ),
                _RegexStatusChip(
                  label: l10n.resultCount(_matches.length),
                  icon: Icons.rule_folder_outlined,
                  color: theme.colorScheme.secondaryContainer,
                  foregroundColor: theme.colorScheme.onSecondaryContainer,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.labelPattern,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            _patternController.text = v;
                            _evaluate();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _patternController,
                      onChanged: (_) => _evaluate(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintRegexPattern,
                        prefixText: '/ ',
                        suffixText: '/',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.labelOptions,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilterChip(
                          label: Text(l10n.labelRegexCaseInsensitive),
                          selected: _caseInsensitive,
                          onSelected: (v) {
                            setState(() => _caseInsensitive = v);
                            _evaluate();
                          },
                        ),
                        FilterChip(
                          label: Text(l10n.labelRegexMultiline),
                          selected: _multiline,
                          onSelected: (v) {
                            setState(() => _multiline = v);
                            _evaluate();
                          },
                        ),
                        FilterChip(
                          label: Text(l10n.labelRegexDotAll),
                          selected: _dotAll,
                          onSelected: (v) {
                            setState(() => _dotAll = v);
                            _evaluate();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.labelTestString,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            _testStringController.text = v;
                            _evaluate();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _testStringController,
                      onChanged: (_) => _evaluate(),
                      maxLines: 6,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintRegexTestString,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (_error != null)
              _FeedbackCard(
                color: theme.colorScheme.errorContainer,
                foregroundColor: theme.colorScheme.onErrorContainer,
                icon: Icons.error_outline,
                title: l10n.errorInvalidInput,
                child: SelectableText(
                  _error!,
                  style: TextStyle(
                    color: theme.colorScheme.onErrorContainer,
                    fontFamily: 'monospace',
                    fontSize: 12,
                  ),
                ),
              ),

            if (_error == null && _regex != null) ...[
              _FeedbackCard(
                color: theme.colorScheme.surfaceContainerHigh,
                foregroundColor: theme.colorScheme.onSurface,
                icon: Icons.find_in_page_outlined,
                title: l10n.labelMatchPreview,
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 13,
                      color: theme.colorScheme.onSurface,
                    ),
                    children: _buildHighlightedSpans(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (_matches.isNotEmpty)
                ...List.generate(_matches.length, (index) {
                  final match = _matches[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '#${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: theme.colorScheme.onPrimaryContainer,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '[${match.start}:${match.end}]',
                                style: TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 12,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const Spacer(),
                              CopyButton(text: match.group(0) ?? ''),
                            ],
                          ),
                          const SizedBox(height: 6),
                          SelectableText(
                            match.group(0) ?? '',
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                            ),
                          ),
                          if (match.groupCount > 0) ...[
                            const SizedBox(height: 6),
                            Text(
                              l10n.labelGroups,
                              style: TextStyle(
                                fontSize: 11,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            ...List.generate(match.groupCount, (gi) {
                              final groupVal = match.group(gi + 1);
                              return Padding(
                                padding: const EdgeInsets.only(left: 8, top: 2),
                                child: SelectableText(
                                  '  \\${gi + 1}: ${groupVal ?? '(null)'}',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }),
                          ],
                        ],
                      ),
                    ),
                  );
                }),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _patternController.dispose();
    _testStringController.dispose();
    super.dispose();
  }
}

class _RegexStatusChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color foregroundColor;

  const _RegexStatusChip({
    required this.label,
    required this.icon,
    required this.color,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: foregroundColor),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  final Color color;
  final Color foregroundColor;
  final IconData icon;
  final String title;
  final Widget child;

  const _FeedbackCard({
    required this.color,
    required this.foregroundColor,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: foregroundColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
