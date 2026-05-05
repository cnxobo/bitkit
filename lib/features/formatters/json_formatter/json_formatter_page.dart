import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/json_formatter_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class JsonFormatterPage extends StatefulWidget {
  final String? initialInput;
  final bool initialSortKeys;

  const JsonFormatterPage({
    super.key,
    this.initialInput,
    this.initialSortKeys = false,
  });

  @override
  State<JsonFormatterPage> createState() => _JsonFormatterPageState();
}

class _JsonFormatterPageState extends State<JsonFormatterPage> {
  static const _formatter = JsonFormatterService();

  String _input = '';
  String _output = '';
  String? _error;
  int _indent = 2;
  bool _sortKeys = false;

  @override
  void initState() {
    super.initState();
    _input = widget.initialInput ?? '';
    _sortKeys = widget.initialSortKeys;
    if (_input.isNotEmpty) {
      _format();
    }
  }

  @override
  void didUpdateWidget(covariant JsonFormatterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput &&
        widget.initialSortKeys == oldWidget.initialSortKeys) {
      return;
    }
    _input = widget.initialInput ?? '';
    _sortKeys = widget.initialSortKeys;
    if (_input.isNotEmpty) {
      _format();
    } else {
      setState(() {
        _output = '';
        _error = null;
      });
    }
  }

  void _format() {
    if (_input.trim().isEmpty) {
      setState(() {
        _output = '';
        _error = null;
      });
      return;
    }
    try {
      setState(() {
        _output = _formatter.format(
          _input,
          indent: _indent,
          sortKeys: _sortKeys,
        );
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _output = '';
      });
    }
  }

  void _minify() {
    if (_input.trim().isEmpty) {
      setState(() {
        _output = '';
        _error = null;
      });
      return;
    }
    try {
      setState(() {
        _output = _formatter.minify(_input, sortKeys: _sortKeys);
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _output = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ToolScaffold(
      title: l10n.toolJsonFormatter,
      icon: Icons.data_object,
      onClear: () {
        setState(() {
          _input = '';
          _output = '';
          _error = null;
        });
      },
      onPrimaryAction: _format,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: ToolAdvancedOptions(
              title: l10n.labelAdvancedOptions,
              child: SwitchListTile(
                value: _sortKeys,
                onChanged: (value) {
                  setState(() => _sortKeys = value);
                  _format();
                },
                title: Text(l10n.labelSortKeys),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          Expanded(
            child: ToolBody(
              input: InputPanel(
                label: l10n.inputLabel,
                hint: l10n.hintPasteJson,
                value: _input,
                onChanged: (v) {
                  setState(() => _input = v);
                  _format();
                },
                toolbar: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PasteButton(
                      onPasted: (v) {
                        setState(() => _input = v);
                        _format();
                      },
                    ),
                    ClearButton(
                      onCleared: () {
                        setState(() {
                          _input = '';
                          _output = '';
                          _error = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
              output: OutputPanel(
                label: l10n.outputLabel,
                value: _output,
                error: _error,
                toolbar: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 2, label: Text('2')),
                        ButtonSegment(value: 4, label: Text('4')),
                      ],
                      selected: {_indent},
                      onSelectionChanged: (v) {
                        setState(() => _indent = v.first);
                        _format();
                      },
                      style: ButtonStyle(visualDensity: VisualDensity.compact),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: const Icon(Icons.compress, size: 18),
                      tooltip: l10n.actionMinify,
                      onPressed: _minify,
                      visualDensity: VisualDensity.compact,
                    ),
                    CopyButton(text: _output),
                    ShareButton(text: _output),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
