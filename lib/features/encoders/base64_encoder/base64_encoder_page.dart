import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/base64_codec_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class Base64EncoderPage extends StatefulWidget {
  final String? initialInput;
  final bool initialDecode;

  const Base64EncoderPage({
    super.key,
    this.initialInput,
    this.initialDecode = false,
  });

  @override
  State<Base64EncoderPage> createState() => _Base64EncoderPageState();
}

class _Base64EncoderPageState extends State<Base64EncoderPage> {
  static const _codec = Base64CodecService();

  String _input = '';
  String _output = '';
  String? _error;
  bool _isEncode = true;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant Base64EncoderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput &&
        widget.initialDecode == oldWidget.initialDecode) {
      return;
    }
    _applyInitialInput();
  }

  void _applyInitialInput() {
    _input = widget.initialInput ?? '';
    _isEncode = !widget.initialDecode;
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
      setState(() {
        _output = _isEncode ? _codec.encode(_input) : _codec.decode(_input);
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
      title: l10n.toolBase64Encoder,
      icon: Icons.lock_outline,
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
          label: _isEncode ? l10n.inputLabel : l10n.labelBase64,
          hint: _isEncode ? l10n.hintTextToEncode : l10n.hintBase64ToDecode,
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
                    _isEncode = !_isEncode;
                    _input = _output;
                  });
                  _convert();
                },
              ),
            ],
          ),
        ),
        output: OutputPanel(
          label: _isEncode ? l10n.labelBase64 : l10n.outputLabel,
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
