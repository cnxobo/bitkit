import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:flutter/services.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/number_base_converter.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';

class NumberBasePage extends StatefulWidget {
  const NumberBasePage({super.key});

  @override
  State<NumberBasePage> createState() => _NumberBasePageState();
}

class _NumberBasePageState extends State<NumberBasePage> {
  static const _converter = NumberBaseConverter();

  final _decimalController = TextEditingController();
  final _hexController = TextEditingController();
  final _octalController = TextEditingController();
  final _binaryController = TextEditingController();

  void _fromDecimal(String value) {
    if (value.trim().isEmpty) {
      _clear();
      return;
    }
    try {
      _applyResult(_converter.fromDecimal(value));
    } catch (_) {}
  }

  void _fromHex(String value) {
    if (value.trim().isEmpty) {
      _clear();
      return;
    }
    try {
      _applyResult(_converter.fromHex(value));
    } catch (_) {}
  }

  void _fromOctal(String value) {
    if (value.trim().isEmpty) {
      _clear();
      return;
    }
    try {
      _applyResult(_converter.fromOctal(value));
    } catch (_) {}
  }

  void _fromBinary(String value) {
    if (value.trim().isEmpty) {
      _clear();
      return;
    }
    try {
      _applyResult(_converter.fromBinary(value));
    } catch (_) {}
  }

  void _applyResult(NumberBaseConversionResult result) {
    _decimalController.text = result.decimal;
    _hexController.text = result.hex;
    _octalController.text = result.octal;
    _binaryController.text = result.binary;
  }

  void _clear() {
    _decimalController.clear();
    _hexController.clear();
    _octalController.clear();
    _binaryController.clear();
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    required String prefix,
    required TextInputType keyboardType,
    required String copiedMessage,
  }) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: theme.palette.accentContainer,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    prefix,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.palette.onAccentContainer,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    if (controller.text.isNotEmpty) {
                      Clipboard.setData(ClipboardData(text: controller.text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(copiedMessage),
                          duration: Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: controller,
              onChanged: onChanged,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 16),
              keyboardType: keyboardType,
              decoration: InputDecoration(hintText: label),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ToolScaffold(
      title: l10n.toolNumberBase,
      icon: Icons.calculate,
      actions: [ClearButton(onCleared: _clear)],
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildField(
            label: l10n.labelDecimal,
            controller: _decimalController,
            onChanged: _fromDecimal,
            prefix: l10n.labelDecimal,
            keyboardType: TextInputType.number,
            copiedMessage: l10n.copiedToClipboard,
          ),
          const SizedBox(height: 12),
          _buildField(
            label: l10n.labelHex,
            controller: _hexController,
            onChanged: _fromHex,
            prefix: l10n.labelHex,
            keyboardType: TextInputType.text,
            copiedMessage: l10n.copiedToClipboard,
          ),
          const SizedBox(height: 12),
          _buildField(
            label: l10n.labelOctal,
            controller: _octalController,
            onChanged: _fromOctal,
            prefix: l10n.labelOctal,
            keyboardType: TextInputType.number,
            copiedMessage: l10n.copiedToClipboard,
          ),
          const SizedBox(height: 12),
          _buildField(
            label: l10n.labelBinary,
            controller: _binaryController,
            onChanged: _fromBinary,
            prefix: l10n.labelBinary,
            keyboardType: TextInputType.text,
            copiedMessage: l10n.copiedToClipboard,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _decimalController.dispose();
    _hexController.dispose();
    _octalController.dispose();
    _binaryController.dispose();
    super.dispose();
  }
}
