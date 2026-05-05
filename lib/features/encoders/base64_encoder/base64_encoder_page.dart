import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/base64_codec_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class Base64EncoderPage extends StatefulWidget {
  final String? initialInput;
  final bool initialDecode;
  final Base64Variant initialVariant;
  final bool initialIncludePadding;

  const Base64EncoderPage({
    super.key,
    this.initialInput,
    this.initialDecode = false,
    this.initialVariant = Base64Variant.standard,
    this.initialIncludePadding = true,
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
  Base64Variant _variant = Base64Variant.standard;
  bool _includePadding = true;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant Base64EncoderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput &&
        widget.initialDecode == oldWidget.initialDecode &&
        widget.initialVariant == oldWidget.initialVariant &&
        widget.initialIncludePadding == oldWidget.initialIncludePadding) {
      return;
    }
    _applyInitialInput();
  }

  void _applyInitialInput() {
    _input = widget.initialInput ?? '';
    _isEncode = !widget.initialDecode;
    _variant = widget.initialVariant;
    _includePadding = widget.initialIncludePadding;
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
        _output =
            _isEncode
                ? _codec.encode(
                  _input,
                  variant: _variant,
                  includePadding: _includePadding,
                )
                : _codec.decode(_input, variant: _variant);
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
      actions: [
        SegmentedButton<Base64Variant>(
          segments: const [
            ButtonSegment(
              value: Base64Variant.standard,
              label: Text('Standard'),
            ),
            ButtonSegment(
              value: Base64Variant.urlSafe,
              label: Text('URL-safe'),
            ),
          ],
          selected: {_variant},
          onSelectionChanged: (value) {
            setState(() => _variant = value.first);
            _convert();
          },
          style: ButtonStyle(visualDensity: VisualDensity.compact),
        ),
      ],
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
              child: SwitchListTile(
                value: _includePadding,
                onChanged:
                    _isEncode
                        ? (value) {
                          setState(() => _includePadding = value);
                          _convert();
                        }
                        : null,
                title: Text(l10n.labelBase64Padding),
                contentPadding: EdgeInsets.zero,
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
          Expanded(
            child: ToolBody(
              input: InputPanel(
                label: _isEncode ? l10n.inputLabel : l10n.labelBase64,
                hint:
                    _isEncode ? l10n.hintTextToEncode : l10n.hintBase64ToDecode,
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
                  children: [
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
