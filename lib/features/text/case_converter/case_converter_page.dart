import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class CaseConverterPage extends StatefulWidget {
  const CaseConverterPage({super.key});

  @override
  State<CaseConverterPage> createState() => _CaseConverterPageState();
}

class _CaseConverterPageState extends State<CaseConverterPage> {
  final _controller = TextEditingController();

  // Split text into words, handling camelCase, PascalCase, separators, etc.
  List<String> _splitToWords(String input) {
    // Replace separators with spaces, then split on camelCase boundaries
    final spaced =
        input
            .replaceAll(RegExp(r'[_\-\.\s]+'), ' ')
            .replaceAll(RegExp(r'([a-z])([A-Z])'), r'$1 $2')
            .replaceAll(RegExp(r'([A-Z]+)([A-Z][a-z])'), r'$1 $2')
            .trim();
    return spaced.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  }

  String _toUpperCase(List<String> words) => words.join(' ').toUpperCase();

  String _toLowerCase(List<String> words) => words.join(' ').toLowerCase();

  String _toTitleCase(List<String> words) => words
      .map(
        (w) =>
            w.isEmpty
                ? ''
                : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
      )
      .join(' ');

  String _toCamelCase(List<String> words) {
    if (words.isEmpty) return '';
    return words.first.toLowerCase() +
        words
            .skip(1)
            .map(
              (w) =>
                  w.isEmpty
                      ? ''
                      : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
            )
            .join();
  }

  String _toPascalCase(List<String> words) =>
      words
          .map(
            (w) =>
                w.isEmpty
                    ? ''
                    : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}',
          )
          .join();

  String _toSnakeCase(List<String> words) =>
      words.map((w) => w.toLowerCase()).join('_');

  String _toKebabCase(List<String> words) =>
      words.map((w) => w.toLowerCase()).join('-');

  String _toConstantCase(List<String> words) =>
      words.map((w) => w.toUpperCase()).join('_');

  String _toDotCase(List<String> words) =>
      words.map((w) => w.toLowerCase()).join('.');

  void _copyToClipboard(String text) {
    final l10n = AppLocalizations.of(context)!;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.copiedToClipboard),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildResultCard(String label, String value, IconData icon) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => _copyToClipboard(value),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.copy,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SelectableText(
                value.isEmpty ? '-' : value,
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 14,
                  color:
                      value.isEmpty
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final input = _controller.text;
    final words = _splitToWords(input);

    return ToolScaffold(
      title: l10n.toolCaseConverter,
      icon: Icons.text_fields,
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
                            color: theme.colorScheme.primary,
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
                      maxLines: 4,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintTextToConvert,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.labelConversions,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _CaseSummaryChip(
                  label: 'Words',
                  value: words.length.toString(),
                ),
                _CaseSummaryChip(
                  label: 'Chars',
                  value: input.length.toString(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildResultCard(
                  'UPPER CASE',
                  _toUpperCase(words),
                  Icons.arrow_upward,
                ),
                _buildResultCard(
                  'lower case',
                  _toLowerCase(words),
                  Icons.arrow_downward,
                ),
                _buildResultCard(
                  'Title Case',
                  _toTitleCase(words),
                  Icons.title,
                ),
                _buildResultCard(
                  'camelCase',
                  _toCamelCase(words),
                  Icons.format_align_left,
                ),
                _buildResultCard(
                  'PascalCase',
                  _toPascalCase(words),
                  Icons.format_align_center,
                ),
                _buildResultCard(
                  'snake_case',
                  _toSnakeCase(words),
                  Icons.water,
                ),
                _buildResultCard(
                  'kebab-case',
                  _toKebabCase(words),
                  Icons.kebab_dining,
                ),
                _buildResultCard(
                  'CONSTANT_CASE',
                  _toConstantCase(words),
                  Icons.vertical_align_top,
                ),
                _buildResultCard('dot.case', _toDotCase(words), Icons.circle),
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

class _CaseSummaryChip extends StatelessWidget {
  final String label;
  final String value;

  const _CaseSummaryChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSecondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
