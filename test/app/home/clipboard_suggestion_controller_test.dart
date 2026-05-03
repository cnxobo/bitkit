import 'package:bitkit/app/home/clipboard_suggestion_controller.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClipboardSuggestionController', () {
    test('builds prefilled routes for every clipboard match reason', () {
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );
      const clipboardText = 'clipboard value';
      const cases = <ClipboardMatchReason, String>{
        ClipboardMatchReason.jwt: 'jwt_decoder',
        ClipboardMatchReason.base64: 'base64_encoder',
        ClipboardMatchReason.colorHex: 'color_picker',
        ClipboardMatchReason.dateTime: 'date_time',
        ClipboardMatchReason.json: 'json_explorer',
        ClipboardMatchReason.yaml: 'json_yaml',
        ClipboardMatchReason.xml: 'xml_formatter',
        ClipboardMatchReason.sql: 'sql_formatter',
        ClipboardMatchReason.markdown: 'markdown_preview',
        ClipboardMatchReason.url: 'url_encoder',
        ClipboardMatchReason.codeString: 'code_extractor',
      };

      for (final entry in cases.entries) {
        final tool = findToolById(entry.value)!;
        final match = ClipboardToolMatch.suggest(
          toolId: tool.id,
          reason: entry.key,
        );

        final location = controller.debugToolLocation(
          tool,
          match,
          clipboardText,
        );
        final uri = Uri.parse(location);

        expect(uri.path, tool.routePath, reason: entry.key.name);
        expect(
          uri.queryParameters['prefill'],
          clipboardText,
          reason: entry.key.name,
        );
      }
    });

    test('adds mode parameters for directional tools', () {
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );

      String modeFor(String toolId, ClipboardMatchReason reason) {
        final tool = findToolById(toolId)!;
        final match = ClipboardToolMatch.suggest(
          toolId: tool.id,
          reason: reason,
        );
        return Uri.parse(
          controller.debugToolLocation(tool, match, 'value'),
        ).queryParameters['mode']!;
      }

      expect(modeFor('base64_encoder', ClipboardMatchReason.base64), 'decode');
      expect(modeFor('json_yaml', ClipboardMatchReason.yaml), 'yamlToJson');
      expect(modeFor('url_encoder', ClipboardMatchReason.url), 'encode');
    });
  });
}
