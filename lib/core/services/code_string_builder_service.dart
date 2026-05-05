enum CodeStringTargetLanguage {
  javascript,
  typescript,
  python,
  dart,
  java,
  csharp,
  go,
  rust,
  php,
}

enum CodeStringCompatibilityMode { compatible, modern }

enum CodeStringOutputStyle { literal, concatenated, escapedSingleLine }

class CodeStringBuilderOptions {
  final CodeStringTargetLanguage language;
  final CodeStringCompatibilityMode compatibilityMode;
  final CodeStringOutputStyle outputStyle;
  final String variableName;
  final bool includeAssignment;
  final bool preserveTextNewlines;
  final bool keepCodeLineBreaks;
  final bool compactMode;

  const CodeStringBuilderOptions({
    this.language = CodeStringTargetLanguage.javascript,
    this.compatibilityMode = CodeStringCompatibilityMode.compatible,
    this.outputStyle = CodeStringOutputStyle.concatenated,
    this.variableName = 'value',
    this.includeAssignment = true,
    this.preserveTextNewlines = true,
    this.keepCodeLineBreaks = true,
    this.compactMode = false,
  });

  CodeStringBuilderOptions copyWith({
    CodeStringTargetLanguage? language,
    CodeStringCompatibilityMode? compatibilityMode,
    CodeStringOutputStyle? outputStyle,
    String? variableName,
    bool? includeAssignment,
    bool? preserveTextNewlines,
    bool? keepCodeLineBreaks,
    bool? compactMode,
  }) {
    return CodeStringBuilderOptions(
      language: language ?? this.language,
      compatibilityMode: compatibilityMode ?? this.compatibilityMode,
      outputStyle: outputStyle ?? this.outputStyle,
      variableName: variableName ?? this.variableName,
      includeAssignment: includeAssignment ?? this.includeAssignment,
      preserveTextNewlines: preserveTextNewlines ?? this.preserveTextNewlines,
      keepCodeLineBreaks: keepCodeLineBreaks ?? this.keepCodeLineBreaks,
      compactMode: compactMode ?? this.compactMode,
    );
  }
}

class CodeStringBuilderResult {
  final String output;
  final String normalizedInput;
  final int characterCount;
  final int lineCount;
  final bool preservesTrailingNewline;
  final bool modernSyntaxFellBack;

  const CodeStringBuilderResult({
    required this.output,
    required this.normalizedInput,
    required this.characterCount,
    required this.lineCount,
    required this.preservesTrailingNewline,
    required this.modernSyntaxFellBack,
  });
}

class CodeStringBuilderService {
  const CodeStringBuilderService();

  CodeStringBuilderResult build(
    String input, {
    CodeStringBuilderOptions options = const CodeStringBuilderOptions(),
  }) {
    final normalizedInput = _normalizeInput(input, options);
    final code = _buildExpression(normalizedInput, options);
    final variable = sanitizeVariableName(
      options.variableName,
      options.language,
    );
    final output =
        options.includeAssignment
            ? _assignment(code.expression, variable, options.language)
            : code.expression;

    return CodeStringBuilderResult(
      output: output,
      normalizedInput: normalizedInput,
      characterCount: normalizedInput.length,
      lineCount:
          normalizedInput.isEmpty
              ? 0
              : '\n'.allMatches(normalizedInput).length + 1,
      preservesTrailingNewline: normalizedInput.endsWith('\n'),
      modernSyntaxFellBack: code.modernSyntaxFellBack,
    );
  }

  String sanitizeVariableName(String input, CodeStringTargetLanguage language) {
    var cleaned = input.trim();
    if (cleaned.startsWith(r'$')) cleaned = cleaned.substring(1);
    cleaned = cleaned.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
    cleaned = cleaned.replaceAll(RegExp(r'_+'), '_');
    if (cleaned.isEmpty) cleaned = 'value';
    if (RegExp(r'^[0-9]').hasMatch(cleaned)) cleaned = '_$cleaned';
    return language == CodeStringTargetLanguage.php ? '\$$cleaned' : cleaned;
  }

  _ExpressionResult _buildExpression(
    String value,
    CodeStringBuilderOptions options,
  ) {
    if (!options.keepCodeLineBreaks ||
        options.outputStyle == CodeStringOutputStyle.escapedSingleLine) {
      return _ExpressionResult(_normalString(value, options.language));
    }

    if (options.outputStyle == CodeStringOutputStyle.literal &&
        options.compatibilityMode == CodeStringCompatibilityMode.modern) {
      final literal = _modernLiteral(value, options.language);
      if (literal != null) return _ExpressionResult(literal);
      return _ExpressionResult(
        _concatenated(value, options.language),
        modernSyntaxFellBack: true,
      );
    }

    return _ExpressionResult(_concatenated(value, options.language));
  }

  String _normalizeInput(String input, CodeStringBuilderOptions options) {
    var text = input;
    if (options.compactMode) {
      if (options.preserveTextNewlines) {
        text = _trimLineEnds(text);
        text = _collapseBlankLines(text);
      } else {
        text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
      }
    }

    if (!options.preserveTextNewlines) {
      text = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    }
    return text;
  }

  String _trimLineEnds(String value) {
    final hadTrailingNewline = value.endsWith('\n');
    final lines = value.split('\n').map((line) => line.trimRight()).toList();
    var result = lines.join('\n');
    if (hadTrailingNewline && !result.endsWith('\n')) result += '\n';
    return result;
  }

