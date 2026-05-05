// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'BitKit';

  @override
  String get homeTitle => '开发者工具';

  @override
  String get homeSearch => '搜索工具...';

  @override
  String homeSearchResults(String query) {
    return '正在显示“$query”的搜索结果';
  }

  @override
  String get homeCollapseCategories => '收起分类';

  @override
  String get homeExpandCategories => '展开分类';

  @override
  String get homeNoToolsFound => '当前分类下没有匹配的工具';

  @override
  String get homeNoToolsFoundDescription => '试试其他关键词，或清除搜索后重新浏览完整工具箱。';

  @override
  String homeToolCount(int count) {
    return '$count 个工具';
  }

  @override
  String get homeAllTools => '全部工具';

  @override
  String get categoryConverters => '转换器';

  @override
  String get categoryEncoders => '编码 / 解码器';

  @override
  String get categoryFormatters => '格式化器';

  @override
  String get categoryGenerators => '生成器';

  @override
  String get categoryTesters => '测试器';

  @override
  String get categoryText => '文本工具';

  @override
  String get categoryColor => '颜色工具';

  @override
  String get toolJsonYaml => 'JSON ↔ YAML';

  @override
  String get toolJsonYamlDesc => '在 JSON 和 YAML 之间转换结构化数据。';

  @override
  String get toolCodeExtractor => '代码字符串提纯';

  @override
  String get toolCodeExtractorDesc => '从转义和拼接的代码字符串中提取 JSON、SQL 或纯文本。';

  @override
  String get toolCodeStringBuilder => '代码字符串生成器';

  @override
  String get toolCodeStringBuilderDesc => '将多行文本转换为指定语言的字符串代码。';

  @override
  String get toolDateTime => '日期 / 时间';

  @override
  String get toolDateTimeDesc => '解析时间戳并查看常见日期格式。';

  @override
  String get toolNumberBase => '进制转换';

  @override
  String get toolNumberBaseDesc => '在十进制、十六进制、八进制和二进制之间转换。';

  @override
  String get toolHtmlEncoder => 'HTML 编码 / 解码';

  @override
  String get toolHtmlEncoderDesc => '转义或还原 HTML 实体。';

  @override
  String get toolUrlEncoder => 'URL 编码 / 解码';

  @override
  String get toolUrlEncoderDesc => '编码或解码 URL 安全文本。';

  @override
  String get toolBase64Encoder => 'Base64 编码 / 解码';

  @override
  String get toolBase64EncoderDesc => '在文本与 Base64 之间转换。';

  @override
  String get toolBinaryBase64 => '二进制 Base64 / Data URL';

  @override
  String get toolBinaryBase64Desc => '预览图片 Data URL，并将文件转换为 Base64。';

  @override
  String get toolJwtDecoder => 'JWT 解析器';

  @override
  String get toolJwtDecoderDesc => '查看 token 的头部、载荷和过期状态。';

  @override
  String get toolQrCode => '二维码生成器';

  @override
  String get toolQrCodeDesc => '根据文本或链接生成二维码。';

  @override
  String get toolJsonFormatter => 'JSON 格式化';

  @override
  String get toolJsonFormatterDesc => '格式化或压缩 JSON 数据。';

  @override
  String get toolJsonExplorer => 'JSON Explorer';

  @override
  String get toolJsonExplorerDesc => '用 Finder 式分栏、搜索、JSONPath 和类型识别浏览 JSON。';

  @override
  String get toolSqlFormatter => 'SQL 格式化';

  @override
  String get toolSqlFormatterDesc => '将原始 SQL 排版为更易读的结构。';

  @override
  String get toolXmlFormatter => 'XML 格式化';

  @override
  String get toolXmlFormatterDesc => '格式化或压缩 XML 文档。';

  @override
  String get toolHashGenerator => '哈希生成器';

  @override
  String get toolHashGeneratorDesc => '根据文本生成常见哈希值。';

  @override
  String get toolLoremIpsum => 'Lorem Ipsum';

  @override
  String get toolLoremIpsumDesc => '生成用于占位的段落文本。';

  @override
  String get toolPasswordGenerator => '密码生成器';

  @override
  String get toolPasswordGeneratorDesc => '按规则生成强密码。';

  @override
  String get toolRegexTester => '正则测试器';

  @override
  String get toolRegexTesterDesc => '用示例文本测试正则表达式。';

  @override
  String get toolJsonPath => 'JSON Path';

  @override
  String get toolJsonPathDesc => '使用 JSONPath 查询 JSON 文档。';

  @override
  String get toolMarkdownPreview => 'Markdown 预览';

  @override
  String get toolMarkdownPreviewDesc => '编写 Markdown 并实时查看渲染结果。';

  @override
  String get toolSvgPreview => 'SVG 预览';

  @override
  String get toolSvgPreviewDesc => '预览 SVG 源码，并转换 SVG Data URL。';

  @override
  String get toolDiffViewer => '文本对比';

  @override
  String get toolDiffViewerDesc => '比较两段文本并查看差异。';

  @override
  String get toolCaseConverter => '大小写转换';

  @override
  String get toolCaseConverterDesc => '在常见命名风格之间切换文本。';

  @override
  String get toolTextCounter => '文本统计';

  @override
  String get toolTextCounterDesc => '统计字符、单词、行数和阅读时间。';

  @override
  String get toolColorPicker => '颜色选择器';

  @override
  String get toolColorPickerDesc => '选择颜色并查看多种颜色值。';

  @override
  String get toolMaterialPalette => 'Material 色板';

  @override
  String get toolMaterialPaletteDesc => '浏览 Material 色板并复制颜色值。';

  @override
  String get homeBrowseAll => '浏览全部工具';

  @override
  String get homeClearSearch => '清除搜索';

  @override
  String get homeOpenTool => '打开工具';

  @override
  String get homeFiltered => '已筛选';

  @override
  String get homeSidebarTitle => '工具箱';

  @override
  String get homeSidebarSubtitle => '27 个工具，覆盖 7 个分类';

  @override
  String get homeRecentTools => '最近使用';

  @override
  String get actionCopy => '复制';

  @override
  String get actionPaste => '粘贴';

  @override
  String get actionClear => '清空';

  @override
  String get actionSwap => '交换';

  @override
  String get actionShare => '分享';

  @override
  String get actionEncode => '编码';

  @override
  String get actionDecode => '解码';

  @override
  String get actionCreate => '制作';

  @override
  String get actionFormat => '格式化';

  @override
  String get actionMinify => '压缩';

  @override
  String get actionGenerate => '生成';

  @override
  String get inputLabel => '输入';

  @override
  String get outputLabel => '输出';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsTheme => '主题';

  @override
  String get settingsThemeDescription => '选择 BitKit 如何跟随浅色或深色外观。';

  @override
  String get settingsThemeLight => '浅色';

  @override
  String get settingsThemeDark => '深色';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsLanguage => '语言';

  @override
  String get settingsLanguageDescription => '使用系统语言，或强制指定界面语言。';

  @override
  String get settingsLanguageSystem => '跟随系统';

  @override
  String get settingsLanguageEnglish => '英文';

  @override
  String get settingsLanguageChinese => '中文';

  @override
  String get settingsAbout => '关于';

  @override
  String get settingsAboutDescription => 'BitKit 是一个面向常见开发任务的本地优先工具箱。';

  @override
  String get settingsVersion => '版本 1.0.0';

  @override
  String get settingsCoverage => '27 个工具 · 7 个分类 · 2 种语言';

  @override
  String settingsCurrentTheme(String value) {
    return '当前主题：$value';
  }

  @override
  String settingsCurrentLanguage(String value) {
    return '当前语言：$value';
  }

  @override
  String get toolEmptyOutput => '输出会显示在这里。';

  @override
  String get settingsClipboard => '剪贴板';

  @override
  String get settingsClipboardDescription => '当 BitKit 回到前台时，可以检查剪贴板文本并跳转或推荐匹配的工具。';

  @override
  String get settingsClipboardEnabled => '已启用剪贴板推荐';

  @override
  String get settingsClipboardDisabled => '已禁用剪贴板推荐';

  @override
  String get settingsClipboardBehavior => '只有高置信度内容会直接打开工具，模糊内容只会停留在首页做推荐。';

  @override
  String get clipboardSuggestionTitle => '来自剪贴板的推荐';

  @override
  String get clipboardDismissSuggestion => '忽略推荐';

  @override
  String get clipboardOpenRecommendedTool => '打开推荐工具';

  @override
  String get clipboardDetectedJwt => '检测到 JWT Token';

  @override
  String get clipboardDetectedBase64 => '检测到 Base64 内容';

  @override
  String get clipboardDetectedBinaryBase64 => '检测到二进制 Base64 内容';

  @override
  String get clipboardDetectedColor => '检测到 HEX 颜色值';

  @override
  String get clipboardDetectedDateTime => '检测到时间戳或日期字符串';

  @override
  String get clipboardDetectedJson => '检测到 JSON 内容';

  @override
  String get clipboardDetectedYaml => '检测到 YAML 内容';

  @override
  String get clipboardDetectedXml => '检测到 XML 内容';

  @override
  String get clipboardDetectedSvg => '检测到 SVG 图片内容';

  @override
  String get clipboardDetectedSql => '检测到 SQL 内容';

  @override
  String get clipboardDetectedMarkdown => '检测到 Markdown 内容';

  @override
  String get clipboardDetectedUrl => '检测到 URL';

  @override
  String get clipboardDetectedCodeString => '检测到转义或拼接的代码字符串';

  @override
  String get clipboardDetectedMultilineText => '检测到多行文本';

  @override
  String get extractorSourceLabel => '代码字符串输入';

  @override
  String get extractorSourceHint => '粘贴代码里的字符串、转义 JSON 或 SQL 片段...';

  @override
  String get extractorOutputLabel => '提纯结果';

  @override
  String get extractorOutputPlaceholder => '提纯后的文本会显示在这里。';

  @override
  String get extractorDetectedKind => '识别类型';

  @override
  String get extractorSegments => '片段数';

  @override
  String get extractorMode => '提取模式';

  @override
  String get extractorModeQuoted => '引号字符串';

  @override
  String get extractorModeRaw => '原始文本';

  @override
  String get extractorActionsTitle => '下一步';

  @override
  String get extractorOpenJsonFormatter => '打开 JSON 格式化';

  @override
  String get extractorOpenSqlFormatter => '打开 SQL 格式化';

  @override
  String get extractorKindJson => 'JSON';

  @override
  String get extractorKindSql => 'SQL';

  @override
  String get extractorKindXml => 'XML';

  @override
  String get extractorKindText => '文本';

  @override
  String extractorWarnings(int count) {
    return '$count 条警告';
  }

  @override
  String get labelJson => 'JSON';

  @override
  String get builderInput => '多行文本';

  @override
  String get builderInputHint => '粘贴要转换成代码字符串的文本...';

  @override
  String get builderOutput => '字符串代码';

  @override
  String get builderLanguage => '目标语言';

  @override
  String get builderCompatibility => '兼容性';

  @override
  String get builderCompatible => '兼容';

  @override
  String get builderModern => '现代';

  @override
  String get builderOutputStyle => '输出风格';

  @override
  String get builderStyleLiteral => '字面量';

  @override
  String get builderStyleConcatenated => '逐行拼接';

  @override
  String get builderStyleSingleLine => '单行转义';

  @override
  String get builderVariableName => '变量名';

  @override
  String get builderIncludeAssignment => '生成赋值语句';

  @override
  String get builderPreserveTextNewlines => '保留文本换行';

  @override
  String get builderKeepCodeLineBreaks => '保持代码换行';

  @override
  String get builderCompactMode => '紧凑模式';

  @override
  String get builderNormalizedInput => '实际转换文本';

  @override
  String get builderTrailingNewline => '末尾换行';

  @override
  String get builderModernFallback => '现代语法已回退';

  @override
  String get builderYes => '是';

  @override
  String get builderNo => '否';

  @override
  String get labelJsonPath => 'JSONPath';

  @override
  String get labelYaml => 'YAML';

  @override
  String get labelBase64 => 'Base64';

  @override
  String get labelHtmlEntities => 'HTML 实体';

  @override
  String get labelUrlEncoded => 'URL 编码';

  @override
  String get hintPasteJson => '在此粘贴 JSON...';

  @override
  String get hintPasteYaml => '在此粘贴 YAML...';

  @override
  String get hintPasteXml => '在此粘贴 XML...';

  @override
  String get hintPasteSql => '在此粘贴 SQL...';

  @override
  String get hintPasteJsonDocument => '在此粘贴 JSON 文档...';

  @override
  String get hintTextToEncode => '输入要编码的文本...';

  @override
  String get hintBase64ToDecode => '输入要解码的 Base64...';

  @override
  String get hintHtmlEntitiesToDecode => '输入要解码的 HTML 实体...';

  @override
  String get hintUrlEncodedToDecode => '输入要解码的 URL 编码文本...';

  @override
  String get hintPasteJwt => '在此粘贴 JWT Token...';

  @override
  String get hintJwtSecret => '用于 HMAC 签名的密钥...';

  @override
  String get hintRegexPattern => '输入正则表达式，例如 \\d+ ...';

  @override
  String get hintRegexTestString => '输入待测试文本...';

  @override
  String get hintJsonPathExpression => '输入 JSONPath 表达式，例如 \$.store.book[*].author ...';

  @override
  String get labelPattern => '表达式';

  @override
  String get labelTestString => '测试文本';

  @override
  String get labelMatchPreview => '匹配预览';

  @override
  String get labelGroups => '分组';

  @override
  String get labelRegexCaseInsensitive => '忽略大小写 (i)';

  @override
  String get labelRegexMultiline => '多行模式 (m)';

  @override
  String get labelRegexDotAll => '点号匹配换行 (s)';

  @override
  String get labelHeader => '头部';

  @override
  String get labelPayload => '载荷';

  @override
  String get labelSignature => '签名';

  @override
  String get labelExpires => '过期时间';

  @override
  String get labelIssuedAt => '签发时间';

  @override
  String get labelNotBefore => '生效时间';

  @override
  String get labelHexInput => 'HEX 输入';

  @override
  String get labelPreview => '预览';

  @override
  String get labelColorValues => '颜色值';

  @override
  String get labelHistory => '历史记录';

  @override
  String get labelCurrentTime => '当前时间';

  @override
  String get labelIso8601 => 'ISO 8601';

  @override
  String get labelDate => '日期';

  @override
  String get labelTime => '时间';

  @override
  String get labelDayOfWeek => '星期';

  @override
  String get labelRelative => '相对时间';

  @override
  String get labelTimestampMs => '时间戳（毫秒）';

  @override
  String get labelTimestampSeconds => '时间戳（秒）';

  @override
  String get labelMarkdown => 'Markdown';

  @override
  String get labelConversions => '转换结果';

  @override
  String get labelStatistics => '统计';

  @override
  String get labelCharacters => '字符数';

  @override
  String get labelNoSpaces => '不含空格';

  @override
  String get labelWords => '单词数';

  @override
  String get labelLines => '行数';

  @override
  String get labelSentences => '句子数';

  @override
  String get labelParagraphs => '段落数';

  @override
  String get labelReadingTime => '阅读时间';

  @override
  String get labelDiff => '差异';

  @override
  String get labelUnified => '统一视图';

  @override
  String get labelSideBySide => '并排视图';

  @override
  String get labelTextA => '文本 A';

  @override
  String get labelTextB => '文本 B';

  @override
  String get labelAddition => '新增';

  @override
  String get labelDeletion => '删除';

  @override
  String get labelOptions => '选项';

  @override
  String get labelAdvancedOptions => '高级选项';

  @override
  String get labelAlgorithm => '算法';

  @override
  String get labelSecret => '密钥';

  @override
  String get labelIndent => '缩进';

  @override
  String get labelSortKeys => '键名排序';

  @override
  String get labelBase64Padding => '包含 Base64 padding';

  @override
  String get binaryBase64OpenFile => '打开文件';

  @override
  String get binaryBase64Input => 'Data URL 或 Base64';

  @override
  String get binaryBase64InputHint => '粘贴 data:image/png;base64,... 或图片 Base64...';

  @override
  String get binaryBase64Details => '详情';

  @override
  String get binaryBase64DataUrl => 'Data URL';

  @override
  String get binaryBase64MimeType => 'MIME 类型';

  @override
  String get binaryBase64Size => '大小';

  @override
  String get binaryBase64PreviewAvailable => '可预览图片';

  @override
  String get binaryBase64PreviewUnavailable => '无法预览';

  @override
  String get binaryBase64ShareDecodedFile => '分享解码文件';

  @override
  String get labelLength => '长度';

  @override
  String get labelUppercase => '大写字母 (A-Z)';

  @override
  String get labelLowercase => '小写字母 (a-z)';

  @override
  String get labelDigits => '数字 (0-9)';

  @override
  String get labelSpecialCharacters => '特殊字符';

  @override
  String get labelErrorCorrection => '纠错级别';

  @override
  String get labelParagraphCount => '段落数';

  @override
  String get labelSentencesPerParagraph => '每段句数';

  @override
  String get labelDecimal => 'DEC';

  @override
  String get labelHex => 'HEX';

  @override
  String get labelOctal => 'OCT';

  @override
  String get labelBinary => 'BIN';

  @override
  String get strengthWeak => '弱';

  @override
  String get strengthMedium => '中';

  @override
  String get strengthStrong => '强';

  @override
  String get strengthVeryStrong => '很强';

  @override
  String get actionSaveToHistory => '保存到历史';

  @override
  String get statusTokenExpired => 'Token 已过期';

  @override
  String get statusTokenValid => 'Token 有效';

  @override
  String get messageNoMatchesFound => '没有匹配结果。';

  @override
  String get messageRegexPreviewPlaceholder => '测试文本会显示在这里...';

  @override
  String get messagePreviewWillAppear => '预览会显示在这里...';

  @override
  String get messageStartWithClassicLorem => '以“Lorem ipsum dolor sit amet...”开头';

  @override
  String get messageEnterTextToGenerateQr => '输入文本后生成二维码';

  @override
  String get messageJwtDecodeNotVerify => 'JWT 解码只解析 Token 内容。除非使用密钥制作签名 Token，否则不会验证签名。';

  @override
  String errorInvalidJson(Object error) {
    return 'JSON 无效：$error';
  }

  @override
  String errorInvalidJsonPath(Object error) {
    return 'JSONPath 无效：$error';
  }

  @override
  String get errorInvalidJwt => 'JWT 无效：必须由 3 段点分结构组成';

  @override
  String resultCount(int count) {
    return '$count 个结果';
  }

  @override
  String matchCount(int count) {
    return '找到 $count 个匹配';
  }

  @override
  String historyCount(int count) {
    return '历史记录（最近 $count 个）';
  }

  @override
  String readingTimeMinutes(int count) {
    return '$count 分钟';
  }

  @override
  String get readingTimeLessThanMinute => '少于 1 分钟';

  @override
  String get relativeAgo => '前';

  @override
  String get relativeFromNow => '后';

  @override
  String relativeSeconds(int count, String suffix) {
    return '$count 秒$suffix';
  }

  @override
  String relativeMinutes(int count, String suffix) {
    return '$count 分钟$suffix';
  }

  @override
  String relativeHours(int count, String suffix) {
    return '$count 小时$suffix';
  }

  @override
  String relativeDays(int count, String suffix) {
    return '$count 天$suffix';
  }

  @override
  String relativeMonths(int count, String suffix) {
    return '$count 个月$suffix';
  }

  @override
  String relativeYears(int count, String suffix) {
    return '$count 年$suffix';
  }

  @override
  String labelSizePx(int size) {
    return '尺寸：${size}px';
  }

  @override
  String get hintDateTimeInput => '输入时间戳或日期字符串，例如 1714000000、2024-01-01T00:00:00Z ...';

  @override
  String get hintTextToConvert => '输入要转换的文本...';

  @override
  String get hintTypeOrPasteText => '输入或粘贴文本...';

  @override
  String get hintTypeMarkdown => '输入 Markdown...';

  @override
  String get svgPreviewOpenFile => '打开 SVG 文件';

  @override
  String get svgPreviewInput => 'SVG 源码或 Data URL';

  @override
  String get svgPreviewInputHint => '粘贴 <svg ...> 或 data:image/svg+xml,...';

  @override
  String get svgPreviewDetails => '详情';

  @override
  String get svgPreviewSource => 'SVG 源码';

  @override
  String get svgPreviewDataUrl => 'SVG Data URL';

  @override
  String get svgPreviewSourceKind => '来源';

  @override
  String get svgPreviewSize => '大小';

  @override
  String get svgPreviewSecurity => '安全状态';

  @override
  String get svgPreviewSafeStatic => '已接受静态 SVG';

  @override
  String get svgPreviewKindSource => 'SVG 源码';

  @override
  String get svgPreviewKindDataUrl => 'UTF-8 Data URL';

  @override
  String get svgPreviewKindBase64DataUrl => 'Base64 Data URL';

  @override
  String get svgPreviewPreviewUnavailable => '无法预览';

  @override
  String get hintDiffOriginal => '输入原始文本...';

  @override
  String get hintDiffModified => '输入修改后文本...';

  @override
  String get hintTextToHash => '输入要计算哈希的文本...';

  @override
  String get hintQrInput => '输入要编码的文本或 URL...';

  @override
  String get hintHexColor => '#000000';

  @override
  String get errorInvalidDateTime => '无法解析日期或时间输入。';

  @override
  String get errorInvalidInput => '输入无效';

  @override
  String get errorCannotDecode => '无法解码输入';

  @override
  String get copiedToClipboard => '已复制到剪贴板';

  @override
  String get feedbackNothingToCopy => '没有可复制的内容。';

  @override
  String get feedbackNothingToPaste => '剪贴板为空。';

  @override
  String toolStatusCharacters(int count) {
    return '$count 个字符';
  }

  @override
  String toolStatusLines(int count) {
    return '$count 行';
  }

  @override
  String get jsonExplorerInputTitle => '从 JSON 开始';

  @override
  String get jsonExplorerInputDescription => '粘贴 JSON 文档、打开本地 JSON 文件，或载入示例后开始导览。';

  @override
  String get jsonExplorerOpenFile => '打开文件';

  @override
  String get jsonExplorerChangeJson => '更换 JSON';

  @override
  String get jsonExplorerBrowse => '浏览';

  @override
  String get jsonExplorerDetails => '详情';

  @override
  String get jsonExplorerParse => '解析';

  @override
  String get jsonExplorerSample => '示例';

  @override
  String get jsonExplorerLoadingFile => '正在加载文件...';

  @override
  String get jsonExplorerParsing => '正在解析 JSON...';

  @override
  String get jsonExplorerParsed => 'JSON 已解析';

  @override
  String jsonExplorerStats(int nodes, int objects, int arrays, int depth) {
    return '$nodes 个节点 · $objects 个对象 · $arrays 个数组 · 深度 $depth';
  }

  @override
  String get jsonExplorerSearchHint => '搜索 key、路径或值...';

  @override
  String get jsonExplorerCopyPath => '复制路径';

  @override
  String get jsonExplorerCopyValue => '复制值';

  @override
  String get jsonExplorerCopyFormatted => '复制格式化 JSON';

  @override
  String get jsonExplorerShowFormatted => '显示格式化值';

  @override
  String get jsonExplorerFormattedDeferred => '较大的值会延迟渲染格式化内容。需要完整 JSON 时可使用显示格式化值或复制格式化 JSON。';

  @override
  String get jsonExplorerRawValue => '原始值';

  @override
  String get jsonExplorerUtcTime => 'UTC 时间';

  @override
  String get jsonExplorerLocalTime => '本地时间';

  @override
  String get jsonExplorerBreadcrumbParsed => 'parsed';

  @override
  String get jsonExplorerExpandStringJson => '展开 JSON 字符串';

  @override
  String get jsonExplorerOpenUrl => '打开 URL';

  @override
  String get jsonExplorerPreviewImage => '预览图片';

  @override
  String get jsonExplorerImageLoadFailed => '图片预览失败。';

  @override
  String get jsonExplorerLargeInputNotice => '检测到大输入，解析可能需要几秒。';

  @override
  String get jsonExplorerEmptyFile => '所选文件为空。';

  @override
  String jsonExplorerLoadedFile(String name, String size) {
    return '已载入 $name（$size）';
  }

  @override
  String jsonExplorerFileReadError(Object error) {
    return '无法读取文件：$error';
  }

  @override
  String get jsonExplorerLargeStringJsonTitle => '较大的 JSON 字符串';

  @override
  String get jsonExplorerLargeStringJsonMessage => '这个字符串超过 1 MB，展开可能需要几秒。';

  @override
  String get jsonExplorerParsedStringColumn => '解析后的字符串';

  @override
  String jsonExplorerResultsLimited(int count) {
    return '仅显示前 $count 个结果。';
  }

  @override
  String get jsonExplorerCannotOpenUrl => '无法打开 URL。';
}
