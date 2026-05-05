import 'package:bitkit/app/router/app_router.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
import 'package:bitkit/core/services/pending_tool_payload_store.dart';
import 'package:bitkit/core/utils/clipboard_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final clipboardToolSuggesterProvider = Provider<ClipboardToolSuggester>((ref) {
  return const ClipboardToolSuggester();
});

final clipboardSuggestionProvider =
    ChangeNotifierProvider<ClipboardSuggestionController>((ref) {
      final suggester = ref.watch(clipboardToolSuggesterProvider);
      return ClipboardSuggestionController(suggester);
    });

class ClipboardSuggestionController extends ChangeNotifier {
  ClipboardSuggestionController(this._suggester);

  final ClipboardToolSuggester _suggester;

  ClipboardToolSuggestion? _suggestion;
  ClipboardAutoOpenReturn? _autoOpenReturn;
  String? _lastHandledClipboard;

  ClipboardToolSuggestion? get suggestion => _suggestion;
  ClipboardAutoOpenReturn? get autoOpenReturn => _autoOpenReturn;

  Future<void> handleWindowActivated() async {
    try {
      final clipboardText = await pasteFromClipboard();
      handleClipboardText(clipboardText);
    } catch (_) {
      return;
    }
  }

  @visibleForTesting
  void handleClipboardText(String? clipboardText) {
    final normalized = clipboardText?.trim();
    if (normalized == null || normalized.isEmpty) return;
    if (_lastHandledClipboard == normalized) return;

    _lastHandledClipboard = normalized;
    final match = _suggester.analyze(normalized);

    switch (match.type) {
      case ClipboardMatchType.none:
        _suggestion = null;
        _autoOpenReturn = null;
        notifyListeners();
      case ClipboardMatchType.suggest:
        if (currentRouteLocation != '/') {
          _suggestion = null;
          _autoOpenReturn = null;
          notifyListeners();
          return;
        }
        final tool = findToolById(match.primaryToolId!);
        if (tool == null) return;
        _autoOpenReturn = null;
        _suggestion = ClipboardToolSuggestion(
          primaryTool: tool,
          alternatives:
              match.alternativeToolIds
                  .map(findToolById)
                  .whereType<ToolDefinition>()
                  .toList(),
          reason: match.reason!,
          routeLocation: _suggestLocation(tool, match, normalized),
        );
        notifyListeners();
      case ClipboardMatchType.autoOpen:
        _suggestion = null;
        final tool = findToolById(match.primaryToolId!);
        if (tool != null) {
          final targetLocation = _toolLocation(tool, match, normalized);
          final currentLocation =
              appRouter.routeInformationProvider.value.uri.toString();
          if (currentLocation != targetLocation) {
            final currentPath = Uri.parse(currentLocation).path;
            final targetPath = Uri.parse(targetLocation).path;
            _autoOpenReturn =
                currentPath == targetPath
                    ? null
                    : ClipboardAutoOpenReturn(
                      previousLocation: currentLocation,
                      targetTool: tool,
                      reason: match.reason!,
                    );
            notifyListeners();
            appRouter.go(targetLocation);
          } else {
            _autoOpenReturn = null;
            notifyListeners();
          }
        }
    }
  }

  String _suggestLocation(
    ToolDefinition tool,
    ClipboardToolMatch match,
    String clipboardText,
  ) => _toolLocation(tool, match, clipboardText);

  @visibleForTesting
  String debugToolLocation(
    ToolDefinition tool,
    ClipboardToolMatch match,
    String clipboardText,
  ) => _toolLocation(tool, match, clipboardText);

  String _toolLocation(
    ToolDefinition tool,
    ClipboardToolMatch match,
    String clipboardText,
  ) {
    final queryParameters = <String, String>{};
    final shouldUsePayload =
        clipboardText.length > pendingToolPayloadPrefillLimit ||
        match.reason == ClipboardMatchReason.binaryBase64 ||
        (match.reason == ClipboardMatchReason.svg &&
            clipboardText.toLowerCase().startsWith('data:image/svg+xml'));
    if (shouldUsePayload) {
      queryParameters['payloadId'] = PendingToolPayloadStore.instance.putText(
        clipboardText,
      );
    } else {
      queryParameters['prefill'] = clipboardText;
    }
    switch (match.reason) {
      case ClipboardMatchReason.base64:
        queryParameters['mode'] = 'decode';
      case ClipboardMatchReason.binaryBase64:
        break;
      case ClipboardMatchReason.svg:
        break;
      case ClipboardMatchReason.yaml:
        queryParameters['mode'] = 'yamlToJson';
      case ClipboardMatchReason.url:
        queryParameters['mode'] = 'encode';
      case ClipboardMatchReason.jwt:
      case ClipboardMatchReason.colorHex:
      case ClipboardMatchReason.dateTime:
      case ClipboardMatchReason.json:
      case ClipboardMatchReason.xml:
      case ClipboardMatchReason.sql:
      case ClipboardMatchReason.markdown:
      case ClipboardMatchReason.codeString:
      case ClipboardMatchReason.multilineText:
      case null:
        break;
    }

    return Uri(
      path: tool.routePath,
      queryParameters: queryParameters,
    ).toString();
  }

  void dismissSuggestion() {
    if (_suggestion == null) return;
    _suggestion = null;
    notifyListeners();
  }

  void dismissAutoOpenReturn() {
    if (_autoOpenReturn == null) return;
    _autoOpenReturn = null;
    notifyListeners();
  }

  void returnFromAutoOpen() {
    final destination = _autoOpenReturn?.previousLocation;
    if (destination == null) return;
    _autoOpenReturn = null;
    notifyListeners();
    appRouter.go(destination);
  }
}

class ClipboardAutoOpenReturn {
  final String previousLocation;
  final ToolDefinition targetTool;
  final ClipboardMatchReason reason;

  const ClipboardAutoOpenReturn({
    required this.previousLocation,
    required this.targetTool,
    required this.reason,
  });
}

class ClipboardToolSuggestion {
  final ToolDefinition primaryTool;
  final List<ToolDefinition> alternatives;
  final ClipboardMatchReason reason;
  final String routeLocation;

  const ClipboardToolSuggestion({
    required this.primaryTool,
    required this.alternatives,
    required this.reason,
    required this.routeLocation,
  });
}
