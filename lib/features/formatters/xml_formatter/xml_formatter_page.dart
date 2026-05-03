import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/xml_formatter_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class XmlFormatterPage extends StatefulWidget {
  final String? initialInput;

  const XmlFormatterPage({super.key, this.initialInput});

  @override
  State<XmlFormatterPage> createState() => _XmlFormatterPageState();
}

class _XmlFormatterPageState extends State<XmlFormatterPage> {
  static const _formatter = XmlFormatterService();

  String _input = '';
  String _output = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant XmlFormatterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    _applyInitialInput();
  }

  void _applyInitialInput() {
    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _format();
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
        _output = _formatter.format(_input);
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
      onPrimaryAction: _format,
      body: ToolBody(
        input: InputPanel(
          label: l10n.inputLabel,
          hint: l10n.hintPasteXml,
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
    );
  }
}
