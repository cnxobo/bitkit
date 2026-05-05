import 'package:bitkit/app/home/clipboard_suggestion_controller.dart';
import 'package:bitkit/app/router/app_router.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
import 'package:bitkit/core/services/pending_tool_payload_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ClipboardSuggestionController', () {
    tearDown(() {
      appRouter.go('/');
      PendingToolPayloadStore.instance.clear();
    });

    test('builds prefilled routes for every clipboard match reason', () {
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );
      const clipboardText = 'clipboard value';
      const cases = <ClipboardMatchReason, String>{
        ClipboardMatchReason.jwt: 'jwt_decoder',
        ClipboardMatchReason.base64: 'base64_encoder',
        ClipboardMatchReason.binaryBase64: 'binary_base64',
        ClipboardMatchReason.colorHex: 'color_picker',
        ClipboardMatchReason.dateTime: 'date_time',
        ClipboardMatchReason.json: 'json_explorer',
        ClipboardMatchReason.yaml: 'json_yaml',
        ClipboardMatchReason.xml: 'xml_formatter',
        ClipboardMatchReason.svg: 'svg_preview',
        ClipboardMatchReason.sql: 'sql_formatter',
        ClipboardMatchReason.markdown: 'markdown_preview',
        ClipboardMatchReason.url: 'url_encoder',
        ClipboardMatchReason.codeString: 'code_extractor',
        ClipboardMatchReason.multilineText: 'code_string_builder',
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
        if (entry.key == ClipboardMatchReason.binaryBase64) {
          final payloadId = uri.queryParameters['payloadId'];
          expect(payloadId, isNotNull, reason: entry.key.name);
          final payload = PendingToolPayloadStore.instance.get(payloadId!);
          expect(payload, isA<PendingTextPayload>(), reason: entry.key.name);
        } else {
          expect(
            uri.queryParameters['prefill'],
            clipboardText,
            reason: entry.key.name,
          );
        }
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

    test('uses payloadId for large clipboard text', () {
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );
      final tool = findToolById('markdown_preview')!;
      final match = ClipboardToolMatch.suggest(
        toolId: tool.id,
        reason: ClipboardMatchReason.markdown,
      );
      final clipboardText = 'a' * (pendingToolPayloadPrefillLimit + 1);

      final location = controller.debugToolLocation(tool, match, clipboardText);
      final uri = Uri.parse(location);
      final payloadId = uri.queryParameters['payloadId'];

      expect(uri.queryParameters['prefill'], isNull);
      expect(payloadId, isNotNull);
      expect(PendingToolPayloadStore.instance.get(payloadId!), isNotNull);
    });

    test('uses payloadId for SVG Data URLs', () {
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );
      final tool = findToolById('svg_preview')!;
      final match = ClipboardToolMatch.suggest(
        toolId: tool.id,
        reason: ClipboardMatchReason.svg,
      );
      const clipboardText =
          'data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%2F%3E';

      final location = controller.debugToolLocation(tool, match, clipboardText);
      final uri = Uri.parse(location);

      expect(uri.queryParameters['prefill'], isNull);
      expect(uri.queryParameters['payloadId'], isNotNull);
    });

    test('none match clears state without navigating away', () {
      appRouter.go('/encoders/jwt');
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );

      controller.handleClipboardText('ordinary clipboard text');

      expect(currentRouteLocation, '/encoders/jwt');
      expect(controller.suggestion, isNull);
      expect(controller.autoOpenReturn, isNull);
    });

    test('suggest match is shown only on home', () {
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );

      appRouter.go('/');
      controller.handleClipboardText('{"user":"neo","id":1}');

      expect(controller.suggestion?.primaryTool.id, 'json_explorer');
      expect(currentRouteLocation, '/');

      appRouter.go('/encoders/jwt');
      controller.handleClipboardText('{"user":"trinity","id":2}');

      expect(controller.suggestion, isNull);
      expect(currentRouteLocation, '/encoders/jwt');
    });

    test('auto open still navigates and records return state', () {
      appRouter.go('/text/counter');
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );

      controller.handleClipboardText(
        '5L2g5b6I6L+R77yM5Lmf5b6I6L+c77yM5Zyo6ISR5rW36YeM77yM5Lmf5Zyo5b+D6YeM77yM5ZSv54us5LiN5Zyo5oiR6Lqr6L6544CC',
      );

      expect(currentRouteLocation, '/encoders/base64');
      expect(controller.autoOpenReturn?.previousLocation, '/text/counter');
      expect(controller.autoOpenReturn?.targetTool.id, 'base64_encoder');
    });

    test('auto opens binary Base64 tool for data URL', () {
      appRouter.go('/text/counter');
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );

      controller.handleClipboardText(
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
      );

      expect(currentRouteLocation, '/encoders/binary-base64');
      expect(controller.autoOpenReturn?.targetTool.id, 'binary_base64');
    });

    test('auto opens SVG preview for SVG source', () {
      appRouter.go('/text/counter');
      final controller = ClipboardSuggestionController(
        const ClipboardToolSuggester(),
      );

      controller.handleClipboardText(
        '<svg xmlns="http://www.w3.org/2000/svg"><rect width="10" height="10"/></svg>',
      );

      expect(currentRouteLocation, '/text/svg-preview');
      expect(controller.autoOpenReturn?.targetTool.id, 'svg_preview');
    });
  });
}
