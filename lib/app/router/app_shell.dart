import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/app/home/clipboard_suggestion_controller.dart';
import 'package:bitkit/app/home/recent_tools_controller.dart';
import 'package:bitkit/app/theme/app_tokens.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/models/tool_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AppShellScope extends InheritedWidget {
  final String searchQuery;
  final ToolCategory? selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ToolCategory?> onCategorySelected;

  const AppShellScope({
    super.key,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onCategorySelected,
    required super.child,
  });

  static AppShellScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppShellScope>();
  }

  @override
  bool updateShouldNotify(AppShellScope oldWidget) {
    return searchQuery != oldWidget.searchQuery ||
        selectedCategory != oldWidget.selectedCategory;
  }
}

class AppShell extends ConsumerStatefulWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _shellFocusNode = FocusNode();
  String _searchQuery = '';
  ToolCategory? _selectedCategory;
  bool _isSidebarCollapsed = false;
  bool _shouldFocusSearch = false;
  String? _recordedLocation;

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleGlobalKey);
    _searchController.dispose();
    _searchFocusNode.dispose();
    _shellFocusNode.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.location != widget.location) {
      _scheduleRecordCurrentTool();
    }
  }

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleGlobalKey);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduleRecordCurrentTool();
      if (mounted) _shellFocusNode.requestFocus();
    });
  }

  void _setSearchQuery(String value) {
    setState(() => _searchQuery = value);
    if (widget.location != '/') context.go('/');
  }

  void _selectCategory(ToolCategory? category) {
    setState(() => _selectedCategory = category);
    if (widget.location != '/') context.go('/');
  }

  void _focusSearch() {
    if (widget.location != '/') context.go('/');
    setState(() => _selectedCategory = null);
    _shouldFocusSearch = true;
    void requestSearchFocus() {
      if (!mounted) return;
      FocusScope.of(context).requestFocus(_searchFocusNode);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => requestSearchFocus());
    Future<void>(requestSearchFocus);
  }

  void _clearOrUnfocus() {
    if (_searchQuery.isNotEmpty) {
      _searchController.clear();
      _setSearchQuery('');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _scheduleRecordCurrentTool() {
    if (_recordedLocation == widget.location) return;
    final tool = allTools.cast<ToolDefinition?>().firstWhere(
      (item) => item?.routePath == widget.location,
      orElse: () => null,
    );
    if (tool == null) return;
    _recordedLocation = widget.location;
    Future<void>(() {
      if (mounted) ref.read(recentToolsProvider).recordTool(tool.id);
    });
  }

  bool _handleGlobalKey(KeyEvent event) {
    return _handleShortcutEvent(event);
  }

  bool _handleShortcutEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;
    final keyboard = HardwareKeyboard.instance;
    final modifierPressed = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (modifierPressed && event.logicalKey == LogicalKeyboardKey.keyK) {
      _focusSearch();
      return true;
    }
    if (modifierPressed && event.logicalKey == LogicalKeyboardKey.comma) {
      context.go('/settings');
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      _clearOrUnfocus();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final scopedChild = AppShellScope(
      searchQuery: _searchQuery,
      selectedCategory: _selectedCategory,
      onSearchChanged: _setSearchQuery,
      onCategorySelected: _selectCategory,
      child: widget.child,
    );
    final autoOpenReturn =
        ref.watch(clipboardSuggestionProvider).autoOpenReturn;
    final childWithClipboardReturn =
        autoOpenReturn == null
            ? scopedChild
            : Column(
              children: [
                _ClipboardAutoOpenReturnBanner(
                  autoOpenReturn: autoOpenReturn,
                  onReturn:
                      () =>
                          ref
                              .read(clipboardSuggestionProvider)
                              .returnFromAutoOpen(),
                  onDismiss:
                      () =>
                          ref
                              .read(clipboardSuggestionProvider)
                              .dismissAutoOpenReturn(),
                ),
                Expanded(child: scopedChild),
              ],
            );

    final shell = KeyboardListener(
      autofocus: true,
      focusNode: _shellFocusNode,
      onKeyEvent: _handleShortcutEvent,
      child: _buildShell(context, childWithClipboardReturn),
    );

    return shell;
  }

  Widget _buildShell(BuildContext context, Widget scopedChild) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < AppBreakpoints.compact;

    if (_shouldFocusSearch && !compact) {
      _shouldFocusSearch = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) FocusScope.of(context).requestFocus(_searchFocusNode);
      });
    }

    if (compact) {
      return Scaffold(
        appBar: AppBar(
          leading: Builder(
            builder:
                (context) => IconButton(
                  tooltip: AppLocalizations.of(context)!.homeExpandCategories,
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
          ),
          title: const Text('BitKit'),
          actions: [
            IconButton(
              tooltip: AppLocalizations.of(context)!.settingsTitle,
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => context.go('/settings'),
            ),
          ],
        ),
        drawer: _CategoryDrawer(
          location: widget.location,
          searchQuery: _searchQuery,
          selectedCategory: _selectedCategory,
          onCategorySelected: _selectCategory,
        ),
        body: scopedChild,
      );
    }

    return Scaffold(
      backgroundColor: theme.palette.pageBackground,
      body: Row(
        children: [
          _ToolSidebar(
            location: widget.location,
            searchController: _searchController,
            searchFocusNode: _searchFocusNode,
            searchQuery: _searchQuery,
            selectedCategory: _selectedCategory,
            isCollapsed: _isSidebarCollapsed,
            onSearchChanged: _setSearchQuery,
            onCategorySelected: _selectCategory,
            onToggleCollapsed:
                () =>
                    setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
          ),
          VerticalDivider(width: 1, thickness: 1, color: theme.palette.border),
          Expanded(child: scopedChild),
        ],
      ),
    );
  }
}

