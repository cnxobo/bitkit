import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:json_path/json_path.dart';

class JsonPathTesterPage extends StatefulWidget {
  const JsonPathTesterPage({super.key});

  @override
  State<JsonPathTesterPage> createState() => _JsonPathTesterPageState();
}

class _JsonPathTesterPageState extends State<JsonPathTesterPage> {
  final _jsonController = TextEditingController();
  final _pathController = TextEditingController();
  String? _error;
  List<String> _results = [];

  void _evaluate() {
    final l10n = AppLocalizations.of(context)!;
    final jsonText = _jsonController.text.trim();
    final pathText = _pathController.text.trim();

    if (jsonText.isEmpty || pathText.isEmpty) {
      setState(() {
        _error = null;
        _results = [];
      });
      return;
    }

    try {
      final decoded = jsonDecode(jsonText);
      try {
        final path = JsonPath(pathText);
        final matches = path.read(decoded).toList();
        setState(() {
          _results =
              matches
                  .map(
                    (m) => const JsonEncoder.withIndent('  ').convert(m.value),
                  )
                  .toList();
          _error = null;
        });
      } catch (e) {
        setState(() {
          _error = l10n.errorInvalidJsonPath(e.toString());
          _results = [];
        });
      }
    } catch (e) {
      setState(() {
        _error = l10n.errorInvalidJson(e.toString());
        _results = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasQuery =
        _jsonController.text.trim().isNotEmpty ||
        _pathController.text.trim().isNotEmpty;

    return ToolScaffold(
      title: l10n.toolJsonPath,
      icon: Icons.account_tree,
      actions: [
        ClearButton(
          onCleared: () {
            _jsonController.clear();
            _pathController.clear();
            setState(() {
              _error = null;
              _results = [];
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
                _JsonPathBadge(
                  label:
                      _error != null
                          ? l10n.errorInvalidInput
                          : _results.isNotEmpty
                          ? l10n.resultCount(_results.length)
                          : l10n.toolJsonPath,
                  icon:
                      _error != null
                          ? Icons.error_outline
                          : _results.isNotEmpty
                          ? Icons.alt_route
                          : Icons.data_object,
                  color:
                      _error != null
                          ? theme.colorScheme.errorContainer
                          : _results.isNotEmpty
                          ? theme.colorScheme.primaryContainer
                          : theme.colorScheme.surfaceContainerHigh,
                  foregroundColor:
                      _error != null
                          ? theme.colorScheme.onErrorContainer
                          : _results.isNotEmpty
                          ? theme.colorScheme.onPrimaryContainer
                          : theme.colorScheme.onSurface,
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
                          l10n.labelJson,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            _jsonController.text = v;
                            _evaluate();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _jsonController,
                      onChanged: (_) => _evaluate(),
                      maxLines: 10,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintPasteJsonDocument,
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
                          l10n.toolJsonPath,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        PasteButton(
                          onPasted: (v) {
                            _pathController.text = v;
                            _evaluate();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _pathController,
                      onChanged: (_) => _evaluate(),
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintJsonPathExpression,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            if (_error != null)
              _JsonPathCallout(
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

            if (_error == null && _results.isNotEmpty) ...[
              _JsonPathCallout(
                color: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                icon: Icons.dataset_linked_outlined,
                title: l10n.resultCount(_results.length),
                trailing: CopyButton(text: _results.join('\n---\n')),
                child: Text(
                  _pathController.text.trim(),
                  style: TextStyle(
                    color: theme.colorScheme.onSecondaryContainer,
                    fontFamily: 'monospace',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ...List.generate(_results.length, (index) {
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
                            const Spacer(),
                            CopyButton(text: _results[index]),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SelectableText(
                          _results[index],
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ] else if (_error == null && hasQuery) ...[
              _JsonPathCallout(
                color: theme.colorScheme.surfaceContainerHigh,
                foregroundColor: theme.colorScheme.onSurface,
                icon: Icons.search_off_outlined,
                title: l10n.messageNoMatchesFound,
                child: Text(
                  _pathController.text.trim().isEmpty ||
                          _jsonController.text.trim().isEmpty
                      ? l10n.messagePreviewWillAppear
                      : l10n.hintJsonPathExpression,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _jsonController.dispose();
    _pathController.dispose();
    super.dispose();
  }
}

class _JsonPathBadge extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color foregroundColor;

  const _JsonPathBadge({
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

class _JsonPathCallout extends StatelessWidget {
  final Color color;
  final Color foregroundColor;
  final IconData icon;
  final String title;
  final Widget child;
  final Widget? trailing;

  const _JsonPathCallout({
    required this.color,
    required this.foregroundColor,
    required this.icon,
    required this.title,
    required this.child,
    this.trailing,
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
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: foregroundColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
