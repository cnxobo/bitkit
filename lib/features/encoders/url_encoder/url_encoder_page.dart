import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/url_codec_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class UrlEncoderPage extends StatefulWidget {
  const UrlEncoderPage({super.key});

  @override
  State<UrlEncoderPage> createState() => _UrlEncoderPageState();
}

class _UrlEncoderPageState extends State<UrlEncoderPage> {
  static const _codec = UrlCodecService();

  String _input = '';
  String _output = '';
  String? _error;
  bool _isEncode = true;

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
      title: l10n.toolUrlEncoder,
      icon: Icons.link,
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
          label: _isEncode ? l10n.inputLabel : l10n.labelUrlEncoded,
          hint: _isEncode ? l10n.hintTextToEncode : l10n.hintUrlEncodedToDecode,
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
          label: _isEncode ? l10n.labelUrlEncoded : l10n.outputLabel,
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
