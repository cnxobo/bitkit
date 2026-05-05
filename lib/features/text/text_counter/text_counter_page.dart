import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class TextCounterPage extends StatefulWidget {
  const TextCounterPage({super.key});

  @override
  State<TextCounterPage> createState() => _TextCounterPageState();
}

class _TextCounterPageState extends State<TextCounterPage> {
  final _controller = TextEditingController();

  int get _charCount => _controller.text.length;
  int get _charCountNoSpaces =>
      _controller.text.replaceAll(RegExp(r'\s'), '').length;
  int get _wordCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  int get _lineCount {
    if (_controller.text.isEmpty) return 0;
    return '\n'.allMatches(_controller.text).length + 1;
  }

  int get _sentenceCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return RegExp(r'[.!?]+').allMatches(text).length;
  }

  int get _paragraphCount {
    final text = _controller.text.trim();
    if (text.isEmpty) return 0;
    return text
        .split(RegExp(r'\n\s*\n'))
        .where((p) => p.trim().isNotEmpty)
        .length;
  }

  String get _readingTime {
    final minutes = (_wordCount / 200).ceil();
    final l10n = AppLocalizations.of(context)!;
    if (minutes < 1) return l10n.readingTimeLessThanMinute;
    return l10n.readingTimeMinutes(minutes);
  }

  Widget _buildStatCard(String label, String value, IconData icon) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: theme.palette.accent),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.palette.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.palette.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return ToolScaffold(
      title: l10n.toolTextCounter,
      icon: Icons.calculate_outlined,
      actions: [
        ClearButton(onCleared: () => setState(() => _controller.clear())),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.inputLabel,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            setState(() => _controller.text = v);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      onChanged: (_) => setState(() {}),
                      maxLines: 10,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintTypeOrPasteText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.labelStatistics,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.palette.accent,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _CounterSummaryChip(
                  label: l10n.labelWords,
                  value: _wordCount.toString(),
                ),
                _CounterSummaryChip(
                  label: l10n.labelReadingTime,
                  value: _readingTime,
                ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 500 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1.4,
              children: [
                _buildStatCard(
                  l10n.labelCharacters,
                  _charCount.toString(),
                  Icons.text_fields,
                ),
                _buildStatCard(
                  l10n.labelNoSpaces,
                  _charCountNoSpaces.toString(),
                  Icons.space_bar,
                ),
                _buildStatCard(
                  l10n.labelWords,
                  _wordCount.toString(),
                  Icons.segment,
                ),
                _buildStatCard(
                  l10n.labelLines,
                  _lineCount.toString(),
                  Icons.format_line_spacing,
                ),
                _buildStatCard(
                  l10n.labelSentences,
                  _sentenceCount.toString(),
                  Icons.short_text,
                ),
                _buildStatCard(
                  l10n.labelParagraphs,
                  _paragraphCount.toString(),
                  Icons.article_outlined,
                ),
                _buildStatCard(
                  l10n.labelReadingTime,
                  _readingTime,
                  Icons.schedule,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _CounterSummaryChip extends StatelessWidget {
  final String label;
  final String value;

  const _CounterSummaryChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.palette.accentContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.palette.onAccentContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.palette.onAccentContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
