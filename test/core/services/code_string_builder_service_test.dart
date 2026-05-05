import 'package:bitkit/core/services/code_string_builder_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CodeStringBuilderService', () {
    const service = CodeStringBuilderService();

    test('generates Java compatible concatenated strings by default', () {
      final result = service.build(
        'hello\nworld',
        options: const CodeStringBuilderOptions(
          language: CodeStringTargetLanguage.java,
        ),
      );

      expect(result.output, contains('String value = "hello\\n"'));
      expect(result.output, contains('+ "world";'));
      expect(result.output, isNot(contains('"""')));
    });

    test('generates Java modern text block when requested', () {
      final result = service.build(
        'hello\nworld',
        options: const CodeStringBuilderOptions(
          language: CodeStringTargetLanguage.java,
          compatibilityMode: CodeStringCompatibilityMode.modern,
          outputStyle: CodeStringOutputStyle.literal,
        ),
      );

      expect(result.output, contains('"""'));
      expect(result.modernSyntaxFellBack, isFalse);
    });

    test('falls back when Java modern text block conflicts', () {
      final result = service.build(
        'hello """ world',
        options: const CodeStringBuilderOptions(
          language: CodeStringTargetLanguage.java,
          compatibilityMode: CodeStringCompatibilityMode.modern,
          outputStyle: CodeStringOutputStyle.literal,
        ),
      );

      expect(result.output, isNot(contains('"""')));
      expect(result.modernSyntaxFellBack, isTrue);
    });

    test('escapes PHP dollars, backslashes, and quotes', () {
      final result = service.build(
        r'Price: $5 \ "ok"',
        options: const CodeStringBuilderOptions(
          language: CodeStringTargetLanguage.php,
        ),
      );

      expect(result.output, contains(r'\$5'));
      expect(result.output, contains(r'\\'));
      expect(result.output, contains(r'\"ok\"'));
      expect(result.output, startsWith(r'$value = '));
    });

    test('sanitizes variable names per language', () {
      expect(
        service.sanitizeVariableName(
          '123 bad-name',
          CodeStringTargetLanguage.java,
        ),
        '_123_bad_name',
      );
      expect(
        service.sanitizeVariableName(
          'total-price',
          CodeStringTargetLanguage.php,
        ),
        r'$total_price',
      );
    });

    test('preserves trailing newline by default', () {
      final result = service.build('a\n');

      expect(result.normalizedInput, 'a\n');
      expect(result.preservesTrailingNewline, isTrue);
      expect(result.lineCount, 2);
    });

    test('compact mode trims line ends and collapses blank lines', () {
      final result = service.build(
        'a   \n\n\nb   ',
        options: const CodeStringBuilderOptions(compactMode: true),
      );

      expect(result.normalizedInput, 'a\n\nb');
    });

    test('disabling text newlines folds whitespace to one line', () {
      final result = service.build(
        'a\n  b\t c',
        options: const CodeStringBuilderOptions(preserveTextNewlines: false),
      );

      expect(result.normalizedInput, 'a b c');
      expect(result.lineCount, 1);
    });

    test(
      'disabling code line breaks emits a single code line with explicit newlines',
      () {
        final result = service.build(
          'a\nb',
          options: const CodeStringBuilderOptions(keepCodeLineBreaks: false),
        );

        expect(result.output.contains('\n'), isFalse);
        expect(result.output, contains(r'a\nb'));
      },
    );
  });
}
