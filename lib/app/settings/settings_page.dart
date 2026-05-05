import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/settings/app_settings_controller.dart';
import 'package:flutter/material.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(appSettingsProvider);
    final compact = MediaQuery.sizeOf(context).width < 720;
    final currentThemeLabel = switch (settings.themeMode) {
      ThemeMode.light => l10n.settingsThemeLight,
      ThemeMode.dark => l10n.settingsThemeDark,
      ThemeMode.system => l10n.settingsThemeSystem,
    };
    final currentLanguageLabel = switch (settings.locale?.languageCode) {
      'en' => l10n.settingsLanguageEnglish,
      'zh' => l10n.settingsLanguageChinese,
      _ => l10n.settingsLanguageSystem,
    };

    return Material(
      color: Theme.of(context).palette.pageBackground,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            compact ? 16 : 70,
            compact ? 20 : 64,
            compact ? 16 : 70,
            24,
          ),
          children: [
            _PageTitle(
              title: l10n.settingsTitle,
              icon: Icons.settings_outlined,
            ),
            const SizedBox(height: 28),
            _SettingsPanel(
              icon: Icons.palette_outlined,
              title: l10n.settingsTheme,
              description: l10n.settingsThemeDescription,
              summary: l10n.settingsCurrentTheme(currentThemeLabel),
              child: SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l10n.settingsThemeLight),
                    icon: const Icon(Icons.light_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l10n.settingsThemeDark),
                    icon: const Icon(Icons.dark_mode_outlined),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l10n.settingsThemeSystem),
                    icon: const Icon(Icons.brightness_auto_outlined),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged:
                    (selection) => controller.setThemeMode(selection.first),
              ),
            ),
            const SizedBox(height: 16),
            _SettingsPanel(
              icon: Icons.language_outlined,
              title: l10n.settingsLanguage,
              description: l10n.settingsLanguageDescription,
              summary: l10n.settingsCurrentLanguage(currentLanguageLabel),
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'system',
                    label: Text(l10n.settingsLanguageSystem),
                    icon: const Icon(Icons.brightness_auto_outlined),
                  ),
                  ButtonSegment(
                    value: 'en',
                    label: Text(l10n.settingsLanguageEnglish),
                    icon: const Icon(Icons.language_outlined),
                  ),
                  ButtonSegment(
                    value: 'zh',
                    label: Text(l10n.settingsLanguageChinese),
                    icon: const Icon(Icons.translate_outlined),
                  ),
                ],
                selected: {settings.locale?.languageCode ?? 'system'},
                onSelectionChanged: (selection) {
                  final code = selection.first;
                  controller.setLocale(code == 'system' ? null : Locale(code));
                },
              ),
            ),
            const SizedBox(height: 16),
            _SettingsPanel(
              icon: Icons.content_paste_search_outlined,
              title: l10n.settingsClipboard,
              description: l10n.settingsClipboardDescription,
              summary:
                  settings.clipboardSuggestionsEnabled
                      ? l10n.settingsClipboardEnabled
                      : l10n.settingsClipboardDisabled,
              child: SwitchListTile.adaptive(
                value: settings.clipboardSuggestionsEnabled,
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsClipboardEnabled),
                subtitle: Text(l10n.settingsClipboardBehavior),
                onChanged: controller.setClipboardSuggestionsEnabled,
              ),
            ),
            const SizedBox(height: 16),
            _SettingsPanel(
              icon: Icons.info_outline,
              title: l10n.settingsAbout,
              description: l10n.settingsAboutDescription,
              summary: l10n.settingsCoverage,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.verified_outlined, size: 18),
                    label: Text(l10n.settingsVersion),
                  ),
                  Chip(
                    avatar: const Icon(Icons.dashboard_outlined, size: 18),
                    label: Text(l10n.settingsCoverage),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageTitle extends StatelessWidget {
  final String title;
  final IconData icon;

  const _PageTitle({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 26),
        const SizedBox(width: 12),
        Text(
          title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _SettingsPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final String summary;
  final Widget child;

  const _SettingsPanel({
    required this.icon,
    required this.title,
    required this.description,
    required this.summary,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.palette.panelBackground,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 22, color: theme.palette.textMuted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      summary,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.palette.textMuted,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.palette.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}
