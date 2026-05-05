import 'package:bitkit/app/home/clipboard_suggestion_controller.dart';
import 'package:bitkit/app/home/recent_tools_controller.dart';
import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/router/app_shell.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/models/tool_localizations.dart';
import 'package:bitkit/core/services/clipboard_tool_suggester.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

const _compactToolGridMaxExtent = 180.0;
const _wideToolGridMaxExtent = 198.0;
const _compactToolGridSpacing = 12.0;
const _wideToolGridSpacing = 14.0;
const _minimumReadableToolTileExtent = 152.0;

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  String _localSearchQuery = '';
  ToolCategory? _localSelectedCategory;

  List<ToolDefinition> _visibleTools(
    AppLocalizations l10n,
    String query,
    ToolCategory? category,
  ) {
    final filtered = filterTools(l10n, query);
    if (category == null) return filtered;
    return filtered.where((tool) => tool.category == category).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final shell = AppShellScope.maybeOf(context);
    final compact = MediaQuery.sizeOf(context).width < AppBreakpoints.compact;
    final usesShellWideNav = shell != null && !compact;
    final usesShellDrawerNav = shell != null && compact;
    final searchQuery = shell?.searchQuery ?? _localSearchQuery;
    final selectedCategory = shell?.selectedCategory ?? _localSelectedCategory;
    final selectedTools = _visibleTools(l10n, searchQuery, selectedCategory);
    final title =
        selectedCategory == null
            ? l10n.homeAllTools
            : getCategoryName(l10n, selectedCategory);
    final clipboardSuggestion =
        ref.watch(clipboardSuggestionProvider).suggestion;
    final recentTools = ref.watch(recentToolsProvider).tools;
    final showRecentTools =
        selectedCategory == null &&
        searchQuery.isEmpty &&
        recentTools.isNotEmpty;

    void setSearchQuery(String value) {
      if (shell != null) {
        shell.onSearchChanged(value);
      } else {
        setState(() => _localSearchQuery = value);
      }
    }

    void selectCategory(ToolCategory? category) {
      if (shell != null) {
        shell.onCategorySelected(category);
      } else {
        setState(() => _localSelectedCategory = category);
      }
    }

    return Material(
      color: theme.palette.pageBackground,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageHorizontal(context),
            AppSpacing.pageTop(context),
            AppSpacing.pageHorizontal(context),
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!usesShellWideNav) ...[
                _HomeSearchAndFilters(
                  searchQuery: searchQuery,
                  selectedCategory: selectedCategory,
                  showCategoryFilters: !usesShellDrawerNav,
                  onSearchChanged: setSearchQuery,
                  onCategorySelected: selectCategory,
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              Text(
                title,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (searchQuery.isNotEmpty) ...[
                Text(
                  l10n.homeSearchResults(searchQuery),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.palette.textMuted,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (clipboardSuggestion != null) ...[
                _ClipboardSuggestionCard(
                  title: _getClipboardReasonLabel(
                    l10n,
                    clipboardSuggestion.reason,
                  ),
                  toolName: getToolName(l10n, clipboardSuggestion.primaryTool),
                  toolDescription: getToolDescription(
                    l10n,
                    clipboardSuggestion.primaryTool,
                  ),
                  onOpen: () => context.go(clipboardSuggestion.routeLocation),
                  onDismiss: () {
                    ref.read(clipboardSuggestionProvider).dismissSuggestion();
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (showRecentTools) ...[
                _RecentToolsStrip(
                  tools: recentTools,
                  onOpen: (tool) => context.go(tool.routePath),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              Expanded(
                child:
                    selectedTools.isEmpty
                        ? _EmptyToolsState(
                          onClearSearch: () => setSearchQuery(''),
                        )
                        : LayoutBuilder(
                          builder: (context, constraints) {
                            final spacing =
                                compact
                                    ? _compactToolGridSpacing
                                    : _wideToolGridSpacing;
                            final useSingleColumn =
                                compact &&
                                constraints.maxWidth <
                                    (_minimumReadableToolTileExtent * 2) +
                                        spacing;

                            final gridDelegate =
                                useSingleColumn
                                    ? SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 1,
                                      mainAxisSpacing: spacing,
                                      crossAxisSpacing: spacing,
                                      childAspectRatio: 1,
                                    )
                                    : SliverGridDelegateWithMaxCrossAxisExtent(
                                      maxCrossAxisExtent:
                                          compact
                                              ? _compactToolGridMaxExtent
                                              : _wideToolGridMaxExtent,
                                      mainAxisSpacing: spacing,
                                      crossAxisSpacing: spacing,
                                      childAspectRatio: 1,
                                    );

                            return GridView.builder(
                              gridDelegate: gridDelegate,
                              itemCount: selectedTools.length,
                              itemBuilder: (context, index) {
                                final tool = selectedTools[index];
                                return _ToolCard(
                                  tool: tool,
                                  name: getToolName(l10n, tool),
                                  description: getToolDescription(l10n, tool),
                                  onTap: () => context.go(tool.routePath),
                                );
                              },
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getClipboardReasonLabel(
    AppLocalizations l10n,
    ClipboardMatchReason reason,
  ) {
    switch (reason) {
      case ClipboardMatchReason.jwt:
        return l10n.clipboardDetectedJwt;
      case ClipboardMatchReason.base64:
        return l10n.clipboardDetectedBase64;
      case ClipboardMatchReason.binaryBase64:
        return l10n.clipboardDetectedBinaryBase64;
      case ClipboardMatchReason.colorHex:
        return l10n.clipboardDetectedColor;
      case ClipboardMatchReason.dateTime:
        return l10n.clipboardDetectedDateTime;
      case ClipboardMatchReason.json:
        return l10n.clipboardDetectedJson;
      case ClipboardMatchReason.yaml:
        return l10n.clipboardDetectedYaml;
      case ClipboardMatchReason.xml:
        return l10n.clipboardDetectedXml;
      case ClipboardMatchReason.svg:
        return l10n.clipboardDetectedSvg;
      case ClipboardMatchReason.sql:
        return l10n.clipboardDetectedSql;
      case ClipboardMatchReason.markdown:
        return l10n.clipboardDetectedMarkdown;
      case ClipboardMatchReason.url:
        return l10n.clipboardDetectedUrl;
      case ClipboardMatchReason.codeString:
        return l10n.clipboardDetectedCodeString;
      case ClipboardMatchReason.multilineText:
        return l10n.clipboardDetectedMultilineText;
    }
  }
}

class _HomeSearchAndFilters extends StatefulWidget {
  final String searchQuery;
  final ToolCategory? selectedCategory;
  final bool showCategoryFilters;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ToolCategory?> onCategorySelected;

  const _HomeSearchAndFilters({
    required this.searchQuery,
    required this.selectedCategory,
    required this.showCategoryFilters,
    required this.onSearchChanged,
    required this.onCategorySelected,
  });

  @override
  State<_HomeSearchAndFilters> createState() => _HomeSearchAndFiltersState();
}

class _HomeSearchAndFiltersState extends State<_HomeSearchAndFilters> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant _HomeSearchAndFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != _controller.text) {
      _controller.text = widget.searchQuery;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SearchBar(
          controller: _controller,
          hintText: l10n.homeSearch,
          leading: const Icon(Icons.search),
          trailing:
              widget.searchQuery.isEmpty
                  ? null
                  : [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        widget.onSearchChanged('');
                      },
                    ),
                  ],
          onChanged: widget.onSearchChanged,
        ),
        if (widget.showCategoryFilters) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ChoiceChip(
                label: Text(l10n.homeAllTools),
                selected: widget.selectedCategory == null,
                onSelected: (_) => widget.onCategorySelected(null),
              ),
              ...ToolCategory.values.map(
                (category) => ChoiceChip(
                  label: Text(getCategoryName(l10n, category)),
                  avatar: Icon(getCategoryIcon(category), size: 18),
                  selected: widget.selectedCategory == category,
                  onSelected: (_) => widget.onCategorySelected(category),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ToolCard extends StatelessWidget {
  final ToolDefinition tool;
  final String name;
  final String description;
  final VoidCallback onTap;

  const _ToolCard({
    required this.tool,
    required this.name,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth = constraints.maxWidth;
        final veryDense = tileWidth < 140;
        final dense = tileWidth < 170;
        final iconSize = veryDense ? 32.0 : (dense ? 36.0 : 40.0);
        final padding = veryDense ? 12.0 : (dense ? 14.0 : 16.0);
        final iconGap = veryDense ? 8.0 : (dense ? 10.0 : 14.0);
        final descriptionLines = dense ? 1 : 2;

        return Card(
          key: Key('tool_card_${tool.id}'),
          clipBehavior: Clip.antiAlias,
          elevation: 0,
          child: InkWell(
            onTap: onTap,
            mouseCursor: SystemMouseCursors.click,
            child: Padding(
              padding: EdgeInsets.all(padding),
              child: Center(
                child: SizedBox(
                  key: Key('tool_card_content_${tool.id}'),
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: SizedBox(
                          key: Key('tool_icon_tile_${tool.id}'),
                          width: iconSize,
                          height: iconSize,
                          child: Icon(
                            tool.icon,
                            size: iconSize,
                            color: theme.palette.textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(height: iconGap),
                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (!veryDense) ...[
                        const SizedBox(height: 6),
                        Text(
                          description,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.palette.textMuted,
                            height: 1.35,
                          ),
                          maxLines: descriptionLines,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RecentToolsStrip extends StatelessWidget {
  final List<ToolDefinition> tools;
  final ValueChanged<ToolDefinition> onOpen;

  const _RecentToolsStrip({required this.tools, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homeRecentTools,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.palette.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tools.length,
            separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final tool = tools[index];
              return OutlinedButton.icon(
                onPressed: () => onOpen(tool),
                icon: Icon(tool.icon, size: 18),
                label: Text(
                  getToolName(l10n, tool),
                  overflow: TextOverflow.ellipsis,
                ),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  maximumSize: const Size(220, 40),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _EmptyToolsState extends StatelessWidget {
  final VoidCallback onClearSearch;

  const _EmptyToolsState({required this.onClearSearch});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: theme.palette.panelBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.palette.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 38,
                color: theme.palette.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.homeNoToolsFound,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.homeNoToolsFoundDescription,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.palette.textMuted,
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onClearSearch,
                icon: const Icon(Icons.close),
                label: Text(l10n.homeClearSearch),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClipboardSuggestionCard extends StatelessWidget {
  final String title;
  final String toolName;
  final String toolDescription;
  final VoidCallback onOpen;
  final VoidCallback onDismiss;

  const _ClipboardSuggestionCard({
    required this.title,
    required this.toolName,
    required this.toolDescription,
    required this.onOpen,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.palette.panelBackground,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.palette.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.content_paste_search_outlined,
            color: theme.palette.textMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.clipboardSuggestionTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$title · $toolName',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.palette.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  toolDescription,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: onOpen,
            icon: const Icon(Icons.arrow_outward_rounded),
            label: Text(l10n.clipboardOpenRecommendedTool),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close),
            tooltip: l10n.clipboardDismissSuggestion,
          ),
        ],
      ),
    );
  }
}
