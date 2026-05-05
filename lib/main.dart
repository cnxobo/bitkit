import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/home/clipboard_suggestion_controller.dart';
import 'package:bitkit/app/settings/app_settings_controller.dart';
import 'package:bitkit/app/theme/app_theme.dart';
import 'package:bitkit/app/router/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const BitKitApp(),
    ),
  );
}

class BitKitApp extends ConsumerStatefulWidget {
  const BitKitApp({super.key});

  @override
  ConsumerState<BitKitApp> createState() => _BitKitAppState();
}

class _BitKitAppState extends ConsumerState<BitKitApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _checkClipboardOnActivation();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    _checkClipboardOnActivation();
  }

  void _checkClipboardOnActivation() {
    final settings = ref.read(appSettingsProvider);
    if (!settings.clipboardSuggestionsEnabled) return;
    ref.read(clipboardSuggestionProvider).handleWindowActivated();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(appSettingsProvider);

    return MaterialApp.router(
      title: 'BitKit',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: settings.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
