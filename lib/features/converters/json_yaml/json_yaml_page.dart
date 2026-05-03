import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/json_yaml_converter.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class JsonYamlPage extends StatefulWidget {
  final String? initialInput;
  final bool initialYamlToJson;

  const JsonYamlPage({
    super.key,
    this.initialInput,
    this.initialYamlToJson = false,
  });

  @override
  State<JsonYamlPage> createState() => _JsonYamlPageState();
}

class _JsonYamlPageState extends State<JsonYamlPage> {
  static const _converter = JsonYamlConverter();

  String _input = '';
  String _output = '';
  String? _error;
  bool _isJsonToYaml = true;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant JsonYamlPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput &&
        widget.initialYamlToJson == oldWidget.initialYamlToJson) {
      return;
    }
    _applyInitialInput();
  }

  void _applyInitialInput() {
    _input = widget.initialInput ?? '';
    _isJsonToYaml = !widget.initialYamlToJson;
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _convert();
      });
    }
  }

  void _convert() {
    if (_input.trim().isEmpty) {
      setState(() {
        _output = '';
        _error = null;
      });
      return;
    }
    try {
      final output =
          _isJsonToYaml
              ? _converter.jsonToYaml(_input)
              : _converter.yamlToJson(_input);
      setState(() {
        _output = output;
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
      title: l10n.toolJsonYaml,
      icon: Icons.swap_horiz,
      onClear: () {
        setState(() {
          _input = '';
          _output = '';
          _error = null;
        });
      },
      onPrimaryAction: _convert,
      body: ToolBody(
        input: InputPanel(
          label: _isJsonToYaml ? l10n.labelJson : l10n.labelYaml,
          hint: _isJsonToYaml ? l10n.hintPasteJson : l10n.hintPasteYaml,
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
              SwapButton(
                onSwap: () {
                  setState(() {
                    _isJsonToYaml = !_isJsonToYaml;
                    _input = _output;
                  });
                  _convert();
                },
              ),
            ],
          ),
        ),
        output: OutputPanel(
          label: _isJsonToYaml ? l10n.labelYaml : l10n.labelJson,
          value: _output,
          error: _error,
          toolbar: Row(
            mainAxisSize: MainAxisSize.min,
            children: [CopyButton(text: _output), ShareButton(text: _output)],
          ),
        ),
      ),
    );
  }
}
