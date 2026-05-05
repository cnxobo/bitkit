import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/core/services/code_string_builder_service.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:flutter/material.dart';

class CodeStringBuilderPage extends StatefulWidget {
  final String? initialInput;

  const CodeStringBuilderPage({super.key, this.initialInput});

  @override
  State<CodeStringBuilderPage> createState() => _CodeStringBuilderPageState();
}

class _CodeStringBuilderPageState extends State<CodeStringBuilderPage> {
  static const _builder = CodeStringBuilderService();

  final _variableController = TextEditingController(text: 'value');

  String _input = '';
  String _variableName = 'value';
  CodeStringTargetLanguage _language = CodeStringTargetLanguage.javascript;
  CodeStringCompatibilityMode _compatibilityMode =
      CodeStringCompatibilityMode.compatible;
  CodeStringOutputStyle _outputStyle = CodeStringOutputStyle.concatenated;
  bool _includeAssignment = true;
  bool _preserveTextNewlines = true;
  bool _keepCodeLineBreaks = true;
  bool _compactMode = false;
  late CodeStringBuilderResult _result;

  @override
  void initState() {
    super.initState();
    _input = widget.initialInput ?? '';
    _result = _convert();
  }

  @override
  void didUpdateWidget(covariant CodeStringBuilderPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    _input = widget.initialInput ?? '';
    _reconvert();
  }

  CodeStringBuilderOptions get _options => CodeStringBuilderOptions(
    language: _language,
    compatibilityMode: _compatibilityMode,
    outputStyle: _outputStyle,
    variableName: _variableName,
    includeAssignment: _includeAssignment,
    preserveTextNewlines: _preserveTextNewlines,
    keepCodeLineBreaks: _keepCodeLineBreaks,
    compactMode: _compactMode,
  );

  CodeStringBuilderResult _convert() {
    return _builder.build(_input, options: _options);
  }

  void _reconvert() {
    setState(() {
      _result = _convert();
    });
  }

  void _clear() {
    setState(() {
      _input = '';
      _result = _convert();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final compact = MediaQuery.sizeOf(context).width < 900;
    return ToolScaffold(
      title: l10n.toolCodeStringBuilder,
      icon: Icons.integration_instructions_outlined,
      onClear: _clear,
      onPrimaryAction: _reconvert,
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
            _OptionsPanel(
              language: _language,
              compatibilityMode: _compatibilityMode,
              outputStyle: _outputStyle,
              variableController: _variableController,
              includeAssignment: _includeAssignment,
              preserveTextNewlines: _preserveTextNewlines,
              keepCodeLineBreaks: _keepCodeLineBreaks,
              compactMode: _compactMode,
              onLanguageChanged: (value) {
                _language = value;
                _reconvert();
              },
              onCompatibilityChanged: (value) {
                _compatibilityMode = value;
                _reconvert();
              },
              onOutputStyleChanged: (value) {
                _outputStyle = value;
                _reconvert();
              },
              onVariableNameChanged: (value) {
                _variableName = value;
                _reconvert();
              },
              onIncludeAssignmentChanged: (value) {
                _includeAssignment = value;
                _reconvert();
              },
              onPreserveTextNewlinesChanged: (value) {
                _preserveTextNewlines = value;
                _reconvert();
              },
              onKeepCodeLineBreaksChanged: (value) {
                _keepCodeLineBreaks = value;
                _reconvert();
              },
              onCompactModeChanged: (value) {
                _compactMode = value;
                _reconvert();
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _StatsPanel(result: _result),
            const SizedBox(height: AppSpacing.lg),
            compact
                ? Column(
                  children: [
                    _inputPanel(l10n, compact),
                    const SizedBox(height: AppSpacing.lg),
                    _outputPanel(l10n, compact),
                  ],
                )
                : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _inputPanel(l10n, compact)),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(child: _outputPanel(l10n, compact)),
                  ],
                ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _variableController.dispose();
    super.dispose();
  }

  Widget _inputPanel(AppLocalizations l10n, bool compact) {
    return InputPanel(
      label: l10n.builderInput,
      hint: l10n.builderInputHint,
      value: _input,
      onChanged: (value) {
        _input = value;
        _reconvert();
      },
      minHeight: compact ? 220 : 320,
      toolbar: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PasteButton(
            onPasted: (value) {
              _input = value;
              _reconvert();
            },
          ),
          ClearButton(onCleared: _clear),
        ],
      ),
    );
  }

  Widget _outputPanel(AppLocalizations l10n, bool compact) {
    return OutputPanel(
      label: l10n.builderOutput,
      value: _result.output,
      minHeight: compact ? 220 : 320,
      toolbar: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CopyButton(text: _result.output),
          ShareButton(text: _result.output),
        ],
      ),
    );
  }
}

class _OptionsPanel extends StatelessWidget {
  final CodeStringTargetLanguage language;
  final CodeStringCompatibilityMode compatibilityMode;
  final CodeStringOutputStyle outputStyle;
  final TextEditingController variableController;
  final bool includeAssignment;
  final bool preserveTextNewlines;
  final bool keepCodeLineBreaks;
  final bool compactMode;
  final ValueChanged<CodeStringTargetLanguage> onLanguageChanged;
  final ValueChanged<CodeStringCompatibilityMode> onCompatibilityChanged;
  final ValueChanged<CodeStringOutputStyle> onOutputStyleChanged;
  final ValueChanged<String> onVariableNameChanged;
  final ValueChanged<bool> onIncludeAssignmentChanged;
  final ValueChanged<bool> onPreserveTextNewlinesChanged;
  final ValueChanged<bool> onKeepCodeLineBreaksChanged;
  final ValueChanged<bool> onCompactModeChanged;

