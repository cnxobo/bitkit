import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/code_string_extractor.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:go_router/go_router.dart';

class CodeStringExtractorPage extends StatefulWidget {
  final String? initialInput;

  const CodeStringExtractorPage({super.key, this.initialInput});

  @override
  State<CodeStringExtractorPage> createState() =>
      _CodeStringExtractorPageState();
}

class _CodeStringExtractorPageState extends State<CodeStringExtractorPage> {
  static const _extractor = CodeStringExtractor();

  String _input = '';
  CodeExtractionResult _result = const CodeExtractionResult(
    text: '',
    segmentCount: 0,
    kind: ExtractedContentKind.text,
  );

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant CodeStringExtractorPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    _applyInitialInput();
  }

  void _applyInitialInput() {
    _input = widget.initialInput ?? '';
    _result = _extractor.extract(_input);
  }

  void _extract() {
    setState(() {
      _result = _extractor.extract(_input);
    });
  }

  void _openFormatter(BuildContext context, String routePath) {
    final encoded = Uri.encodeQueryComponent(_result.text);
    context.go('$routePath?prefill=$encoded');
  }

  String _kindLabel(AppLocalizations l10n, ExtractedContentKind kind) {
    switch (kind) {
      case ExtractedContentKind.json:
        return l10n.extractorKindJson;
      case ExtractedContentKind.sql:
        return l10n.extractorKindSql;
      case ExtractedContentKind.xml:
        return l10n.extractorKindXml;
      case ExtractedContentKind.text:
        return l10n.extractorKindText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 860;

    final inputPanel = InputPanel(
      label: l10n.extractorSourceLabel,
      hint: l10n.extractorSourceHint,
      value: _input,
      onChanged: (value) {
        _input = value;
        _extract();
      },
      maxLines: 14,
      toolbar: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PasteButton(
            onPasted: (value) {
              setState(() {
                _input = value;
                _result = _extractor.extract(_input);
              });
            },
          ),
          ClearButton(
            onCleared: () {
              setState(() {
                _input = '';
                _result = const CodeExtractionResult(
                  text: '',
                  segmentCount: 0,
                  kind: ExtractedContentKind.text,
                );
              });
            },
          ),
        ],
      ),
    );

    final outputPanel = OutputPanel(
      label: l10n.extractorOutputLabel,
      value: _result.text,
      placeholder: l10n.extractorOutputPlaceholder,
      maxLines: 14,
      toolbar: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CopyButton(text: _result.text),
          ShareButton(text: _result.text),
        ],
      ),
    );

    return ToolScaffold(
      title: l10n.toolCodeExtractor,
      icon: Icons.cleaning_services_outlined,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _ExtractorChip(
                      label: l10n.extractorDetectedKind,
                      value: _kindLabel(l10n, _result.kind),
                      color: theme.palette.accentContainer,
                      foregroundColor: theme.palette.onAccentContainer,
                    ),
                    _ExtractorChip(
                      label: l10n.extractorSegments,
                      value: _result.segmentCount.toString(),
                      color: theme.palette.secondaryContainer,
                      foregroundColor: theme.palette.onSecondaryContainer,
                    ),
                    _ExtractorChip(
                      label: l10n.extractorMode,
                      value:
                          _result.usedQuotedExtraction
                              ? l10n.extractorModeQuoted
                              : l10n.extractorModeRaw,
                      color: theme.palette.secondaryContainer,
                      foregroundColor: theme.palette.onSecondaryContainer,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            isWide
                ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: inputPanel),
                    const SizedBox(width: 16),
                    Expanded(child: outputPanel),
                  ],
                )
                : Column(
                  children: [
                    inputPanel,
                    const SizedBox(height: 16),
                    outputPanel,
                  ],
                ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.extractorActionsTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        FilledButton.icon(
                          onPressed:
                              _result.text.isEmpty
                                  ? null
                                  : () => _openFormatter(
                                    context,
                                    '/formatters/json',
                                  ),
                          icon: const Icon(Icons.data_object),
                          label: Text(l10n.extractorOpenJsonFormatter),
                        ),
                        OutlinedButton.icon(
                          onPressed:
                              _result.text.isEmpty
                                  ? null
                                  : () => _openFormatter(
                                    context,
                                    '/formatters/sql',
                                  ),
                          icon: const Icon(Icons.storage),
                          label: Text(l10n.extractorOpenSqlFormatter),
                        ),
                      ],
                    ),
                    if (_result.warnings.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        l10n.extractorWarnings(_result.warnings.length),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.palette.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExtractorChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color foregroundColor;

  const _ExtractorChip({
    required this.label,
    required this.value,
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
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
