import 'dart:math';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class PasswordGeneratorPage extends StatefulWidget {
  const PasswordGeneratorPage({super.key});

  @override
  State<PasswordGeneratorPage> createState() => _PasswordGeneratorPageState();
}

class _PasswordGeneratorPageState extends State<PasswordGeneratorPage> {
  int _length = 16;
  bool _useUppercase = true;
  bool _useLowercase = true;
  bool _useDigits = true;
  bool _useSpecial = true;
  String _password = '';

  static const _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const _digits = '0123456789';
  static const _special = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

  String _generatePassword() {
    final chars = StringBuffer();
    final required = <String>[];
    final rng = Random.secure();

    if (_useUppercase) {
      chars.write(_uppercase);
      required.add(_uppercase[rng.nextInt(_uppercase.length)]);
    }
    if (_useLowercase) {
      chars.write(_lowercase);
      required.add(_lowercase[rng.nextInt(_lowercase.length)]);
    }
    if (_useDigits) {
      chars.write(_digits);
      required.add(_digits[rng.nextInt(_digits.length)]);
    }
    if (_useSpecial) {
      chars.write(_special);
      required.add(_special[rng.nextInt(_special.length)]);
    }

    if (chars.isEmpty) return '';

    final charset = chars.toString();
    final result = <String>[];

    // Fill remaining spots with random chars
    for (var i = 0; i < _length; i++) {
      result.add(charset[Random.secure().nextInt(charset.length)]);
    }

    // Place required characters at random positions
    for (var i = 0; i < required.length && i < result.length; i++) {
      final pos = Random.secure().nextInt(result.length);
      result[pos] = required[i];
    }

    return result.join('');
  }

  double get _entropy {
    var poolSize = 0;
    if (_useUppercase) poolSize += 26;
    if (_useLowercase) poolSize += 26;
    if (_useDigits) poolSize += 10;
    if (_useSpecial) poolSize += 28;
    if (poolSize == 0) return 0;
    return _length * (log(poolSize) / log(2));
  }

  _PasswordStrength get _strength {
    final e = _entropy;
    if (e < 40) return _PasswordStrength.weak;
    if (e < 60) return _PasswordStrength.medium;
    if (e < 80) return _PasswordStrength.strong;
    return _PasswordStrength.veryStrong;
  }

  void _regenerate() {
    setState(() => _password = _generatePassword());
  }

  @override
  void initState() {
    super.initState();
    _password = _generatePassword();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final strength = _strength;
    final charsetCount =
        (_useUppercase ? 1 : 0) +
        (_useLowercase ? 1 : 0) +
        (_useDigits ? 1 : 0) +
        (_useSpecial ? 1 : 0);

    return ToolScaffold(
      title: l10n.toolPasswordGenerator,
      icon: Icons.password,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _PasswordStatChip(
                  label: l10n.labelLength,
                  value: '$_length',
                  color: theme.palette.accentContainer,
                  foregroundColor: theme.palette.onAccentContainer,
                ),
                _PasswordStatChip(
                  label: l10n.labelOptions,
                  value: '$charsetCount',
                  color: theme.palette.secondaryContainer,
                  foregroundColor: theme.palette.onSecondaryContainer,
                ),
                _PasswordStatChip(
                  label: l10n.strengthStrong,
                  value: _strengthLabel(l10n, strength),
                  color: strength.containerColor(theme.palette),
                  foregroundColor: strength.foregroundColor(theme.palette),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.actionGenerate,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          onPressed: _regenerate,
                          icon: const Icon(Icons.refresh, size: 18),
                          label: Text(l10n.actionGenerate),
                        ),
                        const SizedBox(width: 8),
                        CopyButton(text: _password),
                        ShareButton(text: _password),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SelectableText(
                      _password,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: strength.progress,
                            color: strength.foregroundColor(theme.palette),
                            backgroundColor: theme.palette.codeBackground,
                            minHeight: 8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            _strengthLabel(l10n, strength),
                            style: TextStyle(
                              fontSize: 12,
                              color: strength.foregroundColor(theme.palette),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Entropy: ${_entropy.toStringAsFixed(1)} bits',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.palette.textMuted,
                            fontFamily: 'monospace',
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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          l10n.labelLength,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.palette.accent,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '$_length',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _length.toDouble(),
                      min: 8,
                      max: 128,
                      divisions: 120,
                      label: '$_length',
                      onChanged: (v) {
                        setState(() => _length = v.round());
                        _regenerate();
                      },
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.labelOptions,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.palette.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      value: _useUppercase,
                      onChanged: (v) {
                        if (!_canDisable(v)) return;
                        setState(() => _useUppercase = v);
                        _regenerate();
                      },
                      title: Text(l10n.labelUppercase),
                      subtitle: Text(
                        _uppercase,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    SwitchListTile(
                      value: _useLowercase,
                      onChanged: (v) {
                        if (!_canDisable(v)) return;
                        setState(() => _useLowercase = v);
                        _regenerate();
                      },
                      title: Text(l10n.labelLowercase),
                      subtitle: Text(
                        _lowercase,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    SwitchListTile(
                      value: _useDigits,
                      onChanged: (v) {
                        if (!_canDisable(v)) return;
                        setState(() => _useDigits = v);
                        _regenerate();
                      },
                      title: Text(l10n.labelDigits),
                      subtitle: Text(
                        _digits,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                    SwitchListTile(
                      value: _useSpecial,
                      onChanged: (v) {
                        if (!_canDisable(v)) return;
                        setState(() => _useSpecial = v);
                        _regenerate();
                      },
                      title: Text(l10n.labelSpecialCharacters),
                      subtitle: Text(
                        _special,
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 11,
                        ),
                      ),
                      contentPadding: EdgeInsets.zero,
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _canDisable(bool newValue) {
    if (newValue) return true;
    // Must keep at least one character type enabled
    var count = 0;
    if (_useUppercase) count++;
    if (_useLowercase) count++;
    if (_useDigits) count++;
    if (_useSpecial) count++;
    return count > 1;
  }

  String _strengthLabel(AppLocalizations l10n, _PasswordStrength strength) {
    switch (strength) {
      case _PasswordStrength.weak:
        return l10n.strengthWeak;
      case _PasswordStrength.medium:
        return l10n.strengthMedium;
      case _PasswordStrength.strong:
        return l10n.strengthStrong;
      case _PasswordStrength.veryStrong:
        return l10n.strengthVeryStrong;
    }
  }
}

class _PasswordStatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final Color foregroundColor;

  const _PasswordStatChip({
    required this.label,
    required this.value,
    required this.color,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

enum _PasswordStrength {
  weak(0.25),
  medium(0.5),
  strong(0.75),
  veryStrong(1.0);

  final double progress;
  const _PasswordStrength(this.progress);

  Color foregroundColor(AppPalette palette) {
    switch (this) {
      case _PasswordStrength.weak:
        return palette.danger;
      case _PasswordStrength.medium:
        return palette.textMuted;
      case _PasswordStrength.strong:
        return palette.success;
      case _PasswordStrength.veryStrong:
        return palette.success;
    }
  }

  Color containerColor(AppPalette palette) {
    switch (this) {
      case _PasswordStrength.weak:
        return palette.dangerContainer;
      case _PasswordStrength.medium:
        return palette.secondaryContainer;
      case _PasswordStrength.strong:
      case _PasswordStrength.veryStrong:
        return palette.successContainer;
    }
  }
}
