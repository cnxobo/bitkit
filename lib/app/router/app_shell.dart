import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:bitkit/core/models/tool_localizations.dart';
import 'package:flutter/material.dart';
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

class AppShell extends StatefulWidget {
  final Widget child;
  final String location;

  const AppShell({super.key, required this.child, required this.location});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  ToolCategory? _selectedCategory;
  bool _isSidebarCollapsed = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setSearchQuery(String value) {
    setState(() => _searchQuery = value);
    if (widget.location != '/') context.go('/');
  }

  void _selectCategory(ToolCategory? category) {
    setState(() => _selectedCategory = category);
    if (widget.location != '/') context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < 720;

    final scopedChild = AppShellScope(
      searchQuery: _searchQuery,
      selectedCategory: _selectedCategory,
      onSearchChanged: _setSearchQuery,
      onCategorySelected: _selectCategory,
      child: widget.child,
    );

    if (compact) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: AppLocalizations.of(context)!.homeBrowseAll,
            icon: const Icon(Icons.home_outlined),
            onPressed: () {
              _selectCategory(null);
              context.go('/');
            },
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
        body: scopedChild,
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: Row(
        children: [
          _DevToysSidebar(
            location: widget.location,
            searchController: _searchController,
            searchQuery: _searchQuery,
            selectedCategory: _selectedCategory,
            isCollapsed: _isSidebarCollapsed,
            onSearchChanged: _setSearchQuery,
            onCategorySelected: _selectCategory,
            onToggleCollapsed:
                () =>
                    setState(() => _isSidebarCollapsed = !_isSidebarCollapsed),
          ),
          VerticalDivider(
            width: 1,
            thickness: 1,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(child: scopedChild),
        ],
      ),
    );
  }
}

class _DevToysSidebar extends StatelessWidget {
  final String location;
  final TextEditingController searchController;
  final String searchQuery;
  final ToolCategory? selectedCategory;
  final bool isCollapsed;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<ToolCategory?> onCategorySelected;
  final VoidCallback onToggleCollapsed;

  const _DevToysSidebar({
    required this.location,
    required this.searchController,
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
      color: theme.colorScheme.surfaceContainerLowest,
      child: Column(
        children: [
          SizedBox(
            height: 60,
            child: Row(
              children: [
                const SizedBox(width: 8),
                IconButton(
                  tooltip:
                      isCollapsed
                          ? l10n.homeExpandCategories
                          : l10n.homeCollapseCategories,
                  icon: const Icon(Icons.menu, size: 22),
                  onPressed: onToggleCollapsed,
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 8),
                  Container(
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.code,
                      color: Colors.white,
                      size: 15,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text('BitKit', style: theme.textTheme.titleSmall),
                ],
              ],
            ),
          ),
          if (!isCollapsed)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                height: 42,
                child: SearchBar(
                  controller: searchController,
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
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color:
              selected
                  ? theme.colorScheme.surfaceContainerLow
                  : Colors.transparent,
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
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant,
                  ),
                  if (selected)
                    Positioned(
                      left: 3,
                      child: Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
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
                    color: theme.colorScheme.onSurfaceVariant,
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
