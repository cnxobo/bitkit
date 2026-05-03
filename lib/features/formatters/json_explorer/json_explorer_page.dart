import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/services/json_explorer_service.dart';
import 'package:bitkit/core/widgets/action_buttons.dart';
import 'package:bitkit/core/widgets/tool_scaffold.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class JsonExplorerPage extends StatefulWidget {
  final String? initialInput;

  const JsonExplorerPage({super.key, this.initialInput});

  @override
  State<JsonExplorerPage> createState() => _JsonExplorerPageState();
}

enum _JsonExplorerStage { input, explore }

class _JsonExplorerPageState extends State<JsonExplorerPage>
    with TickerProviderStateMixin {
  static const _service = JsonExplorerService();
  static const _sampleJson = '''
{
  "user": {
    "id": 42,
    "name": "Ada",
    "profile": "{\\"role\\":\\"admin\\",\\"flags\\":[\\"json-string\\",\\"nested\\"]}",
    "avatar": "https://example.com/avatar.png",
    "favoriteColor": "#4F46E5",
    "createdAt": "2026-04-30T08:30:00Z"
  },
  "items": [
    {"id": 1, "name": "Notebook"},
    {"id": 2, "name": "Cable"}
  ]
}
''';

  final _inputController = TextEditingController();
  final _searchController = TextEditingController();
  final _jsonPathController = TextEditingController();
  final _columnsScrollController = ScrollController();
  final _parsedStringCache = <String, Object?>{};
  final _history = <_JsonExplorerHistoryEntry>[];

  Object? _root;
  JsonExplorerStats? _stats;
  String? _error;
  String? _sourceLabel;
  bool _parsing = false;
  bool _searching = false;
  bool _pathSearching = false;
  bool _parsedInitialInput = false;
  _JsonExplorerStage _stage = _JsonExplorerStage.input;
  int _parseToken = 0;
  Timer? _searchDebounce;

  List<_ExplorerColumn> _columns = const [];
  List<Object> _selectedPathSegments = const [];
  List<Object> _selectedParsedSegments = const [];
  Object? _selectedValue;
  List<JsonExplorerSearchResult> _searchResults = const [];
  List<JsonExplorerPathResult> _jsonPathResults = const [];
  String? _queryError;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialInput;
    if (initial != null && initial.isNotEmpty) {
      _inputController.text = initial;
    }
  }

  @override
  void didUpdateWidget(covariant JsonExplorerPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialInput == oldWidget.initialInput) return;
    final initial = widget.initialInput;
    _inputController.text = initial ?? '';
    if (initial != null && initial.isNotEmpty) {
      unawaited(_parseInput());
    } else {
      _clear();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_parsedInitialInput) return;
    _parsedInitialInput = true;
    if (_inputController.text.trim().isNotEmpty) {
      unawaited(_parseInput());
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 900;

    return ToolScaffold(
      title: l10n.toolJsonExplorer,
      icon: Icons.view_column_outlined,
      actions: [
        IconButton(
          tooltip: l10n.jsonExplorerOpenFile,
          icon: const Icon(Icons.folder_open_outlined),
          onPressed: _openFile,
        ),
      ],
      body:
          _stage == _JsonExplorerStage.input
              ? _buildInputStage(l10n)
              : compact
              ? _buildCompactExploreBody(l10n)
              : _buildWideExploreBody(l10n),
    );
  }

  Widget _buildInputStage(AppLocalizations l10n) {
    final compact = MediaQuery.sizeOf(context).width < 720;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(compact ? 16 : 70, 0, compact ? 16 : 70, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.jsonExplorerInputTitle,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.jsonExplorerInputDescription,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              _buildInputPanel(l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactExploreBody(AppLocalizations l10n) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          _buildExplorerHeader(l10n),
          TabBar(
            tabs: [
              Tab(text: l10n.jsonExplorerBrowse),
              Tab(text: l10n.jsonExplorerDetails),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildBrowserPanel(l10n),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildDetailsPanel(l10n),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWideExploreBody(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(70, 0, 70, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildExplorerHeader(l10n),
          const SizedBox(height: 12),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: _buildBrowserPanel(l10n)),
                const SizedBox(width: 16),
                SizedBox(
                  width: 360,
                  child: SingleChildScrollView(child: _buildDetailsPanel(l10n)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExplorerHeader(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final stats = _stats;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _sourceLabel ?? l10n.jsonExplorerParsed,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (stats != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.jsonExplorerStats(
                      stats.nodes,
                      stats.objects,
                      stats.arrays,
                      stats.maxDepth,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed: _returnToInput,
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.jsonExplorerChangeJson),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: l10n.actionSaveToHistory,
            onPressed: _root == null ? null : () => _saveHistory(l10n),
            icon: const Icon(Icons.history),
          ),
        ],
      ),
    );
  }

  Widget _buildInputPanel(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              l10n.inputLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: l10n.jsonExplorerOpenFile,
              icon: const Icon(Icons.folder_open_outlined, size: 20),
              onPressed: _openFile,
            ),
            PasteButton(
              onPasted: (value) {
                _inputController.text = value;
                unawaited(_parseInput(sourceLabel: l10n.actionPaste));
              },
            ),
            ClearButton(onCleared: _clear),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _inputController,
          maxLines: 12,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: InputDecoration(hintText: l10n.hintPasteJsonDocument),
          onChanged:
              (_) => setState(() {
                _error = null;
                _sourceLabel = null;
              }),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: _parsing ? null : () => _parseInput(),
              icon: const Icon(Icons.play_arrow_outlined),
              label: Text(l10n.jsonExplorerParse),
            ),
            OutlinedButton.icon(
              onPressed: () {
                _inputController.text = _sampleJson;
                unawaited(_parseInput(sourceLabel: l10n.jsonExplorerSample));
              },
              icon: const Icon(Icons.science_outlined),
              label: Text(l10n.jsonExplorerSample),
            ),
            OutlinedButton.icon(
              onPressed: _root == null ? null : () => _saveHistory(l10n),
              icon: const Icon(Icons.history),
              label: Text(l10n.actionSaveToHistory),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildStatusCard(l10n),
        if (_history.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l10n.historyCount(_history.length),
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ..._history.map(
            (entry) => _HistoryTile(
              entry: entry,
              onTap: () {
                _inputController.text = entry.input;
                unawaited(_parseInput(sourceLabel: entry.label));
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatusCard(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final stats = _stats;
    final color =
        _error != null
            ? theme.colorScheme.errorContainer
            : theme.colorScheme.surfaceContainerLow;
    final foreground =
        _error != null
            ? theme.colorScheme.onErrorContainer
            : theme.colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child:
          _parsing
              ? Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text(l10n.jsonExplorerParsing),
                ],
              )
              : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _error ?? (_sourceLabel ?? l10n.messagePreviewWillAppear),
                    style: TextStyle(
                      color: foreground,
                      fontWeight:
                          _error == null ? FontWeight.w500 : FontWeight.w700,
                    ),
                  ),
                  if (stats != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.jsonExplorerStats(
                        stats.nodes,
                        stats.objects,
                        stats.arrays,
                        stats.maxDepth,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
    );
  }

  Widget _buildBrowserPanel(AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l10n.jsonExplorerSearchHint,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon:
                      _searchController.text.isEmpty
                          ? null
                          : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _searchResults = const []);
                            },
                          ),
                ),
                onChanged: (_) => _scheduleSearch(),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _jsonPathController,
                style: const TextStyle(fontFamily: 'monospace'),
                decoration: InputDecoration(
                  hintText: l10n.hintJsonPathExpression,
                  prefixIcon: const Icon(Icons.alt_route),
                ),
                onSubmitted: (_) => _evaluateJsonPath(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: l10n.toolJsonPath,
              onPressed: _pathSearching ? null : _evaluateJsonPath,
              icon:
                  _pathSearching
                      ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                      : const Icon(Icons.play_arrow_outlined),
            ),
          ],
        ),
        if (_queryError != null) ...[
          const SizedBox(height: 8),
          Text(
            _queryError!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
        if (_searching ||
            _searchResults.isNotEmpty ||
            _jsonPathResults.isNotEmpty)
          _buildResultsStrip(l10n),
        const SizedBox(height: 12),
        Expanded(
          child:
              _columns.isEmpty
                  ? _EmptyExplorerState(message: l10n.messagePreviewWillAppear)
                  : Scrollbar(
                    controller: _columnsScrollController,
                    thumbVisibility: true,
                    trackVisibility: true,
                    interactive: true,
                    scrollbarOrientation: ScrollbarOrientation.bottom,
                    child: SingleChildScrollView(
                      controller: _columnsScrollController,
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < _columns.length; i++)
                            _ColumnView(
                              column: _columns[i],
                              selectedPath: _selectedPathSegments,
                              selectedParsedPath: _selectedParsedSegments,
                              service: _service,
                              onTap:
                                  (child) => _selectChild(
                                    columnIndex: i,
                                    column: _columns[i],
                                    child: child,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ),
        ),
      ],
    );
  }

  Widget _buildResultsStrip(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final results = <Widget>[];
    if (_searching) {
      results.add(
        const Padding(
          padding: EdgeInsets.all(12),
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    results.addAll(
      _searchResults.map(
        (result) => _ResultChip(
          label: result.path,
          preview: result.preview,
          icon:
              result.isStringifiedJsonResult ? Icons.data_object : Icons.search,
          onTap: () => _selectSearchResult(result),
        ),
      ),
    );
    results.addAll(
      _jsonPathResults.map(
        (result) => _ResultChip(
          label: result.path,
          preview: result.preview,
          icon: Icons.alt_route,
          onTap: () => _selectRealPath(result.pathSegments),
        ),
      ),
    );

    return Container(
      height: 88,
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: ListView(scrollDirection: Axis.horizontal, children: results),
    );
  }

  Widget _buildDetailsPanel(AppLocalizations l10n) {
    final theme = Theme.of(context);
    final value = _selectedValue;
    if (_root == null) {
      return _EmptyExplorerState(message: l10n.messagePreviewWillAppear);
    }

    final path = _service.formatVirtualPath(
      _selectedPathSegments,
      _selectedParsedSegments,
    );
    final realPath = _service.formatPath(_selectedPathSegments);
    final insight = _service.insightFor(value);
    final isJsonString = insight.kind == JsonExplorerInsightKind.jsonString;
    final prettyValue = _prettyOrPreview(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.jsonExplorerDetails,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        _DetailRow(label: l10n.labelJsonPath, value: path),
        const SizedBox(height: 8),
        _InsightBadge(insight: insight),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: () => _copy(realPath, l10n),
              icon: const Icon(Icons.route_outlined),
              label: Text(l10n.jsonExplorerCopyPath),
            ),
            OutlinedButton.icon(
              onPressed: () => _copy(_rawValueText(value), l10n),
              icon: const Icon(Icons.copy_outlined),
              label: Text(l10n.jsonExplorerCopyValue),
            ),
            OutlinedButton.icon(
              onPressed: () => _copy(prettyValue, l10n),
              icon: const Icon(Icons.data_object),
              label: Text(l10n.jsonExplorerCopyFormatted),
            ),
          ],
        ),
        if (isJsonString) ...[
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: () => _expandSelectedStringJson(l10n),
            icon: const Icon(Icons.unfold_more),
            label: Text(l10n.jsonExplorerExpandStringJson),
          ),
        ],
        if (insight.kind == JsonExplorerInsightKind.url ||
            insight.kind == JsonExplorerInsightKind.imageUrl) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => _openUrl(value.toString(), l10n),
            icon: const Icon(Icons.open_in_new),
            label: Text(l10n.jsonExplorerOpenUrl),
          ),
        ],
        if (insight.kind == JsonExplorerInsightKind.imageUrl) ...[
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 240),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                value.toString(),
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    height: 160,
                    alignment: Alignment.center,
                    color: theme.colorScheme.surfaceContainerLow,
                    child: const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  );
                },
                errorBuilder:
                    (_, __, ___) => Container(
                      height: 160,
                      alignment: Alignment.center,
                      color: theme.colorScheme.errorContainer,
                      child: Text(l10n.jsonExplorerImageLoadFailed),
                    ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: SelectableText(
            prettyValue,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          ),
        ),
      ],
    );
  }

  Future<void> _parseInput({String? sourceLabel}) async {
    final l10n = AppLocalizations.of(context)!;
    final input = _inputController.text;
    final token = ++_parseToken;
    _searchDebounce?.cancel();

    if (input.trim().isEmpty) {
      setState(() {
        _root = null;
        _stats = null;
        _error = null;
        _sourceLabel = null;
        _stage = _JsonExplorerStage.input;
        _columns = const [];
        _selectedValue = null;
        _searchResults = const [];
        _jsonPathResults = const [];
      });
      return;
    }

    setState(() {
      _parsing = true;
      _error = null;
      _sourceLabel =
          input.length > 10 * 1024 * 1024
              ? l10n.jsonExplorerLargeInputNotice
              : sourceLabel;
    });

    try {
      final result = await _service.parseAsync(input);
      if (!mounted || token != _parseToken) return;
      setState(() {
        _root = result.root;
        _stats = result.stats;
        _parsing = false;
        _error = null;
        _sourceLabel = sourceLabel ?? l10n.jsonExplorerParsed;
        _stage = _JsonExplorerStage.explore;
        _columns = [
          _ExplorerColumn(
            title: r'$',
            value: result.root,
            realPathSegments: const [],
            parsedSegments: const [],
            fromStringJson: false,
          ),
        ];
        _selectedPathSegments = const [];
        _selectedParsedSegments = const [];
        _selectedValue = result.root;
        _queryError = null;
      });
    } catch (e) {
      if (!mounted || token != _parseToken) return;
      setState(() {
        _root = null;
        _stats = null;
        _parsing = false;
        _error = l10n.errorInvalidJson(e.toString());
        _stage = _JsonExplorerStage.input;
        _columns = const [];
        _selectedValue = null;
      });
    }
  }

  Future<void> _openFile() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json', 'txt'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;

      final file = result.files.single;
      final bytes = file.bytes ?? await File(file.path!).readAsBytes();
      if (bytes.isEmpty) {
        setState(() => _error = l10n.jsonExplorerEmptyFile);
        return;
      }
      final text = utf8.decode(bytes);
      _inputController.text = text;
      unawaited(
        _parseInput(
          sourceLabel: l10n.jsonExplorerLoadedFile(
            file.name,
            _formatBytes(bytes.length),
          ),
        ),
      );
    } catch (e) {
      setState(() => _error = l10n.jsonExplorerFileReadError(e.toString()));
    }
  }

  void _clear() {
    _inputController.clear();
    _searchController.clear();
    _jsonPathController.clear();
    _parsedStringCache.clear();
    setState(() {
      _root = null;
      _stats = null;
      _error = null;
      _sourceLabel = null;
      _stage = _JsonExplorerStage.input;
      _columns = const [];
      _selectedValue = null;
      _searchResults = const [];
      _jsonPathResults = const [];
      _queryError = null;
    });
  }

  void _returnToInput() {
    setState(() {
      _stage = _JsonExplorerStage.input;
      _queryError = null;
    });
  }

  void _saveHistory(AppLocalizations l10n) {
    final input = _inputController.text;
    if (input.trim().isEmpty) return;
    final label = _sourceLabel ?? l10n.toolJsonExplorer;
    setState(() {
      _history.removeWhere((entry) => entry.input == input);
      _history.insert(
        0,
        _JsonExplorerHistoryEntry(
          label: label,
          input: input,
          sizeLabel: _formatBytes(utf8.encode(input).length),
          savedAt: DateTime.now(),
        ),
      );
      if (_history.length > 10) _history.removeLast();
    });
  }

  void _selectChild({
    required int columnIndex,
    required _ExplorerColumn column,
    required JsonExplorerChild child,
  }) {
    final realPath =
        column.fromStringJson ? column.realPathSegments : child.pathSegments;
    final parsedPath =
        column.fromStringJson ? child.pathSegments : const <Object>[];
    final childValue = child.value;
    final nextColumns = _columns.take(columnIndex + 1).toList();

    if (childValue is Map || childValue is List) {
      nextColumns.add(
        _ExplorerColumn(
          title: child.key.toString(),
          value: childValue,
          realPathSegments: realPath,
          parsedSegments: parsedPath,
          fromStringJson: column.fromStringJson,
        ),
      );
    }

    setState(() {
      _columns = nextColumns;
      _selectedPathSegments = realPath;
      _selectedParsedSegments = parsedPath;
      _selectedValue = childValue;
    });
  }

  Future<void> _expandSelectedStringJson(AppLocalizations l10n) async {
    final value = _selectedValue;
    if (value is! String) return;
    if (value.length > jsonExplorerStringJsonSoftLimit) {
      final proceed = await showDialog<bool>(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(l10n.jsonExplorerLargeStringJsonTitle),
              content: Text(l10n.jsonExplorerLargeStringJsonMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.actionClear),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(l10n.jsonExplorerExpandStringJson),
                ),
              ],
            ),
      );
      if (proceed != true) return;
    }

    try {
      final cacheKey = _service.formatPath(_selectedPathSegments);
      final parsed =
          _parsedStringCache[cacheKey] ?? _service.parseStringifiedJson(value);
      if (parsed == null) return;
      _parsedStringCache[cacheKey] = parsed;
      setState(() {
        _columns = [
          ..._columns,
          _ExplorerColumn(
            title: l10n.jsonExplorerParsedStringColumn,
            value: parsed,
            realPathSegments: _selectedPathSegments,
            parsedSegments: const [],
            fromStringJson: true,
          ),
        ];
        _selectedParsedSegments = const [];
        _selectedValue = parsed;
      });
    } catch (e) {
      setState(() => _queryError = l10n.errorInvalidJson(e.toString()));
    }
  }

  void _scheduleSearch() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), _runSearch);
  }

  Future<void> _runSearch() async {
    final l10n = AppLocalizations.of(context)!;
    final query = _searchController.text.trim();
    if (query.isEmpty || _root == null) {
      setState(() => _searchResults = const []);
      return;
    }
    setState(() {
      _searching = true;
      _queryError = null;
    });
    try {
      final results = await _service.searchAsync(_inputController.text, query);
      if (!mounted) return;
      setState(() {
        _searchResults = results;
        _searching = false;
        _queryError =
            results.length >= jsonExplorerSearchLimit
                ? l10n.jsonExplorerResultsLimited(jsonExplorerSearchLimit)
                : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _searching = false;
        _queryError = e.toString();
      });
    }
  }

  Future<void> _evaluateJsonPath() async {
    final l10n = AppLocalizations.of(context)!;
    final expression = _jsonPathController.text.trim();
    if (expression.isEmpty || _root == null) {
      setState(() => _jsonPathResults = const []);
      return;
    }
    setState(() {
      _pathSearching = true;
      _queryError = null;
    });
    try {
      final results = await _service.evaluateJsonPathAsync(
        _inputController.text,
        expression,
      );
      if (!mounted) return;
      setState(() {
        _jsonPathResults = results;
        _pathSearching = false;
        _queryError =
            results.length >= jsonExplorerSearchLimit
                ? l10n.jsonExplorerResultsLimited(jsonExplorerSearchLimit)
                : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _pathSearching = false;
        _queryError = l10n.errorInvalidJsonPath(e.toString());
      });
    }
  }

  void _selectSearchResult(JsonExplorerSearchResult result) {
    if (result.isStringifiedJsonResult) {
      final parsed = _service.parsedValueAt(_root, result);
      if (parsed == null) return;
      _selectVirtualPath(result.pathSegments, result.parsedSegments, parsed);
      return;
    }
    _selectRealPath(result.pathSegments);
  }

  void _selectRealPath(List<Object> pathSegments) {
    final value = _service.valueAt(_root, pathSegments);
    if (value == null && pathSegments.isNotEmpty) return;
    setState(() {
      _selectedPathSegments = pathSegments;
      _selectedParsedSegments = const [];
      _selectedValue = value;
      _columns = _columnsForRealPath(pathSegments);
    });
  }

  void _selectVirtualPath(
    List<Object> realPathSegments,
    List<Object> parsedSegments,
    Object? value,
  ) {
    final realValue = _service.valueAt(_root, realPathSegments);
    if (realValue is! String) return;
    final parsedRoot =
        _parsedStringCache[_service.formatPath(realPathSegments)] ??
        _service.parseStringifiedJson(realValue);
    if (parsedRoot == null) return;
    _parsedStringCache[_service.formatPath(realPathSegments)] = parsedRoot;

    setState(() {
      _selectedPathSegments = realPathSegments;
      _selectedParsedSegments = parsedSegments;
      _selectedValue = value;
      _columns = [
        ..._columnsForRealPath(realPathSegments),
        ..._columnsForParsedPath(realPathSegments, parsedRoot, parsedSegments),
      ];
    });
  }

  List<_ExplorerColumn> _columnsForRealPath(List<Object> pathSegments) {
    final columns = <_ExplorerColumn>[
      _ExplorerColumn(
        title: r'$',
        value: _root,
        realPathSegments: const [],
        parsedSegments: const [],
        fromStringJson: false,
      ),
    ];
    var current = _root;
    final currentPath = <Object>[];
    for (final segment in pathSegments) {
      if (current is Map && segment is String) {
        current = current[segment];
      } else if (current is List && segment is int) {
        current = current[segment];
      } else {
        break;
      }
      currentPath.add(segment);
      if (current is Map || current is List) {
        columns.add(
          _ExplorerColumn(
            title: segment.toString(),
            value: current,
            realPathSegments: List<Object>.from(currentPath),
            parsedSegments: const [],
            fromStringJson: false,
          ),
        );
      }
    }
    return columns;
  }

  List<_ExplorerColumn> _columnsForParsedPath(
    List<Object> realPathSegments,
    Object? parsedRoot,
    List<Object> parsedSegments,
  ) {
    final columns = <_ExplorerColumn>[
      _ExplorerColumn(
        title: AppLocalizations.of(context)!.jsonExplorerParsedStringColumn,
        value: parsedRoot,
        realPathSegments: realPathSegments,
        parsedSegments: const [],
        fromStringJson: true,
      ),
    ];
    var current = parsedRoot;
    final currentPath = <Object>[];
    for (final segment in parsedSegments) {
      if (current is Map && segment is String) {
        current = current[segment];
      } else if (current is List && segment is int) {
        current = current[segment];
      } else {
        break;
      }
      currentPath.add(segment);
      if (current is Map || current is List) {
        columns.add(
          _ExplorerColumn(
            title: segment.toString(),
            value: current,
            realPathSegments: realPathSegments,
            parsedSegments: List<Object>.from(currentPath),
            fromStringJson: true,
          ),
        );
      }
    }
    return columns;
  }

  String _prettyOrPreview(Object? value) {
    try {
      return _service.pretty(value);
    } catch (_) {
      return _service.preview(value, maxLength: 4000);
    }
  }

  String _rawValueText(Object? value) {
    if (value is String) return value;
    return _prettyOrPreview(value);
  }

  void _copy(String value, AppLocalizations l10n) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.copiedToClipboard),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _openUrl(String value, AppLocalizations l10n) async {
    final uri = Uri.tryParse(value);
    if (uri == null) return;
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) {
      setState(() => _queryError = l10n.jsonExplorerCannotOpenUrl);
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    final kb = bytes / 1024;
    if (kb < 1024) return '${kb.toStringAsFixed(1)} KB';
    final mb = kb / 1024;
    return '${mb.toStringAsFixed(1)} MB';
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _inputController.dispose();
    _searchController.dispose();
    _jsonPathController.dispose();
    _columnsScrollController.dispose();
    super.dispose();
  }
}