  String _collapseBlankLines(String value) {
    return value.replaceAll(RegExp(r'\n[ \t]*\n+'), '\n\n');
  }

  String _normalString(String value, CodeStringTargetLanguage language) {
    return switch (language) {
      CodeStringTargetLanguage.python => '"${_escapeDouble(value)}"',
      CodeStringTargetLanguage.php => '"${_escapePhp(value)}"',
      CodeStringTargetLanguage.dart => '"${_escapeDart(value)}"',
      _ => '"${_escapeDouble(value)}"',
    };
  }

  String _concatenated(String value, CodeStringTargetLanguage language) {
    if (!value.contains('\n')) return _normalString(value, language);

    final parts = _splitPreservingNewlines(value);
    final quoted = parts.map((part) => _normalString(part, language)).toList();
    final joiner = _concatJoiner(language);
    return quoted.join(joiner);
  }

  List<String> _splitPreservingNewlines(String value) {
    final pieces = <String>[];
    var start = 0;
    for (var i = 0; i < value.length; i++) {
      if (value.codeUnitAt(i) == 10) {
        pieces.add(value.substring(start, i + 1));
        start = i + 1;
      }
    }
    if (start < value.length) pieces.add(value.substring(start));
    return pieces;
  }

  String _concatJoiner(CodeStringTargetLanguage language) {
    return switch (language) {
      CodeStringTargetLanguage.python => ' \\\n    ',
      CodeStringTargetLanguage.php => "\n    . ",
      _ => '\n    + ',
    };
  }

  String? _modernLiteral(String value, CodeStringTargetLanguage language) {
    return switch (language) {
      CodeStringTargetLanguage.javascript ||
      CodeStringTargetLanguage.typescript => _jsTemplate(value),
      CodeStringTargetLanguage.python => _tripleQuoted(value),
      CodeStringTargetLanguage.dart => _dartTripleQuoted(value),
      CodeStringTargetLanguage.java => _javaTextBlock(value),
      CodeStringTargetLanguage.csharp => _csharpRawString(value),
      CodeStringTargetLanguage.go => _goRawString(value),
      CodeStringTargetLanguage.rust => _rustRawString(value),
      CodeStringTargetLanguage.php => _phpNowdoc(value),
    };
  }

  String _jsTemplate(String value) {
    final escaped = value
        .replaceAll('\\', r'\\')
        .replaceAll('`', r'\`')
        .replaceAll(r'${', r'\${');
    return '`$escaped`';
  }

  String? _tripleQuoted(String value) {
    if (!value.contains("'''")) return "'''$value'''";
    if (!value.contains('"""')) return '"""$value"""';
    return null;
  }

  String? _dartTripleQuoted(String value) {
    if (value.contains("'''") || value.contains(r'$')) return null;
    return "'''$value'''";
  }

  String? _javaTextBlock(String value) {
    if (value.contains('"""')) return null;
    return '"""\n$value\n"""';
  }

  String? _csharpRawString(String value) {
    if (value.contains('"""')) return null;
    return '"""\n$value\n"""';
  }

  String? _goRawString(String value) {
    if (value.contains('`')) return null;
    return '`$value`';
  }

  String _rustRawString(String value) {
    var hashes = 1;
    while (value.contains('"${_repeat('#', hashes)}')) {
      hashes++;
    }
    final fence = _repeat('#', hashes);
    return 'r$fence"$value"$fence';
  }

  String? _phpNowdoc(String value) {
    const marker = 'TEXT';
    if (value.split('\n').any((line) => line.trim() == marker)) return null;
    return "<<<'$marker'\n$value\n$marker";
  }

  String _assignment(
    String expression,
    String variable,
    CodeStringTargetLanguage language,
  ) {
    return switch (language) {
      CodeStringTargetLanguage.javascript => 'const $variable = $expression;',
      CodeStringTargetLanguage.typescript =>
        'const $variable: string = $expression;',
      CodeStringTargetLanguage.python => '$variable = $expression',
      CodeStringTargetLanguage.dart => 'final $variable = $expression;',
      CodeStringTargetLanguage.java => 'String $variable = $expression;',
      CodeStringTargetLanguage.csharp => 'string $variable = $expression;',
      CodeStringTargetLanguage.go => '$variable := $expression',
      CodeStringTargetLanguage.rust => 'let $variable = $expression;',
      CodeStringTargetLanguage.php => '$variable = $expression;',
    };
  }

  String _escapeDouble(String value) {
    return value
        .replaceAll('\\', r'\\')
        .replaceAll('\r', r'\r')
        .replaceAll('\n', r'\n')
        .replaceAll('\t', r'\t')
        .replaceAll('"', r'\"');
  }

  String _escapeDart(String value) {
    return _escapeDouble(value).replaceAll(r'$', r'\$');
  }

  String _escapePhp(String value) {
    return _escapeDouble(value).replaceAll(r'$', r'\$');
  }

  String _repeat(String value, int count) {
    return List.filled(count, value).join();
  }
}

class _ExpressionResult {
  final String expression;
  final bool modernSyntaxFellBack;

  const _ExpressionResult(this.expression, {this.modernSyntaxFellBack = false});
}
