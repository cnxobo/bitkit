import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:diff_match_patch/diff_match_patch.dart'
    show DiffMatchPatch, Diff, DIFF_EQUAL, DIFF_INSERT, DIFF_DELETE;

class DiffViewerPage extends StatefulWidget {
  const DiffViewerPage({super.key});

  @override
  State<DiffViewerPage> createState() => _DiffViewerPageState();
}

class _DiffViewerPageState extends State<DiffViewerPage> {
  final _textAController = TextEditingController();
  final _textBController = TextEditingController();
  bool _showUnified = true;
  List<Diff>? _diffs;

  void _computeDiff() {
    final textA = _textAController.text;
    final textB = _textBController.text;

    if (textA.isEmpty && textB.isEmpty) {
      setState(() {
        _diffs = null;
      });
      return;
    }

    final dmpInstance = DiffMatchPatch();
    final diffs = dmpInstance.diff(textA, textB);
    setState(() {
      _diffs = diffs;
    });
  }

  int get _insertCount =>
      _diffs?.where((diff) => diff.operation == DIFF_INSERT).length ?? 0;

  int get _deleteCount =>
      _diffs?.where((diff) => diff.operation == DIFF_DELETE).length ?? 0;

  List<TextSpan> _buildUnifiedSpans() {
    if (_diffs == null) return [];
    final theme = Theme.of(context);
    final spans = <TextSpan>[];

    for (final diff in _diffs!) {
      switch (diff.operation) {
        case DIFF_EQUAL:
          spans.add(TextSpan(text: diff.text));
        case DIFF_INSERT:
          spans.add(
            TextSpan(
              text: diff.text,
              style: TextStyle(
                backgroundColor: Colors.green.withValues(alpha: 0.3),
                color: theme.colorScheme.onSurface,
              ),
            ),
          );
        case DIFF_DELETE:
          spans.add(
            TextSpan(
              text: diff.text,
              style: TextStyle(
                backgroundColor: Colors.red.withValues(alpha: 0.3),
                color: theme.colorScheme.onSurface,
              ),
            ),
          );
      }
    }
    return spans;
  }

  List<Widget> _buildSideBySide() {
    if (_diffs == null) return [];
    final theme = Theme.of(context);

    final leftSpans = <TextSpan>[];
    final rightSpans = <TextSpan>[];

    for (final diff in _diffs!) {
      switch (diff.operation) {
        case DIFF_EQUAL:
          leftSpans.add(TextSpan(text: diff.text));
          rightSpans.add(TextSpan(text: diff.text));
        case DIFF_DELETE:
          leftSpans.add(
            TextSpan(
              text: diff.text,
              style: TextStyle(
                backgroundColor: Colors.red.withValues(alpha: 0.3),
                color: theme.colorScheme.onSurface,
              ),
            ),
          );
        case DIFF_INSERT:
          rightSpans.add(
            TextSpan(
              text: diff.text,
              style: TextStyle(
                backgroundColor: Colors.green.withValues(alpha: 0.3),
                color: theme.colorScheme.onSurface,
              ),
            ),
          );
      }
    }

    return [
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: theme.colorScheme.onSurface,
                ),
                children: leftSpans,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.5,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: SingleChildScrollView(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13,
                  color: theme.colorScheme.onSurface,
                ),
                children: rightSpans,
              ),
            ),
          ),
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 700;

    return ToolScaffold(
      title: l10n.toolDiffViewer,
      icon: Icons.compare,
      actions: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(l10n.labelUnified)),
            ButtonSegment(value: false, label: Text(l10n.labelSideBySide)),
          ],
          selected: {_showUnified},
          onSelectionChanged: (v) => setState(() => _showUnified = v.first),
          style: ButtonStyle(visualDensity: VisualDensity.compact),
        ),
        ClearButton(
          onCleared: () {
            _textAController.clear();
            _textBController.clear();
            setState(() {
              _diffs = null;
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
                _DiffSummaryChip(
                  label: l10n.labelAddition,
                  value: '$_insertCount',
                  color: Colors.green.withValues(alpha: 0.14),
                  foregroundColor: Colors.green.shade800,
                ),
                _DiffSummaryChip(
                  label: l10n.labelDeletion,
                  value: '$_deleteCount',
                  color: Colors.red.withValues(alpha: 0.14),
                  foregroundColor: Colors.red.shade800,
                ),
                _DiffSummaryChip(
                  label: l10n.labelDiff,
                  value:
                      _showUnified ? l10n.labelUnified : l10n.labelSideBySide,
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
                          l10n.labelTextA,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            _textAController.text = v;
                            _computeDiff();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textAController,
                      onChanged: (_) => _computeDiff(),
                      maxLines: 8,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintDiffOriginal,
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
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.labelTextB,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            _textBController.text = v;
                            _computeDiff();
                          },
                        ),
                        SwapButton(
                          onSwap: () {
                            final tmp = _textAController.text;
                            _textAController.text = _textBController.text;
                            _textBController.text = tmp;
                            _computeDiff();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _textBController,
                      onChanged: (_) => _computeDiff(),
                      maxLines: 8,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintDiffModified,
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
                child: Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  children: [
                    _LegendChip(
                      label: l10n.labelAddition,
                      color: Colors.green.withValues(alpha: 0.3),
                    ),
                    _LegendChip(
                      label: l10n.labelDeletion,
                      color: Colors.red.withValues(alpha: 0.3),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            Text(
              l10n.labelDiff,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),

            if (_diffs != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child:
                      _showUnified
                          ? Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            constraints: const BoxConstraints(minHeight: 200),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: SingleChildScrollView(
                              child: RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontFamily: 'monospace',
                                    fontSize: 13,
                                    color: theme.colorScheme.onSurface,
                                  ),
                                  children: _buildUnifiedSpans(),
                                ),
                              ),
                            ),
                          )
                          : isWide
                          ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _buildSideBySide(),
                          )
                          : Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                child: _buildSideBySide()[0],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: _buildSideBySide()[1],
                              ),
                            ],
                          ),
                ),
              )
            else
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    l10n.messagePreviewWillAppear,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _textAController.dispose();
    _textBController.dispose();
    super.dispose();
  }
}

class _DiffSummaryChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color foregroundColor;

  const _DiffSummaryChip({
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

class _LegendChip extends StatelessWidget {
  final String label;
  final Color color;

  const _LegendChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
