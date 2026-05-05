import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/xml_formatter_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class XmlFormatterPage extends StatefulWidget {
  final String? initialInput;
  final bool initialMinify;
  final int initialIndent;

  const XmlFormatterPage({
    super.key,
    this.initialInput,
    this.initialMinify = false,
    this.initialIndent = 2,
  });

  @override
  State<XmlFormatterPage> createState() => _XmlFormatterPageState();
}

class _XmlFormatterPageState extends State<XmlFormatterPage> {
  static const _formatter = XmlFormatterService();

  String _input = '';
  String _output = '';
  String? _error;
  bool _pretty = true;
  int _indent = 2;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant XmlFormatterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput &&
        widget.initialMinify == oldWidget.initialMinify &&
        widget.initialIndent == oldWidget.initialIndent) {
      return;
    }
    _applyInitialInput();
  }

  void _applyInitialInput() {
    _input = widget.initialInput ?? '';
    _pretty = !widget.initialMinify;
    _indent = widget.initialIndent == 4 ? 4 : 2;
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _convert();
      });
    }
  }

  void _convert() => _pretty ? _format() : _minify();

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
        _output = _formatter.format(_input, indent: _indent);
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
        _output = _formatter.minify(_input);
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
      title: l10n.toolXmlFormatter,
      icon: Icons.code,
      onClear: () {
        setState(() {
          _input = '';
          _output = '';
          _error = null;
        });
      },
      onPrimaryAction: _convert,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: ToolAdvancedOptions(
              title: l10n.labelAdvancedOptions,
              child: Row(
                children: [
                  Text(l10n.labelIndent),
                  const Spacer(),
                  SegmentedButton<int>(
                    segments: const [
                      ButtonSegment(value: 2, label: Text('2')),
                      ButtonSegment(value: 4, label: Text('4')),
                    ],
                    selected: {_indent},
                    onSelectionChanged:
                        _pretty
                            ? (value) {
                              setState(() => _indent = value.first);
                              _format();
                            }
                            : null,
                    style: ButtonStyle(visualDensity: VisualDensity.compact),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ToolBody(
              input: InputPanel(
                label: l10n.inputLabel,
                hint: l10n.hintPasteXml,
                value: _input,
                onChanged: (v) {
                  setState(() => _input = v);
                  _convert();
                },
                toolbar: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PasteButton(
                      onPasted: (v) {
                        setState(() => _input = v);
                        _convert();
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
                    SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          label: Text(l10n.actionFormat),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text(l10n.actionMinify),
                        ),
                      ],
                      selected: {_pretty},
                      onSelectionChanged: (value) {
                        setState(() => _pretty = value.first);
                        _convert();
                      },
                      style: ButtonStyle(visualDensity: VisualDensity.compact),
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
