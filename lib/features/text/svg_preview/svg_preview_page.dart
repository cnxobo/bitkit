import 'dart:convert';
import 'dart:io';

import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/core/services/pending_tool_payload_store.dart';
import 'package:bitkit/core/services/svg_preview_service.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgPreviewPage extends StatefulWidget {
  final String? initialInput;
  final String? payloadId;

  const SvgPreviewPage({super.key, this.initialInput, this.payloadId});

  @override
  State<SvgPreviewPage> createState() => _SvgPreviewPageState();
}

class _SvgPreviewPageState extends State<SvgPreviewPage> {
  static const _service = SvgPreviewService();
  static const _previewLimit = 6000;

  String _input = '';
  SvgPreviewResult? _result;
  String? _error;
  bool _loadingFile = false;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant SvgPreviewPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput &&
        widget.payloadId == oldWidget.payloadId) {
      return;
    }
    _applyInitialInput();
  }

  void _applyInitialInput() {
    final payloadId = widget.payloadId;
    if (payloadId != null && payloadId.isNotEmpty) {
      final payload = PendingToolPayloadStore.instance.take(payloadId);
      switch (payload) {
        case PendingTextPayload(value: final value):
          _input = value;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _parseInput();
          });
        case PendingBytesPayload(value: final value):
          _input = utf8.decode(value);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _parseInput();
          });
        case null:
          _error = 'Payload has expired.';
      }
      return;
    }

    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _parseInput();
      });
    }
  }

  void _parseInput() {
    if (_input.trim().isEmpty) {
      setState(() {
        _result = null;
        _error = null;
      });
      return;
    }

    try {
      final result = _service.parse(_input);
      setState(() {
        _result = result;
        _error = null;
      });
    } catch (e) {
      setState(() {
        _result = null;
        _error = e.toString();
      });
    }
  }

  Future<void> _openFile() async {
    setState(() => _loadingFile = true);
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['svg'],
        withData: false,
      );
      final file = picked?.files.single;
      if (file == null) return;
      if (file.size > svgPreviewMaxBytes) {
        throw FormatException(
          'SVG is larger than ${formatSvgBytes(svgPreviewMaxBytes)}.',
        );
      }
      final text =
          file.bytes == null
              ? await File(file.path!).readAsString()
              : utf8.decode(file.bytes!);
      setState(() => _input = text);
      _parseInput();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _result = null;
        _error = e.toString();
      });
    } finally {
      if (mounted) setState(() => _loadingFile = false);
    }
  }

  void _clear() {
    setState(() {
      _input = '';
      _result = null;
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width < 900;
    return ToolScaffold(
      title: l10n.toolSvgPreview,
      icon: Icons.polyline_outlined,
      actions: [
        IconButton(
          tooltip: l10n.svgPreviewOpenFile,
          icon:
              _loadingFile
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Icon(Icons.folder_open_outlined),
          onPressed: _loadingFile ? null : _openFile,
        ),
      ],
      onClear: _clear,
      onPrimaryAction: _parseInput,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal(context),
          0,
          AppSpacing.pageHorizontal(context),
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InputPanel(
              label: l10n.svgPreviewInput,
              hint: l10n.svgPreviewInputHint,
              value: _input,
              onChanged: (value) {
                setState(() => _input = value);
                _parseInput();
              },
              minHeight: compact ? 180 : 220,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasteButton(
                    onPasted: (value) {
                      setState(() => _input = value);
                      _parseInput();
                    },
                  ),
                  ClearButton(onCleared: _clear),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SvgSummary(result: _result, error: _error),
            const SizedBox(height: AppSpacing.lg),
            _SvgPreview(result: _result, error: _error),
            const SizedBox(height: AppSpacing.lg),
            OutputPanel(
              label: l10n.svgPreviewSource,
              value: _previewText(_result?.source ?? ''),
              minHeight: compact ? 150 : 180,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CopyButton(text: _result?.source ?? ''),
                  ShareButton(text: _result?.source ?? ''),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutputPanel(
              label: l10n.svgPreviewDataUrl,
              value: _previewText(_result?.dataUrl ?? ''),
              minHeight: compact ? 150 : 180,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CopyButton(text: _result?.dataUrl ?? ''),
                  ShareButton(text: _result?.dataUrl ?? ''),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _previewText(String value) {
    if (value.length <= _previewLimit) return value;
    return '${value.substring(0, _previewLimit)}\n...';
  }
}

class _SvgSummary extends StatelessWidget {
  final SvgPreviewResult? result;
  final String? error;

  const _SvgSummary({required this.result, required this.error});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final result = this.result;
    return ToolPanel(
      title: l10n.svgPreviewDetails,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.palette.panelBackground,
          borderRadius: AppRadii.mdRadius,
          border: Border.all(
            color: error == null ? theme.palette.border : theme.palette.danger,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _InfoRow(
              l10n.svgPreviewSourceKind,
              result == null ? '-' : _sourceKindLabel(l10n, result.sourceKind),
            ),
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(
              l10n.svgPreviewSize,
              result == null ? '-' : formatSvgBytes(result.byteLength),
            ),
            const SizedBox(height: AppSpacing.sm),
            _InfoRow(
              l10n.svgPreviewSecurity,
              result == null ? '-' : l10n.svgPreviewSafeStatic,
            ),
            if (error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.palette.danger,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _sourceKindLabel(AppLocalizations l10n, SvgPreviewSourceKind kind) {
    return switch (kind) {
      SvgPreviewSourceKind.source => l10n.svgPreviewKindSource,
      SvgPreviewSourceKind.dataUrlUtf8 => l10n.svgPreviewKindDataUrl,
      SvgPreviewSourceKind.dataUrlBase64 => l10n.svgPreviewKindBase64DataUrl,
    };
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.palette.textMuted,
            ),
          ),
        ),
        Expanded(
          child: SelectableText(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _SvgPreview extends StatelessWidget {
  final SvgPreviewResult? result;
  final String? error;

  const _SvgPreview({required this.result, required this.error});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final result = this.result;
    return ToolPanel(
      title: l10n.labelPreview,
      child: Container(
        constraints: const BoxConstraints(minHeight: 220, maxHeight: 420),
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.palette.panelBackground,
          borderRadius: AppRadii.mdRadius,
          border: Border.all(color: theme.palette.border),
        ),
        child: Center(
          child:
              result == null
                  ? Text(
                    error == null
                        ? l10n.messagePreviewWillAppear
                        : l10n.svgPreviewPreviewUnavailable,
                    style: TextStyle(color: theme.palette.textMuted),
                  )
                  : SvgPicture.string(
                    result.source,
                    key: const Key('svg_preview_rendered'),
                    fit: BoxFit.contain,
                    placeholderBuilder:
                        (_) => const CircularProgressIndicator(strokeWidth: 2),
                  ),
        ),
      ),
    );
  }
}