class _ClipboardAutoOpenReturnBanner extends StatelessWidget {
  final ClipboardAutoOpenReturn autoOpenReturn;
  final VoidCallback onReturn;
  final VoidCallback onDismiss;

  const _ClipboardAutoOpenReturnBanner({
    required this.autoOpenReturn,
    required this.onReturn,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final toolName = getToolName(l10n, autoOpenReturn.targetTool);
    final materialL10n = MaterialLocalizations.of(context);

    return Material(
      color: theme.palette.accentContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.pageHorizontal(context),
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.content_paste_go_outlined,
                size: 20,
                color: theme.palette.onAccentContainer,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${l10n.clipboardSuggestionTitle} · $toolName',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.palette.onAccentContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: onReturn,
                icon: const Icon(Icons.arrow_back),
                label: Text(materialL10n.backButtonTooltip),
              ),
              IconButton(
                onPressed: onDismiss,
                icon: const Icon(Icons.close),
                tooltip: materialL10n.closeButtonTooltip,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryDrawer extends StatelessWidget {
  final String location;
  final String searchQuery;
  final ToolCategory? selectedCategory;
  final ValueChanged<ToolCategory?> onCategorySelected;

  const _CategoryDrawer({
    required this.location,
    required this.searchQuery,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final filtered = filterTools(l10n, searchQuery);
    final selectedTool = allTools.cast<ToolDefinition?>().firstWhere(
      (tool) => tool?.routePath == location,
      orElse: () => null,
    );
    final routeCategory = selectedTool?.category;
    final effectiveCategory =
        location == '/' ? selectedCategory : routeCategory;

    void selectAndClose(ToolCategory? category) {
      Navigator.of(context).pop();
      onCategorySelected(category);
    }

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
          children: [
            _SidebarItem(
              icon: Icons.home_outlined,
              label: l10n.homeAllTools,
              count: filtered.length,
              selected: location == '/' && selectedCategory == null,
              collapsed: false,
              onTap: () => selectAndClose(null),
            ),
            const SizedBox(height: 8),
            ...ToolCategory.values.map((category) {
              final count =
                  filtered.where((tool) => tool.category == category).length;
              return _SidebarItem(
                icon: getCategoryIcon(category),
                label: getCategoryName(l10n, category),
                count: count,
                selected: effectiveCategory == category,
                collapsed: false,
                onTap: () => selectAndClose(category),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ToolSidebar extends StatelessWidget {
  final String location;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final String searchQuery;
  final ToolCategory? selectedCategory;
  final bool isCollapsed;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ToolCategory?> onCategorySelected;
  final VoidCallback onToggleCollapsed;

  const _ToolSidebar({
    required this.location,
    required this.searchController,
    required this.searchFocusNode,
    required this.searchQuery,
    required this.selectedCategory,
    required this.isCollapsed,
    required this.onSearchChanged,
    required this.onCategorySelected,
    required this.onToggleCollapsed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final width = isCollapsed ? 56.0 : 300.0;
    final filtered = filterTools(l10n, searchQuery);
    final selectedTool = allTools.cast<ToolDefinition?>().firstWhere(
      (tool) => tool?.routePath == location,
      orElse: () => null,
    );
    final routeCategory = selectedTool?.category;
    final isSettings = location == '/settings';
    final effectiveCategory =
        location == '/' ? selectedCategory : routeCategory;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      width: width,
      color: theme.palette.sidebarBackground,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(8, 8, isCollapsed ? 0 : 20, 12),
            child: Row(
              children: [
                SizedBox(
                  width: isCollapsed ? 48 : 44,
                  height: AppControlSize.searchHeight,
                  child: IconButton(
                    tooltip:
                        isCollapsed
                            ? l10n.homeExpandCategories
                            : l10n.homeCollapseCategories,
                    icon: const Icon(Icons.menu, size: 22),
                    onPressed: onToggleCollapsed,
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: AppControlSize.searchHeight,
                      child: SearchBar(
                        controller: searchController,
                        focusNode: searchFocusNode,
                        hintText: l10n.homeSearch,
                        leading: const Icon(Icons.search, size: 20),
                        trailing:
                            searchQuery.isEmpty
                                ? null
                                : [
                                  IconButton(
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      searchController.clear();
                                      onSearchChanged('');
                                    },
                                  ),
                                ],
                        onChanged: onSearchChanged,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                isCollapsed ? 0 : 4,
                0,
                isCollapsed ? 0 : 4,
                0,
              ),
              children: [
                _SidebarItem(
                  icon: Icons.home_outlined,
                  label: l10n.homeAllTools,
                  count: filtered.length,
                  selected: location == '/' && selectedCategory == null,
                  collapsed: isCollapsed,
                  onTap: () => onCategorySelected(null),
                ),
                const SizedBox(height: 8),
                ...ToolCategory.values.map((category) {
                  final count =
                      filtered
                          .where((tool) => tool.category == category)
                          .length;
                  return _SidebarItem(
                    icon: getCategoryIcon(category),
                    label: getCategoryName(l10n, category),
                    count: count,
                    selected: !isSettings && effectiveCategory == category,
                    collapsed: isCollapsed,
                    onTap: () => onCategorySelected(category),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              isCollapsed ? 0 : 4,
              8,
              isCollapsed ? 0 : 4,
              12,
            ),
            child: _SidebarItem(
              icon: Icons.settings_outlined,
              label: l10n.settingsTitle,
              selected: isSettings,
              collapsed: isCollapsed,
              onTap: () => context.go('/settings'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int? count;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.collapsed,
    required this.onTap,
    this.count,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      mouseCursor: SystemMouseCursors.click,
      child: Container(
        height: AppControlSize.sidebarItem,
        decoration: BoxDecoration(
          color: selected ? theme.palette.panelBackground : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            SizedBox(
              width: collapsed ? 56 : 54,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color:
                        selected
                            ? theme.palette.textPrimary
                            : theme.palette.textMuted,
                  ),
                  if (selected)
                    Positioned(
                      left: 3,
                      child: Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: theme.palette.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (!collapsed) ...[
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Text(
                  '$count',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.palette.textMuted,
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ],
          ],
        ),
      ),
    );

    if (!collapsed) return item;

    return Tooltip(message: label, child: item);
  }
}
