import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class QrCodePage extends StatefulWidget {
  const QrCodePage({super.key});

  @override
  State<QrCodePage> createState() => _QrCodePageState();
}

class _QrCodePageState extends State<QrCodePage> {
  String _input = '';
  int _errorCorrectionLevel = QrErrorCorrectLevel.M;
  double _size = 256;
  late final TextEditingController _controller;

  static const List<({String label, int value})> _correctionLevels = [
    (label: 'L (7%)', value: QrErrorCorrectLevel.L),
    (label: 'M (15%)', value: QrErrorCorrectLevel.M),
    (label: 'Q (25%)', value: QrErrorCorrectLevel.Q),
    (label: 'H (30%)', value: QrErrorCorrectLevel.H),
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return ToolScaffold(
      title: l10n.toolQrCode,
      icon: Icons.qr_code,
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
                    Text(
                      l10n.inputLabel,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _controller,
                      onChanged: (v) => setState(() => _input = v),
                      maxLines: 4,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(hintText: l10n.hintQrInput),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PasteButton(
                          onPasted: (v) {
                            _controller.text = v;
                            setState(() => _input = v);
                          },
                        ),
                        ClearButton(
                          onCleared: () {
                            _controller.clear();
                            setState(() {
                              _input = '';
                            });
                          },
                        ),
                        const Spacer(),
                        CopyButton(text: _input),
                        ShareButton(text: _input),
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.labelErrorCorrection,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments:
                          _correctionLevels
                              .map(
                                (e) => ButtonSegment(
                                  value: e.value,
                                  label: Text(e.label.split(' ').first),
                                ),
                              )
                              .toList(),
                      selected: {_errorCorrectionLevel},
                      onSelectionChanged:
                          (v) =>
                              setState(() => _errorCorrectionLevel = v.first),
                      style: ButtonStyle(visualDensity: VisualDensity.compact),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.labelSizePx(_size.toInt()),
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Slider(
                      value: _size,
                      min: 128,
                      max: 512,
                      divisions: 8,
                      label: '${_size.toInt()}px',
                      onChanged: (v) => setState(() => _size = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _QrSummaryChip(
                  label: l10n.labelErrorCorrection,
                  value:
                      _correctionLevels
                          .firstWhere((e) => e.value == _errorCorrectionLevel)
                          .label,
                ),
                _QrSummaryChip(
                  label: l10n.labelSizePx(_size.toInt()),
                  value: '${_size.toInt()}px',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child:
                      _input.isEmpty
                          ? Container(
                            width: _size,
                            height: _size,
                            decoration: BoxDecoration(
                              color: theme.palette.codeBackground.withValues(
                                alpha: 0.5,
                              ),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                l10n.messageEnterTextToGenerateQr,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.palette.textMuted,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                          : QrImageView(
                            data: _input,
                            version: QrVersions.auto,
                            errorCorrectionLevel: _errorCorrectionLevel,
                            size: _size,
                            backgroundColor:
                                isDark ? Colors.white : Colors.white,
                          ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class _QrSummaryChip extends StatelessWidget {
  final String label;
  final String value;

  const _QrSummaryChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.palette.accentContainer,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.palette.onAccentContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.palette.onAccentContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
