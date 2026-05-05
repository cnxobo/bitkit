import 'dart:io';
import 'dart:typed_data';

import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/core/services/binary_base64_service.dart';
import 'package:bitkit/core/services/pending_tool_payload_store.dart';
import 'package:bitkit/core/utils/app_feedback.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class BinaryBase64Page extends StatefulWidget {
  final String? initialInput;
  final String? payloadId;

  const BinaryBase64Page({super.key, this.initialInput, this.payloadId});

  @override
  State<BinaryBase64Page> createState() => _BinaryBase64PageState();
}

class _BinaryBase64PageState extends State<BinaryBase64Page> {
  static const _service = BinaryBase64Service();
  static const _previewLimit = 6000;

  String _input = '';
  BinaryBase64Result? _result;
  String? _error;
  bool _loadingFile = false;

  @override
  void initState() {
    super.initState();
    _applyInitialInput();
  }

  @override
  void didUpdateWidget(covariant BinaryBase64Page oldWidget) {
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
        case PendingBytesPayload(value: final value, fileName: final fileName):
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _applyBytes(value, fileName: fileName);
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
      final result = _service.parseText(_input);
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
      final picked = await FilePicker.pickFiles(withData: false);
      final file = picked?.files.single;
      if (file == null) return;
      if (file.size > binaryBase64MaxBytes) {
        throw FormatException(
          'File is larger than ${formatBinaryBytes(binaryBase64MaxBytes)}.',
        );
      }
      final bytes =
          file.bytes ??
          (file.path == null
              ? Uint8List(0)
              : await File(file.path!).readAsBytes());
      _applyBytes(Uint8List.fromList(bytes), fileName: file.name);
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

  void _applyBytes(Uint8List bytes, {String? fileName}) {
    try {
      final result = _service.fromFileBytes(bytes, fileName: fileName);
      setState(() {
        _input = result.dataUrl;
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

  void _clear() {
    setState(() {
      _input = '';
      _result = null;
      _error = null;
    });
  }

  Future<void> _shareDecodedFile() async {
    final result = _result;
    if (result == null) {
      AppFeedback.nothingToCopy(context);
      return;
    }
    await Share.shareXFiles([
      XFile.fromData(
        result.bytes,
        mimeType: result.mimeType,
        name: result.suggestedFileName,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width < 900;
    return ToolScaffold(
      title: l10n.toolBinaryBase64,
      icon: Icons.image_search_outlined,
      actions: [
        IconButton(
          tooltip: l10n.binaryBase64OpenFile,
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
              label: l10n.binaryBase64Input,
              hint: l10n.binaryBase64InputHint,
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
            _ResultSummary(result: _result, error: _error),
            const SizedBox(height: AppSpacing.lg),
            if (_result?.canPreview == true) ...[
              _ImagePreview(result: _result!),
              const SizedBox(height: AppSpacing.lg),
            ],
            OutputPanel(
              label: l10n.binaryBase64DataUrl,
              value: _previewText(_result?.dataUrl ?? ''),
              error: _error,
              minHeight: compact ? 150 : 180,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CopyButton(text: _result?.dataUrl ?? ''),
                  ShareButton(text: _result?.dataUrl ?? ''),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            OutputPanel(
              label: l10n.labelBase64,
              value: _previewText(_result?.base64Text ?? ''),
              minHeight: compact ? 150 : 180,
              toolbar: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CopyButton(text: _result?.base64Text ?? ''),
                  ShareButton(text: _result?.base64Text ?? ''),
                  ActionButton(
                    icon: Icons.ios_share,
                    tooltip: l10n.binaryBase64ShareDecodedFile,
                    onPressed: _shareDecodedFile,
                  ),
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

class _ResultSummary extends StatelessWidget {
  final BinaryBase64Result? result;
  final String? error;

  const _ResultSummary({required this.result, required this.error});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final result = this.result;
    final rows =
        result == null
            ? [
              _InfoRow(l10n.binaryBase64MimeType, '-'),
              _InfoRow(l10n.binaryBase64Size, '-'),
              _InfoRow(l10n.labelPreview, '-'),
            ]
            : [
              _InfoRow(l10n.binaryBase64MimeType, result.mimeType),
              _InfoRow(
                l10n.binaryBase64Size,
                formatBinaryBytes(result.byteLength),
              ),
              _InfoRow(
                l10n.labelPreview,
                result.canPreview
                    ? l10n.binaryBase64PreviewAvailable
                    : l10n.binaryBase64PreviewUnavailable,
              ),
            ];

    return ToolPanel(
      title: l10n.binaryBase64Details,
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
            ...rows.map(
              (row) => Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: row,
              ),
            ),
            if (result?.warning != null)
              Text(
                result!.warning!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.palette.accent,
                ),
              ),
            if (error != null)
              Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.palette.danger,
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
    return Row(
      children: [
        SizedBox(
          width: 120,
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

class _ImagePreview extends StatelessWidget {
  final BinaryBase64Result result;

  const _ImagePreview({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ToolPanel(
      title: l10n.labelPreview,
      child: Container(
        constraints: const BoxConstraints(minHeight: 180, maxHeight: 360),
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.palette.panelBackground,
          borderRadius: AppRadii.mdRadius,
          border: Border.all(color: theme.palette.border),
        ),
        child: Center(
          child: Image.memory(
            result.bytes,
            key: const Key('binary_base64_image_preview'),
            fit: BoxFit.contain,
            errorBuilder:
                (_, __, ___) => Text(l10n.binaryBase64PreviewUnavailable),
          ),
        ),
      ),
    );
  }
}
