import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:flutter/services.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class HashGeneratorPage extends StatefulWidget {
  const HashGeneratorPage({super.key});

  @override
  State<HashGeneratorPage> createState() => _HashGeneratorPageState();
}

class _HashGeneratorPageState extends State<HashGeneratorPage> {
  String _input = '';
  late final TextEditingController _controller;

  String get _md5Hash =>
      _input.isEmpty ? '' : md5.convert(utf8.encode(_input)).toString();

  String get _sha1Hash =>
      _input.isEmpty ? '' : sha1.convert(utf8.encode(_input)).toString();

  String get _sha256Hash =>
      _input.isEmpty ? '' : sha256.convert(utf8.encode(_input)).toString();

  String get _sha512Hash =>
      _input.isEmpty ? '' : sha512.convert(utf8.encode(_input)).toString();

  Widget _buildHashCard(String label, String value, AppLocalizations l10n) {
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
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: theme.palette.onAccentContainer,
                    ),
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed:
                      value.isEmpty
                          ? null
                          : () {
                            Clipboard.setData(ClipboardData(text: value));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.copiedToClipboard),
                                duration: const Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 8),
            SelectableText(
              value.isEmpty ? '-' : value,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 13,
                color: value.isEmpty ? theme.palette.textMuted : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  String get _shareText => [
    'MD5: $_md5Hash',
    'SHA-1: $_sha1Hash',
    'SHA-256: $_sha256Hash',
    'SHA-512: $_sha512Hash',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hashes = [
      _buildHashCard('MD5', _md5Hash, l10n),
      _buildHashCard('SHA-1', _sha1Hash, l10n),
      _buildHashCard('SHA-256', _sha256Hash, l10n),
      _buildHashCard('SHA-512', _sha512Hash, l10n),
    ];

    return ToolScaffold(
      title: l10n.toolHashGenerator,
      icon: Icons.fingerprint,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  l10n.inputLabel,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).palette.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                PasteButton(
                  onPasted: (v) {
                    _controller.text = v;
                    setState(() => _input = v);
                  },
                ),
                ClearButton(
                  onCleared: () {
                    _controller.clear();
                    setState(() => _input = '');
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              onChanged: (v) => setState(() => _input = v),
              maxLines: 4,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: InputDecoration(hintText: l10n.hintTextToHash),
            ),
            const SizedBox(height: 16),
            ...hashes,
            if (_input.isNotEmpty) const SizedBox(height: 12),
            if (_input.isNotEmpty) ShareButton(text: _shareText),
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
