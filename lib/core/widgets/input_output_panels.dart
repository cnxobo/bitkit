import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

class InputPanel extends StatefulWidget {
  final String label;
  final String? hint;
  final String value;
  final ValueChanged<String> onChanged;
  final int maxLines;
  final Widget? toolbar;

  const InputPanel({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
    this.maxLines = 12,
    this.toolbar,
  });

  @override
  State<InputPanel> createState() => _InputPanelState();
}

class _InputPanelState extends State<InputPanel> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant InputPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      final selection = _controller.selection;
      _controller.value = TextEditingValue(
        text: widget.value,
        selection:
            selection.isValid
                ? TextSelection(
                  baseOffset: selection.baseOffset.clamp(
                    0,
                    widget.value.length,
                  ),
                  extentOffset: selection.extentOffset.clamp(
                    0,
                    widget.value.length,
                  ),
                )
                : TextSelection.collapsed(offset: widget.value.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _PanelCard(
      title: widget.label,
      toolbar: widget.toolbar,
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        maxLines: widget.maxLines,
        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        decoration: InputDecoration(
          hintText: widget.hint,
          alignLabelWithHint: true,
        ),
      ),
    );
  }
}

class OutputPanel extends StatelessWidget {
  final String label;
  final String value;
  final String? error;
  final int maxLines;
  final Widget? toolbar;
  final String? placeholder;

  const OutputPanel({
    super.key,
    required this.label,
    required this.value,
    this.error,
    this.maxLines = 12,
    this.toolbar,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasError = error != null && error!.isNotEmpty;
    final displayText =
        hasError
            ? error!
            : value.isEmpty
            ? (placeholder ?? l10n.toolEmptyOutput)
            : value;
    return _PanelCard(
      title: label,
      toolbar: toolbar,
      child: Container(
        constraints: BoxConstraints(minHeight: maxLines * 20.0),
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(6),
          border:
              hasError
                  ? Border.all(color: theme.colorScheme.error, width: 1)
                  : Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: SelectableText(
          displayText,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: 13,
            color:
                hasError
                    ? theme.colorScheme.error
                    : value.isEmpty
                    ? theme.colorScheme.onSurfaceVariant
                    : null,
          ),
        ),
      ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? toolbar;

  const _PanelCard({required this.title, required this.child, this.toolbar});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (toolbar != null) toolbar!,
          ],
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class ToolSection extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const ToolSection({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: child,
        ),
      ],
    );
  }
}

class ToolBody extends StatelessWidget {
  final InputPanel input;
  final OutputPanel output;

  const ToolBody({super.key, required this.input, required this.output});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 900;
    final compact = width < 720;

    final inputWithActions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InputPanel(
          label: input.label,
          hint: input.hint,
          value: input.value,
          onChanged: input.onChanged,
          maxLines: input.maxLines,
          toolbar: input.toolbar,
        ),
      ],
    );

    final outputWithActions = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutputPanel(
          label: output.label,
          value: output.value,
          error: output.error,
          maxLines: output.maxLines,
          toolbar: output.toolbar,
        ),
      ],
    );

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(compact ? 16 : 70, 0, compact ? 16 : 70, 24),
      child:
          isWide
              ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: inputWithActions),
                  const SizedBox(width: 16),
                  Expanded(child: outputWithActions),
                ],
              )
              : Column(
                children: [
                  inputWithActions,
                  const SizedBox(height: 16),
                  outputWithActions,
                ],
              ),
    );
  }
}
