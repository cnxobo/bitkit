import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:flutter/material.dart';

class InputPanel extends StatefulWidget {
  final String label;
  final String? hint;
  final String value;
  final ValueChanged<String> onChanged;
  final int maxLines;
  final double? minHeight;
  final Widget? toolbar;
  final bool showStatus;

  const InputPanel({
    super.key,
    required this.label,
    this.hint,
    required this.value,
    required this.onChanged,
    this.maxLines = 12,
    this.minHeight,
    this.toolbar,
    this.showStatus = true,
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
    final field =
        widget.minHeight == null
            ? TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              maxLines: widget.maxLines,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: InputDecoration(
                hintText: widget.hint,
                alignLabelWithHint: true,
              ),
            )
            : SizedBox(
              key: const Key('tool_body_input_content'),
              height: widget.minHeight,
              child: TextField(
                controller: _controller,
                onChanged: widget.onChanged,
                expands: true,
                minLines: null,
                maxLines: null,
                textAlignVertical: TextAlignVertical.top,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                decoration: InputDecoration(
                  hintText: widget.hint,
                  alignLabelWithHint: true,
                ),
              ),
            );

    return ToolPanel(
      title: widget.label,
      toolbar: widget.toolbar,
      status:
          widget.showStatus ? ToolStatusBar.forText(context, widget.value) : null,
      child: field,
    );
  }
}

class OutputPanel extends StatelessWidget {
  final String label;
  final String value;
  final String? error;
  final int maxLines;
  final double? minHeight;
  final Widget? toolbar;
  final String? placeholder;
  final bool showStatus;

  const OutputPanel({
    super.key,
    required this.label,
    required this.value,
    this.error,
    this.maxLines = 12,
    this.minHeight,
    this.toolbar,
    this.placeholder,
    this.showStatus = true,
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

    final content = Container(
      key: const Key('tool_body_output_content'),
      constraints: BoxConstraints(minHeight: minHeight ?? maxLines * 20.0),
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: AppRadii.mdRadius,
        border:
            hasError
                ? Border.all(color: theme.colorScheme.error, width: 1)
                : Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: SingleChildScrollView(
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

    return ToolPanel(
      title: label,
      toolbar: toolbar,
      status:
          showStatus
              ? ToolStatusBar.forText(
                context,
                value,
                error: hasError ? error : null,
                isPlaceholder: value.isEmpty && !hasError,
              )
              : null,
      child:
          minHeight == null
              ? content
              : SizedBox(height: minHeight, child: content),
    );
  }
}

class ToolPanel extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? toolbar;
  final Widget? status;

  const ToolPanel({
    super.key,
    required this.title,
    required this.child,
    this.toolbar,
    this.status,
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
            if (toolbar != null) toolbar!,
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
        if (status != null) ...[const SizedBox(height: AppSpacing.sm), status!],
      ],
    );
  }
}

class ToolStatusBar extends StatelessWidget {
  final List<String> items;
  final String? error;
  final bool busy;
  final bool isPlaceholder;

  const ToolStatusBar({
    super.key,
    this.items = const [],
    this.error,
    this.busy = false,
    this.isPlaceholder = false,
  });

  factory ToolStatusBar.forText(
    BuildContext context,
    String value, {
    String? error,
    bool busy = false,
    bool isPlaceholder = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final lines = value.isEmpty ? 0 : '\n'.allMatches(value).length + 1;
    return ToolStatusBar(
      error: error,
      busy: busy,
      isPlaceholder: isPlaceholder,
      items: [
        l10n.toolStatusCharacters(value.length),
        l10n.toolStatusLines(lines),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = error != null && error!.isNotEmpty;
    final color =
        hasError
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant;
    final text =
        hasError
            ? error!
            : items.where((item) => item.isNotEmpty).join(' · ');

    return Row(
      children: [
        if (busy) ...[
          SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color:
                  isPlaceholder && !hasError
                      ? theme.colorScheme.onSurfaceVariant
                      : color,
            ),
          ),
        ),
      ],
    );
  }
}

class ToolInlineError extends StatelessWidget {
  final String message;

  const ToolInlineError({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      message,
      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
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
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: AppRadii.mdRadius,
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: child,
        ),
      ],
    );
  }
}

class ToolOptionPanel extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;

  const ToolOptionPanel({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return ToolSection(title: title, trailing: trailing, child: child);
  }
}

class ToolSplitLayout extends StatelessWidget {
  final Widget first;
  final Widget second;

  const ToolSplitLayout({super.key, required this.first, required this.second});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isWide = width > AppBreakpoints.wide;
    return isWide
        ? Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            const SizedBox(width: AppSpacing.lg),
            Expanded(child: second),
          ],
        )
        : Column(
          children: [
            first,
            const SizedBox(height: AppSpacing.lg),
            second,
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = MediaQuery.of(context).size.width;
        final isWide = width > AppBreakpoints.wide;
        final contentHeight = _panelContentHeight(constraints, isWide);

        final inputWithActions = InputPanel(
          label: input.label,
          hint: input.hint,
          value: input.value,
          onChanged: input.onChanged,
          maxLines: input.maxLines,
          minHeight: contentHeight,
          toolbar: input.toolbar,
          showStatus: input.showStatus,
        );

        final outputWithActions = OutputPanel(
          label: output.label,
          value: output.value,
          error: output.error,
          maxLines: output.maxLines,
          minHeight: contentHeight,
          toolbar: output.toolbar,
          placeholder: output.placeholder,
          showStatus: output.showStatus,
        );

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal(context),
            0,
            AppSpacing.pageHorizontal(context),
            AppSpacing.xxl,
          ),
          child: ToolSplitLayout(
            first: inputWithActions,
            second: outputWithActions,
          ),
        );
      },
    );
  }
}

double _panelContentHeight(BoxConstraints constraints, bool isWide) {
  if (!constraints.hasBoundedHeight) return 280;
  final reservedHeight = isWide ? 56.0 : 112.0;
  final available = constraints.maxHeight - reservedHeight;
  final minHeight = isWide ? 260.0 : 220.0;
  final maxHeight = isWide ? 680.0 : 420.0;
  return available.clamp(minHeight, maxHeight).toDouble();
}
