import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:markdown_widget/markdown_widget.dart';

class MarkdownPreviewPage extends StatefulWidget {
  const MarkdownPreviewPage({super.key});

  @override
  State<MarkdownPreviewPage> createState() => _MarkdownPreviewPageState();
}

class _MarkdownPreviewPageState extends State<MarkdownPreviewPage> {
  final _controller = TextEditingController();
  String _markdown = '';

  static const _defaultMarkdown = '''# Hello World

This is a **Markdown** preview.

## Features

- *Italic text*
- **Bold text**
- `Inline code`

### Code block

```dart
void main() {
  print('Hello, BitKit!');
}
```

> A blockquote example

---

1. First item
2. Second item
3. Third item

[Visit Flutter](https://flutter.dev)
''';

  @override
  void initState() {
    super.initState();
    _controller.text = _defaultMarkdown;
    _markdown = _defaultMarkdown;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;
    final isWide = width > 700;

    final inputWidget = Column(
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
                      l10n.labelMarkdown,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    PasteButton(
                      onPasted: (v) {
                        _controller.text = v;
                        setState(() => _markdown = v);
                      },
                    ),
                    ClearButton(
                      onCleared: () {
                        _controller.clear();
                        setState(() => _markdown = '');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _controller,
                  onChanged: (v) => setState(() => _markdown = v),
                  maxLines: null,
                  minLines: 12,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  decoration: InputDecoration(hintText: l10n.hintTypeMarkdown),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final outputWidget = Column(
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
                      l10n.outputLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    CopyButton(text: _controller.text),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  constraints: const BoxConstraints(minHeight: 240),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.5,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: SingleChildScrollView(
                    child:
                        _markdown.isEmpty
                            ? Text(
                              l10n.messagePreviewWillAppear,
                              style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            )
                            : MarkdownBlock(data: _markdown),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return ToolScaffold(
      title: l10n.toolMarkdownPreview,
      icon: Icons.article,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child:
            isWide
                ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: inputWidget),
                    const SizedBox(width: 16),
                    Expanded(child: outputWidget),
                  ],
                )
                : Column(
                  children: [
                    inputWidget,
                    const SizedBox(height: 16),
                    outputWidget,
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