  const _OptionsPanel({
    required this.language,
    required this.compatibilityMode,
    required this.outputStyle,
    required this.variableController,
    required this.includeAssignment,
    required this.preserveTextNewlines,
    required this.keepCodeLineBreaks,
    required this.compactMode,
    required this.onLanguageChanged,
    required this.onCompatibilityChanged,
    required this.onOutputStyleChanged,
    required this.onVariableNameChanged,
    required this.onIncludeAssignmentChanged,
    required this.onPreserveTextNewlinesChanged,
    required this.onKeepCodeLineBreaksChanged,
    required this.onCompactModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ToolSection(
      title: l10n.labelOptions,
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _Dropdown<CodeStringTargetLanguage>(
            label: l10n.builderLanguage,
            value: language,
            values: CodeStringTargetLanguage.values,
            labelFor: (value) => _languageLabel(value),
            onChanged: onLanguageChanged,
          ),
          _Dropdown<CodeStringCompatibilityMode>(
            label: l10n.builderCompatibility,
            value: compatibilityMode,
            values: CodeStringCompatibilityMode.values,
            labelFor:
                (value) =>
                    value == CodeStringCompatibilityMode.compatible
                        ? l10n.builderCompatible
                        : l10n.builderModern,
            onChanged: onCompatibilityChanged,
          ),
          _Dropdown<CodeStringOutputStyle>(
            label: l10n.builderOutputStyle,
            value: outputStyle,
            values: CodeStringOutputStyle.values,
            labelFor:
                (value) => switch (value) {
                  CodeStringOutputStyle.literal => l10n.builderStyleLiteral,
                  CodeStringOutputStyle.concatenated =>
                    l10n.builderStyleConcatenated,
                  CodeStringOutputStyle.escapedSingleLine =>
                    l10n.builderStyleSingleLine,
                },
            onChanged: onOutputStyleChanged,
          ),
          SizedBox(
            width: 180,
            child: TextField(
              controller: variableController,
              onChanged: onVariableNameChanged,
              decoration: InputDecoration(labelText: l10n.builderVariableName),
            ),
          ),
          _SwitchOption(
            label: l10n.builderIncludeAssignment,
            value: includeAssignment,
            onChanged: onIncludeAssignmentChanged,
          ),
          _SwitchOption(
            label: l10n.builderPreserveTextNewlines,
            value: preserveTextNewlines,
            onChanged: onPreserveTextNewlinesChanged,
          ),
          _SwitchOption(
            label: l10n.builderKeepCodeLineBreaks,
            value: keepCodeLineBreaks,
            onChanged: onKeepCodeLineBreaksChanged,
          ),
          _SwitchOption(
            label: l10n.builderCompactMode,
            value: compactMode,
            onChanged: onCompactModeChanged,
          ),
        ],
      ),
    );
  }

  String _languageLabel(CodeStringTargetLanguage language) {
    return switch (language) {
      CodeStringTargetLanguage.javascript => 'JavaScript',
      CodeStringTargetLanguage.typescript => 'TypeScript',
      CodeStringTargetLanguage.python => 'Python',
      CodeStringTargetLanguage.dart => 'Dart',
      CodeStringTargetLanguage.java => 'Java',
      CodeStringTargetLanguage.csharp => 'C#',
      CodeStringTargetLanguage.go => 'Go',
      CodeStringTargetLanguage.rust => 'Rust',
      CodeStringTargetLanguage.php => 'PHP',
    };
  }
}

class _Dropdown<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<T> values;
  final String Function(T value) labelFor;
  final ValueChanged<T> onChanged;

  const _Dropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.labelFor,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<T>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label),
        items:
            values
                .map(
                  (item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      labelFor(item),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
        onChanged: (value) {
          if (value != null) onChanged(value);
        },
      ),
    );
  }
}

class _SwitchOption extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SwitchOption({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        title: Text(label),
        dense: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }
}

class _StatsPanel extends StatelessWidget {
  final CodeStringBuilderResult result;

  const _StatsPanel({required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return ToolSection(
      title: l10n.builderNormalizedInput,
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          _StatChip(
            label: l10n.labelCharacters,
            value: '${result.characterCount}',
          ),
          _StatChip(label: l10n.labelLines, value: '${result.lineCount}'),
          _StatChip(
            label: l10n.builderTrailingNewline,
            value:
                result.preservesTrailingNewline
                    ? l10n.builderYes
                    : l10n.builderNo,
          ),
          if (result.modernSyntaxFellBack)
            Chip(
              label: Text(l10n.builderModernFallback),
              backgroundColor: theme.palette.accentContainer,
              labelStyle: TextStyle(color: theme.palette.onAccentContainer),
            ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;

  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: theme.palette.secondaryContainer,
      labelStyle: TextStyle(color: theme.palette.onSecondaryContainer),
    );
  }
}
