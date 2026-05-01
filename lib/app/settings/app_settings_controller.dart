import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'app.theme_mode';
const _localeCodeKey = 'app.locale_code';
const _clipboardSuggestionsEnabledKey = 'app.clipboard_suggestions_enabled';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

final appSettingsProvider = ChangeNotifierProvider<AppSettingsController>((
  ref,
) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppSettingsController(prefs);
});

class AppSettingsController extends ChangeNotifier {
  AppSettingsController(this._prefs)
    : _themeMode = _loadThemeMode(_prefs),
      _locale = _loadLocale(_prefs),
      _clipboardSuggestionsEnabled = _loadClipboardSuggestionsEnabled(_prefs);

  final SharedPreferences _prefs;

  ThemeMode _themeMode;
  Locale? _locale;
  bool _clipboardSuggestionsEnabled;

  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;
  bool get clipboardSuggestionsEnabled => _clipboardSuggestionsEnabled;

  Future<void> setThemeMode(ThemeMode value) async {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
    await _prefs.setString(_themeModeKey, value.name);
  }

  Future<void> setLocale(Locale? value) async {
    final currentCode = _locale?.languageCode;
    final nextCode = value?.languageCode;
    if (currentCode == nextCode) return;
    _locale = value;
    notifyListeners();
    if (nextCode == null) {
      await _prefs.remove(_localeCodeKey);
    } else {
      await _prefs.setString(_localeCodeKey, nextCode);
    }
  }

  Future<void> setClipboardSuggestionsEnabled(bool value) async {
    if (_clipboardSuggestionsEnabled == value) return;
    _clipboardSuggestionsEnabled = value;
    notifyListeners();
    await _prefs.setBool(_clipboardSuggestionsEnabledKey, value);
  }

  static ThemeMode _loadThemeMode(SharedPreferences prefs) {
    final saved = prefs.getString(_themeModeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  static Locale? _loadLocale(SharedPreferences prefs) {
    final code = prefs.getString(_localeCodeKey);
    if (code == null || code.isEmpty) return null;
    return Locale(code);
  }

  static bool _loadClipboardSuggestionsEnabled(SharedPreferences prefs) {
    return prefs.getBool(_clipboardSuggestionsEnabledKey) ?? true;
  }
}