class _ExplorerColumn {
  final String title;
  final Object? value;
  final List<Object> realPathSegments;
  final List<Object> parsedSegments;
  final bool fromStringJson;

  const _ExplorerColumn({
    required this.title,
    required this.value,
    required this.realPathSegments,
    required this.parsedSegments,
    required this.fromStringJson,
  });
}

class _JsonExplorerHistoryEntry {
  final String label;
  final String input;
  final String sizeLabel;
  final DateTime savedAt;

  const _JsonExplorerHistoryEntry({
    required this.label,
    required this.input,
    required this.sizeLabel,
    required this.savedAt,
  });
}

class _ColumnView extends StatelessWidget {
  final _ExplorerColumn column;
  final List<Object> selectedPath;
  final List<Object> selectedParsedPath;
  final JsonExplorerService service;
  final ValueChanged<JsonExplorerChild> onTap;

  const _ColumnView({
    required this.column,
    required this.selectedPath,
    required this.selectedParsedPath,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final children = service.childrenOf(
      column.value,
      column.fromStringJson ? column.parsedSegments : column.realPathSegments,
    );

    return Container(
      width: 280,
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Text(
              column.title,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child:
                children.isEmpty
                    ? const SizedBox()
                    : ListView.builder(
                      itemCount: children.length,
                      itemBuilder: (context, index) {
                        final child = children[index];
                        final isContainer =
                            child.value is Map || child.value is List;
                        final selected =
                            column.fromStringJson
                                ? _samePath(
                                  child.pathSegments,
                                  selectedParsedPath,
                                )
                                : _samePath(child.pathSegments, selectedPath);
                        return _ColumnNodeTile(
                          child: child,
                          selected: selected,
                          isContainer: isContainer,
                          service: service,
                          onTap: () => onTap(child),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }

  static bool _samePath(List<Object> a, List<Object> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class _ColumnNodeTile extends StatelessWidget {
  final JsonExplorerChild child;
  final bool selected;
  final bool isContainer;
  final JsonExplorerService service;
  final VoidCallback onTap;

  const _ColumnNodeTile({
    required this.child,
    required this.selected,
    required this.isContainer,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = child.value;
    final insight = service.insightFor(value);
    final icon = switch (service.typeOf(value)) {
      JsonExplorerNodeType.object => Icons.data_object,
      JsonExplorerNodeType.array => Icons.list_alt,
      JsonExplorerNodeType.string => Icons.short_text,
      JsonExplorerNodeType.number => Icons.pin,
      JsonExplorerNodeType.boolean => Icons.toggle_on_outlined,
      JsonExplorerNodeType.nullValue => Icons.block,
    };

    return Material(
      color: selected ? theme.colorScheme.primaryContainer : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.key.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      insight.kind == JsonExplorerInsightKind.jsonString
                          ? 'JSON string'
                          : service.preview(value),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFamily: isContainer ? null : 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              if (isContainer) const Icon(Icons.chevron_right, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        SelectableText(
          value,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        ),
      ],
    );
  }
}

class _InsightBadge extends StatelessWidget {
  final JsonExplorerInsight insight;

  const _InsightBadge({required this.insight});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (insight.kind) {
      JsonExplorerInsightKind.imageUrl => theme.colorScheme.tertiaryContainer,
      JsonExplorerInsightKind.url => theme.colorScheme.secondaryContainer,
      JsonExplorerInsightKind.jsonString => theme.colorScheme.primaryContainer,
      JsonExplorerInsightKind.color => theme.colorScheme.primaryContainer,
      _ => theme.colorScheme.surfaceContainerHighest,
    };
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          if (insight.kind == JsonExplorerInsightKind.color &&
              insight.detail != null) ...[
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: _parseHexColor(insight.detail!),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: theme.colorScheme.outline),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              insight.detail == null
                  ? insight.label
                  : '${insight.label} · ${insight.detail}',
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _parseHexColor(String hex) {
    final value = int.parse(hex.substring(1), radix: 16);
    return Color(value | 0xFF000000);
  }
}

class _HistoryTile extends StatelessWidget {
  final _JsonExplorerHistoryEntry entry;
  final VoidCallback onTap;

  const _HistoryTile({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.history),
        title: Text(entry.label, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(entry.sizeLabel),
        onTap: onTap,
        textColor: theme.colorScheme.onSurface,
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  final String label;
  final String preview;
  final IconData icon;
  final VoidCallback onTap;

  const _ResultChip({
    required this.label,
    required this.preview,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 250,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Row(
            children: [
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      preview,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyExplorerState extends StatelessWidget {
  final String message;

  const _EmptyExplorerState({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
