import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class ColorPickerPage extends StatefulWidget {
  final String? initialInput;

  const ColorPickerPage({super.key, this.initialInput});

  @override
  State<ColorPickerPage> createState() => _ColorPickerPageState();
}

class _ColorPickerPageState extends State<ColorPickerPage> {
  Color _currentColor = Colors.blue;
  final _hexController = TextEditingController();
  final List<Color> _history = [];

  @override
  void initState() {
    super.initState();
    final initialColor = _parseHex(widget.initialInput ?? '');
    if (initialColor != null) {
      _currentColor = initialColor;
    }
    _hexController.text = _toHex(_currentColor);
  }

  @override
  void didUpdateWidget(covariant ColorPickerPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    final initialColor = _parseHex(widget.initialInput ?? '');
    if (initialColor == null) return;
    setState(() {
      _currentColor = initialColor;
      _hexController.text = _toHex(initialColor);
    });
  }

  String _toHex(Color color) {
    return '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).toUpperCase().padLeft(6, '0')}';
  }

  String _toRgb(Color color) {
    return 'rgb(${color.r.toInt()}, ${color.g.toInt()}, ${color.b.toInt()})';
  }

  String _toHsl(Color color) {
    final hsl = HSLColor.fromColor(color);
    return 'hsl(${hsl.hue.toStringAsFixed(1)}, ${(hsl.saturation * 100).toStringAsFixed(1)}%, ${(hsl.lightness * 100).toStringAsFixed(1)}%)';
  }

  String _toRgba(Color color) {
    return 'rgba(${color.r.toInt()}, ${color.g.toInt()}, ${color.b.toInt()}, ${(color.a).toStringAsFixed(2)})';
  }

  Color? _parseHex(String hex) {
    var normalized = hex.trim();
    if (normalized.startsWith('#')) normalized = normalized.substring(1);
    if (normalized.length == 3) {
      normalized =
          normalized[0] +
          normalized[0] +
          normalized[1] +
          normalized[1] +
          normalized[2] +
          normalized[2];
    }
    if (normalized.length != 6) return null;
    final value = int.tryParse(normalized, radix: 16);
    if (value == null) return null;
    return Color(value | 0xFF000000);
  }

  void _addToHistory(Color color) {
    setState(() {
      _history.removeWhere((c) => c.toARGB32() == color.toARGB32());
      _history.insert(0, color);
      if (_history.length > 10) _history.removeLast();
    });
  }

  void _updateFromHex(String hex) {
    final color = _parseHex(hex);
    if (color != null) {
      setState(() => _currentColor = color);
    }
  }

  void _copyValue(String text) {
    final l10n = AppLocalizations.of(context)!;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.copiedToClipboard),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget _buildColorValueRow(String label, String value) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _copyValue(value),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 14,
                    ),
                  ),
                ),
                Icon(
                  Icons.copy_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context,
    String title, {
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (trailing != null) ...[const Spacer(), trailing],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final currentHex = _toHex(_currentColor);

    return ToolScaffold(
      title: l10n.toolColorPicker,
      icon: Icons.palette,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildSectionTitle(
                      context,
                      l10n.labelPreview,
                      trailing: FilledButton.tonalIcon(
                        onPressed: () => _addToHistory(_currentColor),
                        icon: const Icon(Icons.history),
                        label: Text(l10n.actionSaveToHistory),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 84,
                            decoration: BoxDecoration(
                              color: _currentColor,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: theme.colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                currentHex,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _toRgb(_currentColor),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  OutlinedButton.icon(
                                    onPressed: () => _copyValue(currentHex),
                                    icon: const Icon(Icons.copy_outlined),
                                    label: Text(l10n.actionCopy),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      setState(() {
                                        _currentColor = Colors.blue;
                                        _hexController.text = _toHex(
                                          _currentColor,
                                        );
                                      });
                                    },
                                    icon: const Icon(Icons.refresh),
                                    label: Text(l10n.actionClear),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ColorPicker(
                  pickerColor: _currentColor,
                  onColorChanged:
                      (color) => setState(() {
                        _currentColor = color;
                        _hexController.text = _toHex(color);
                      }),
                  enableAlpha: false,
                  portraitOnly: false,
                  pickerAreaBorderRadius: BorderRadius.circular(12),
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
                    _buildSectionTitle(context, l10n.labelHexInput),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _hexController,
                      onChanged: _updateFromHex,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: l10n.hintHexColor,
                        prefixIcon: const Icon(Icons.tag),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildSectionTitle(context, l10n.labelColorValues),
            const SizedBox(height: 8),
            _buildColorValueRow('HEX', currentHex),
            const SizedBox(height: 8),
            _buildColorValueRow('RGB', _toRgb(_currentColor)),
            const SizedBox(height: 8),
            _buildColorValueRow('RGBA', _toRgba(_currentColor)),
            const SizedBox(height: 8),
            _buildColorValueRow('HSL', _toHsl(_currentColor)),
            const SizedBox(height: 16),
            if (_history.isNotEmpty) ...[
              _buildSectionTitle(context, l10n.historyCount(_history.length)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    _history.map((color) {
                      return InkWell(
                        onTap: () {
                          setState(() {
                            _currentColor = color;
                            _hexController.text = _toHex(color);
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                          ),
                          child: Tooltip(
                            message: _toHex(color),
                            child: const SizedBox(),
                          ),
                        ),
                      );
                    }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hexController.dispose();
    super.dispose();
  }
}
