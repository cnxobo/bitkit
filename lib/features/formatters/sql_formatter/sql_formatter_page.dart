import 'package:flutter/material.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/sql_formatter_service.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:bitkit/core/widgets/input_output_panels.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';

class SqlFormatterPage extends StatefulWidget {
  final String? initialInput;

  const SqlFormatterPage({super.key, this.initialInput});

  @override
  State<SqlFormatterPage> createState() => _SqlFormatterPageState();
}

class _SqlFormatterPageState extends State<SqlFormatterPage> {
  static const _formatter = SqlFormatterService();

  String _input = '';
  String _output = '';
  String? _error;

  @override
  void initState() {
    super.initState();
    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      _format();
    }
  }

  @override
  void didUpdateWidget(covariant SqlFormatterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    _input = widget.initialInput ?? '';
    if (_input.isNotEmpty) {
      _format();
    } else {
      setState(() {
        _output = '';
        _error = null;
      });
    }
  }

  void _format() {
    if (_input.trim().isEmpty) {
      setState(() {
        _output = '';
        _error = null;
      });
      return;
    }
    try {
      setState(() {
        _output = _formatter.format(_input);
        _error = null;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _output = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ToolScaffold(
      title: l10n.toolSqlFormatter,
      icon: Icons.data_object,
      onClear: () {
        setState(() {
          _input = '';
          _output = '';
          _error = null;
        });
      },
      onPrimaryAction: _format,
      body: ToolBody(
        input: InputPanel(
          label: l10n.inputLabel,
          hint: l10n.hintPasteSql,
          value: _input,
          onChanged: (v) {
            setState(() => _input = v);
            _format();
          },
          toolbar: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              PasteButton(
                onPasted: (v) {
                  setState(() => _input = v);
                  _format();
                },
              ),
              ClearButton(
                onCleared: () {
                  setState(() {
                    _input = '';
                    _output = '';
                    _error = null;
                  });
                },
              ),
            ],
          ),
        ),
        output: OutputPanel(
          label: l10n.outputLabel,
          value: _output,
          error: _error,
          toolbar: Row(
            mainAxisSize: MainAxisSize.min,
            children: [CopyButton(text: _output), ShareButton(text: _output)],
          ),
        ),
      ),
    );
  }
}
