import 'package:bitkit/app/settings/app_settings_controller.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _recentToolsKey = 'home.recent_tools';
const _recentToolsLimit = 6;

final recentToolsProvider = ChangeNotifierProvider<RecentToolsController>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return RecentToolsController(prefs);
});

class RecentToolsController extends ChangeNotifier {
  RecentToolsController(this._prefs) : _ids = _loadIds(_prefs);

  final SharedPreferences _prefs;
  List<String> _ids;

  List<String> get ids => List.unmodifiable(_ids);

  List<ToolDefinition> get tools {
    return _ids
        .map(findToolById)
        .whereType<ToolDefinition>()
        .toList(growable: false);
  }

  Future<void> recordTool(String id) async {
    final next =
        <String>[id, ..._ids.where((saved) => saved != id)]
            .take(_recentToolsLimit)
            .toList(growable: false);
    if (listEquals(next, _ids)) return;
    _ids = next;
    notifyListeners();
    await _prefs.setStringList(_recentToolsKey, _ids);
  }

  static List<String> _loadIds(SharedPreferences prefs) {
    final saved = prefs.getStringList(_recentToolsKey) ?? const <String>[];
    return saved
        .where((id) => findToolById(id) != null)
        .take(_recentToolsLimit)
        .toList(growable: false);
  }
}
