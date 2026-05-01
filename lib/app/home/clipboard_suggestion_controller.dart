import 'package:bitkit/app/router/app_router.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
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
  String? _lastHandledClipboard;

  ClipboardToolSuggestion? get suggestion => _suggestion;

  Future<void> handleAppResumed() async {
    final clipboardText = await pasteFromClipboard();
    final normalized = clipboardText?.trim();
    if (normalized == null || normalized.isEmpty) return;
    if (_lastHandledClipboard == normalized) return;

    _lastHandledClipboard = normalized;
    final match = _suggester.analyze(normalized);

    switch (match.type) {
      case ClipboardMatchType.none:
        _suggestion = null;
        notifyListeners();
        if (currentRouteLocation != '/') {
          appRouter.go('/');
        }
      case ClipboardMatchType.suggest:
        final tool = findToolById(match.primaryToolId!);
        if (tool == null) return;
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
        if (currentRouteLocation != '/') {
          appRouter.go('/');
        }
      case ClipboardMatchType.autoOpen:
        _suggestion = null;
        notifyListeners();
        final tool = findToolById(match.primaryToolId!);
        if (tool != null) {
          final targetLocation = _autoOpenLocation(tool, match, normalized);
          final currentLocation =
              appRouter.routeInformationProvider.value.uri.toString();
          if (currentLocation != targetLocation) {
            appRouter.go(targetLocation);
          }
        }
    }
  }

  String _autoOpenLocation(
    ToolDefinition tool,
    ClipboardToolMatch match,
    String clipboardText,
  ) {
    if (match.reason != ClipboardMatchReason.jwt &&
        match.reason != ClipboardMatchReason.json) {
      return tool.routePath;
    }

    return Uri(
      path: tool.routePath,
      queryParameters: {'prefill': clipboardText},
    ).toString();
  }

  String _suggestLocation(
    ToolDefinition tool,
    ClipboardToolMatch match,
    String clipboardText,
  ) {
    if (match.reason != ClipboardMatchReason.json) {
      return tool.routePath;
    }

    return Uri(
      path: tool.routePath,
      queryParameters: {'prefill': clipboardText},
    ).toString();
  }

  void dismissSuggestion() {
    if (_suggestion == null) return;
    _suggestion = null;
    notifyListeners();
  }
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
