import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/jwt_decoder_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class JwtDecoderPage extends StatefulWidget {
  final String? initialInput;
  final bool initialCreate;

  const JwtDecoderPage({
    super.key,
    this.initialInput,
    this.initialCreate = false,
  });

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
  bool _isDecodeMode = true;
  JwtAlgorithm _algorithm = JwtAlgorithm.hs256;
  String _headerInput = '{\n  "typ": "JWT"\n}';
  String _payloadInput = '{\n  "sub": "1234567890",\n  "name": "BitKit"\n}';
  String _secret = '';
  String _createdToken = '';
  String? _createError;

  @override
  void initState() {
    super.initState();
    _isDecodeMode = !widget.initialCreate;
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
    if (widget.initialInput == oldWidget.initialInput &&
        widget.initialCreate == oldWidget.initialCreate) {
      return;
    }

    setState(() {
      _isDecodeMode = !widget.initialCreate;
      _input = widget.initialInput ?? '';
    });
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

  Map<String, dynamic> _parseJsonObject(String input, String label) {
    final decoded = jsonDecode(input);
    if (decoded is Map<String, dynamic>) return decoded;
    if (decoded is Map) {
      return decoded.map((key, value) => MapEntry(key.toString(), value));
    }
    throw FormatException('$label must be a JSON object');
  }

  void _createToken() {
    try {
      final header = _parseJsonObject(_headerInput, 'Header');
      final payload = _parseJsonObject(_payloadInput, 'Payload');
      setState(() {
        _createdToken = _decoder.create(
          header: header,
          payload: payload,
          algorithm: _algorithm,
          secret: _secret,
        );
        _createError = null;
      });
    } catch (e) {
      setState(() {
        _createdToken = '';
        _createError = e.toString();
      });
    }
  }

  void _clearCreate() {
    setState(() {
      _headerInput = '{\n  "typ": "JWT"\n}';
      _payloadInput = '{\n  "sub": "1234567890",\n  "name": "BitKit"\n}';
      _secret = '';
      _createdToken = '';
      _createError = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hasDecoded = _header != null && _payload != null;

    return ToolScaffold(
      title: l10n.toolJwtDecoder,
      icon: Icons.vpn_key,
      actions: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(value: true, label: Text(l10n.actionDecode)),
            ButtonSegment(value: false, label: Text(l10n.actionCreate)),
          ],
          selected: {_isDecodeMode},
          onSelectionChanged: (value) {
            setState(() => _isDecodeMode = value.first);
          },
          style: ButtonStyle(visualDensity: VisualDensity.compact),
        ),
      ],
      onClear:
          _isDecodeMode
              ? () {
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
              }
              : _clearCreate,
      onPrimaryAction: _isDecodeMode ? _decode : _createToken,
      body:
          _isDecodeMode
              ? SingleChildScrollView(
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
                                  ? theme.palette.dangerContainer
                                  : hasDecoded
                                  ? (_isExpired!
                                      ? theme.palette.dangerContainer
                                          .withValues(alpha: 0.8)
                                      : theme.palette.accentContainer
                                          .withValues(alpha: 0.8))
                                  : theme.palette.elevatedBackground,
                          foregroundColor:
                              _error != null
                                  ? theme.palette.onDangerContainer
                                  : hasDecoded
                                  ? (_isExpired!
                                      ? theme.palette.onDangerContainer
                                      : theme.palette.onAccentContainer)
                                  : theme.palette.textPrimary,
                        ),
                        if (_expiryDate != null)
                          _JwtStatusBadge(
                            label: l10n.labelExpires,
                            value: _expiryDate!.toLocal().toIso8601String(),
                            icon: Icons.schedule_outlined,
                            color: theme.palette.secondaryContainer,
                            foregroundColor: theme.palette.onSecondaryContainer,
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
                        color: theme.palette.dangerContainer,
                        foregroundColor: theme.palette.onDangerContainer,
                        icon: Icons.error_outline,
                        title: l10n.errorInvalidInput,
                        child: SelectableText(
                          _error!,
                          style: TextStyle(
                            color: theme.palette.onDangerContainer,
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
                                      color: theme.palette.accent,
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
                                ? theme.palette.dangerContainer.withValues(
                                  alpha: 0.55,
                                )
                                : theme.palette.accentContainer.withValues(
                                  alpha: 0.55,
                                ),
                        foregroundColor:
                            _isExpired!
                                ? theme.palette.onDangerContainer
                                : theme.palette.onAccentContainer,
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
              )
              : _JwtCreateBody(
                algorithm: _algorithm,
                headerInput: _headerInput,
                payloadInput: _payloadInput,
                secret: _secret,
                output: _createdToken,
                error: _createError,
                onAlgorithmChanged: (value) {
                  setState(() => _algorithm = value);
                  _createToken();
                },
                onHeaderChanged: (value) {
                  setState(() => _headerInput = value);
                  _createToken();
                },
                onPayloadChanged: (value) {
                  setState(() => _payloadInput = value);
                  _createToken();
                },
                onSecretChanged: (value) {
                  setState(() => _secret = value);
                  _createToken();
                },
                onCreate: _createToken,
              ),
    );
  }
}

class _JwtCreateBody extends StatefulWidget {
  final JwtAlgorithm algorithm;
  final String headerInput;
  final String payloadInput;
  final String secret;
  final String output;
  final String? error;
  final ValueChanged<JwtAlgorithm> onAlgorithmChanged;
  final ValueChanged<String> onHeaderChanged;
  final ValueChanged<String> onPayloadChanged;
  final ValueChanged<String> onSecretChanged;
  final VoidCallback onCreate;

  const _JwtCreateBody({
    required this.algorithm,
    required this.headerInput,
    required this.payloadInput,
    required this.secret,
    required this.output,
    required this.error,
    required this.onAlgorithmChanged,
    required this.onHeaderChanged,
    required this.onPayloadChanged,
    required this.onSecretChanged,
    required this.onCreate,
  });

  @override
  State<_JwtCreateBody> createState() => _JwtCreateBodyState();
}

class _JwtCreateBodyState extends State<_JwtCreateBody> {
  late final TextEditingController _secretController;

  @override
  void initState() {
    super.initState();
    _secretController = TextEditingController(text: widget.secret);
  }

  @override
  void didUpdateWidget(covariant _JwtCreateBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.secret != _secretController.text) {
      _secretController.text = widget.secret;
    }
  }

  @override
  void dispose() {
    _secretController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ToolAdvancedOptions(
            title: l10n.labelAdvancedOptions,
            initiallyExpanded: true,
            child: Row(
              children: [
                Text(l10n.labelAlgorithm),
                const Spacer(),
                SegmentedButton<JwtAlgorithm>(
                  segments:
                      JwtAlgorithm.values
                          .map(
                            (value) => ButtonSegment(
                              value: value,
                              label: Text(value.name),
                            ),
                          )
                          .toList(),
                  selected: {widget.algorithm},
                  onSelectionChanged: (value) {
                    widget.onAlgorithmChanged(value.first);
                  },
                  style: ButtonStyle(visualDensity: VisualDensity.compact),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          InputPanel(
            label: l10n.labelHeader,
            value: widget.headerInput,
            onChanged: widget.onHeaderChanged,
            maxLines: 5,
          ),
          const SizedBox(height: 16),
          InputPanel(
            label: l10n.labelPayload,
            value: widget.payloadInput,
            onChanged: widget.onPayloadChanged,
            maxLines: 7,
          ),
          const SizedBox(height: 16),
          ToolPanel(
            title: l10n.labelSecret,
            child: TextField(
              controller: _secretController,
              obscureText: true,
              onChanged: widget.onSecretChanged,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: InputDecoration(hintText: l10n.hintJwtSecret),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: widget.onCreate,
            icon: const Icon(Icons.vpn_key_outlined, size: 18),
            label: Text(l10n.actionCreate),
          ),
          const SizedBox(height: 16),
          OutputPanel(
            label: l10n.outputLabel,
            value: widget.output,
            error: widget.error,
            toolbar: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CopyButton(text: widget.output),
                ShareButton(text: widget.output),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.messageJwtDecodeNotVerify,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.palette.textMuted,
            ),
          ),
        ],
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
                    color: theme.palette.accent,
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
                color: theme.palette.textMuted,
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
