import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/jwt_decoder_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class JwtDecoderPage extends StatefulWidget {
  final String? initialInput;

  const JwtDecoderPage({super.key, this.initialInput});

  @override
  State<JwtDecoderPage> createState() => _JwtDecoderPageState();
}

class _JwtDecoderPageState extends State<JwtDecoderPage> {
  static const _decoder = JwtDecoderService();

  String _input = '';
  String? _error;
  Map<String, dynamic>? _header;
  Map<String, dynamic>? _payload;
  String? _signature;
  bool? _isExpired;
  DateTime? _expiryDate;
  DateTime? _issuedAt;
  DateTime? _notBefore;

  @override
  void initState() {
    super.initState();
    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _decode();
      });
    }
  }

  @override
  void didUpdateWidget(covariant JwtDecoderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;

    setState(() => _input = widget.initialInput ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _decode();
    });
  }

  void _decode() {
    if (_input.trim().isEmpty) {
      setState(() {
        _error = null;
        _header = null;
        _payload = null;
        _signature = null;
        _isExpired = null;
        _expiryDate = null;
        _issuedAt = null;
        _notBefore = null;
      });
      return;
    }
    try {
      final parts = _input.trim().split('.');
      if (parts.length != 3) {
        final l10n = AppLocalizations.of(context)!;
        setState(() {
          _error = l10n.errorInvalidJwt;
          _header = null;
          _payload = null;
          _signature = null;
          _isExpired = null;
          _expiryDate = null;
          _issuedAt = null;
          _notBefore = null;
        });
        return;
      }

      final result = _decoder.decode(_input);

      setState(() {
        _header = result.header;
        _payload = result.payload;
        _signature = result.signature;
        _isExpired = result.isExpired;
        _expiryDate = result.expiryDate;
        _issuedAt = result.issuedAt;
        _notBefore = result.notBefore;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _header = null;
        _payload = null;
        _signature = null;
        _isExpired = null;
        _expiryDate = null;
        _issuedAt = null;
        _notBefore = null;
      });
    }
  }

  String _formatJson(Map<String, dynamic> map) {
    return JsonEncoder.withIndent('  ').convert(map);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasDecoded = _header != null && _payload != null;

    return ToolScaffold(
      title: l10n.toolJwtDecoder,
      icon: Icons.vpn_key,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _JwtStatusBadge(
                  label:
                      _error != null
                          ? l10n.errorInvalidInput
                          : hasDecoded
                          ? (_isExpired!
                              ? l10n.statusTokenExpired
                              : l10n.statusTokenValid)
                          : l10n.toolJwtDecoder,
                  icon:
                      _error != null
                          ? Icons.error_outline
                          : hasDecoded
                          ? (_isExpired!
                              ? Icons.warning_amber_rounded
                              : Icons.verified_outlined)
                          : Icons.vpn_key_outlined,
                  color:
                      _error != null
                          ? theme.colorScheme.errorContainer
                          : hasDecoded
                          ? (_isExpired!
                              ? theme.colorScheme.errorContainer.withValues(
                                alpha: 0.8,
                              )
                              : theme.colorScheme.primaryContainer.withValues(
                                alpha: 0.8,
                              ))
                          : theme.colorScheme.surfaceContainerHigh,
                  foregroundColor:
                      _error != null
                          ? theme.colorScheme.onErrorContainer
                          : hasDecoded
                          ? (_isExpired!
                              ? theme.colorScheme.onErrorContainer
                              : theme.colorScheme.onPrimaryContainer)
                          : theme.colorScheme.onSurface,
                ),
                if (_expiryDate != null)
                  _JwtStatusBadge(
                    label: l10n.labelExpires,
                    value: _expiryDate!.toLocal().toIso8601String(),
                    icon: Icons.schedule_outlined,
                    color: theme.colorScheme.secondaryContainer,
                    foregroundColor: theme.colorScheme.onSecondaryContainer,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            InputPanel(
              label: l10n.inputLabel,
              hint: l10n.hintPasteJwt,
              value: _input,
              onChanged: (v) {
                setState(() => _input = v);
                _decode();
              },
              maxLines: 4,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasteButton(
                    onPasted: (v) {
                      setState(() => _input = v);
                      _decode();
                    },
                  ),
                  ClearButton(
                    onCleared: () {
                      setState(() {
                        _input = '';
                        _error = null;
                        _header = null;
                        _payload = null;
                        _signature = null;
                        _isExpired = null;
                        _expiryDate = null;
                        _issuedAt = null;
                        _notBefore = null;
                      });
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              _JwtCallout(
                color: theme.colorScheme.errorContainer,
                foregroundColor: theme.colorScheme.onErrorContainer,
                icon: Icons.error_outline,
                title: l10n.errorInvalidInput,
                child: SelectableText(
                  _error!,
                  style: TextStyle(
                    color: theme.colorScheme.onErrorContainer,
                    fontFamily: 'monospace',
                    fontSize: 13,
                  ),
                ),
              ),
            if (_header != null) ...[
              _JwtSectionCard(
                title: l10n.labelHeader,
                content: _formatJson(_header!),
              ),
              const SizedBox(height: 12),
              _JwtSectionCard(
                title: l10n.labelPayload,
                content: _formatJson(_payload!),
              ),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            l10n.labelSignature,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          CopyButton(text: _signature ?? ''),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        _signature ?? '',
                        style: const TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _JwtCallout(
                color:
                    _isExpired!
                        ? theme.colorScheme.errorContainer.withValues(
                          alpha: 0.55,
                        )
                        : theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.55,
                        ),
                foregroundColor:
                    _isExpired!
                        ? theme.colorScheme.onErrorContainer
                        : theme.colorScheme.onPrimaryContainer,
                icon:
                    _isExpired!
                        ? Icons.warning_amber_rounded
                        : Icons.check_circle_outline,
                title:
                    _isExpired!
                        ? l10n.statusTokenExpired
                        : l10n.statusTokenValid,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_expiryDate != null)
                      _InfoRow(
                        l10n.labelExpires,
                        _expiryDate!.toLocal().toIso8601String(),
                      ),
                    if (_issuedAt != null)
                      _InfoRow(
                        l10n.labelIssuedAt,
                        _issuedAt!.toLocal().toIso8601String(),
                      ),
                    if (_notBefore != null)
                      _InfoRow(
                        l10n.labelNotBefore,
                        _notBefore!.toLocal().toIso8601String(),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _JwtSectionCard extends StatelessWidget {
  final String title;
  final String content;

  const _JwtSectionCard({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                CopyButton(text: content),
              ],
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 240),
              child: SingleChildScrollView(
                child: SelectableText(
                  content,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _JwtStatusBadge extends StatelessWidget {
  final String label;
  final String? value;
  final IconData icon;
  final Color color;
  final Color foregroundColor;

  const _JwtStatusBadge({
    required this.label,
    required this.icon,
    required this.color,
    required this.foregroundColor,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: foregroundColor),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (value != null) ...[
                const SizedBox(height: 2),
                Text(
                  value!,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: foregroundColor),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _JwtCallout extends StatelessWidget {
  final Color color;
  final Color foregroundColor;
  final IconData icon;
  final String title;
  final Widget child;

  const _JwtCallout({
    required this.color,
    required this.foregroundColor,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: foregroundColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
