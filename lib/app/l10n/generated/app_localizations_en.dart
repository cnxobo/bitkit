// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'BitKit';

  @override
  String get homeTitle => 'Developer Tools';

  @override
  String get homeSearch => 'Search tools...';

  @override
  String homeSearchResults(String query) {
    return 'Showing results for \"$query\"';
  }

  @override
  String get homeCollapseCategories => 'Collapse categories';

  @override
  String get homeExpandCategories => 'Expand categories';

  @override
  String get homeNoToolsFound => 'No matching tools in this category';

  @override
  String get homeNoToolsFoundDescription => 'Try another keyword, or clear the search to browse the full toolbox again.';

  @override
  String homeToolCount(int count) {
    return '$count tools';
  }

  @override
  String get homeAllTools => 'All tools';

  @override
  String get categoryConverters => 'Converters';

  @override
  String get categoryEncoders => 'Encoders / Decoders';

  @override
  String get categoryFormatters => 'Formatters';

  @override
  String get categoryGenerators => 'Generators';

  @override
  String get categoryTesters => 'Testers';

  @override
  String get categoryText => 'Text';

  @override
  String get categoryColor => 'Color';

  @override
  String get toolJsonYaml => 'JSON ↔ YAML';

  @override
  String get toolJsonYamlDesc => 'Convert structured data between JSON and YAML.';

  @override
  String get toolCodeExtractor => 'Code String Extractor';

  @override
  String get toolCodeExtractorDesc => 'Extract JSON, SQL, or text from escaped code strings.';

  @override
  String get toolCodeStringBuilder => 'Code String Builder';

  @override
  String get toolCodeStringBuilderDesc => 'Turn multiline text into language-specific string code.';

  @override
  String get toolDateTime => 'Date / Time';

  @override
  String get toolDateTimeDesc => 'Parse timestamps and inspect common date formats.';

  @override
  String get toolNumberBase => 'Number Base';

  @override
  String get toolNumberBaseDesc => 'Convert values across decimal, hex, octal, and binary.';

  @override
  String get toolHtmlEncoder => 'HTML Encode / Decode';

  @override
  String get toolHtmlEncoderDesc => 'Escape or unescape HTML entities.';

  @override
  String get toolUrlEncoder => 'URL Encode / Decode';

  @override
  String get toolUrlEncoderDesc => 'Encode or decode URL-safe text.';

  @override
  String get toolBase64Encoder => 'Base64 Encode / Decode';

  @override
  String get toolBase64EncoderDesc => 'Transform text to and from Base64.';

  @override
  String get toolBinaryBase64 => 'Binary Base64 / Data URL';

  @override
  String get toolBinaryBase64Desc => 'Preview image Data URLs and convert files to Base64.';

  @override
  String get toolJwtDecoder => 'JWT Decoder';

  @override
  String get toolJwtDecoderDesc => 'Inspect token header, payload, and expiry state.';

  @override
  String get toolQrCode => 'QR Code Generator';

  @override
  String get toolQrCodeDesc => 'Generate QR codes from text or links.';

  @override
  String get toolJsonFormatter => 'JSON Formatter';

  @override
  String get toolJsonFormatterDesc => 'Pretty-print or minify JSON payloads.';

  @override
  String get toolJsonExplorer => 'JSON Explorer';

  @override
  String get toolJsonExplorerDesc => 'Browse JSON with Finder-style columns, search, JSONPath, and rich value insights.';

  @override
  String get toolSqlFormatter => 'SQL Formatter';

  @override
  String get toolSqlFormatterDesc => 'Format raw SQL into a more readable layout.';

  @override
  String get toolXmlFormatter => 'XML Formatter';

  @override
  String get toolXmlFormatterDesc => 'Pretty-print or compact XML documents.';

  @override
  String get toolHashGenerator => 'Hash Generator';

  @override
  String get toolHashGeneratorDesc => 'Generate common hashes from plain text input.';

  @override
  String get toolLoremIpsum => 'Lorem Ipsum';

  @override
  String get toolLoremIpsumDesc => 'Generate placeholder paragraphs for mock content.';

  @override
  String get toolPasswordGenerator => 'Password Generator';

  @override
  String get toolPasswordGeneratorDesc => 'Create strong passwords with adjustable rules.';

  @override
  String get toolRegexTester => 'Regex Tester';

  @override
  String get toolRegexTesterDesc => 'Test regular expressions against sample text.';

  @override
  String get toolJsonPath => 'JSON Path';

  @override
  String get toolJsonPathDesc => 'Query JSON documents with JSONPath expressions.';

  @override
  String get toolMarkdownPreview => 'Markdown Preview';

  @override
  String get toolMarkdownPreviewDesc => 'Write Markdown and preview the rendered result.';

  @override
  String get toolSvgPreview => 'SVG Preview';

  @override
  String get toolSvgPreviewDesc => 'Preview SVG source and convert SVG Data URLs.';

  @override
  String get toolDiffViewer => 'Text Diff';

  @override
  String get toolDiffViewerDesc => 'Compare two text blocks and inspect changes.';

  @override
  String get toolCaseConverter => 'Case Converter';

  @override
  String get toolCaseConverterDesc => 'Switch text between common naming conventions.';

  @override
  String get toolTextCounter => 'Text Counter';

  @override
  String get toolTextCounterDesc => 'Count characters, words, lines, and reading time.';

  @override
  String get toolColorPicker => 'Color Picker';

  @override
  String get toolColorPickerDesc => 'Pick a color and inspect multiple color values.';

  @override
  String get toolMaterialPalette => 'Material Palette';

  @override
  String get toolMaterialPaletteDesc => 'Browse Material color swatches and copy values.';

  @override
  String get homeBrowseAll => 'Browse all tools';

  @override
  String get homeClearSearch => 'Clear search';

  @override
  String get homeOpenTool => 'Open tool';

  @override
  String get homeFiltered => 'Filtered';

  @override
  String get homeSidebarTitle => 'Toolbox';

  @override
  String get homeSidebarSubtitle => '27 tools across 7 categories';

  @override
  String get homeRecentTools => 'Recent tools';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionPaste => 'Paste';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionSwap => 'Swap';

  @override
  String get actionShare => 'Share';

  @override
  String get actionEncode => 'Encode';

  @override
  String get actionDecode => 'Decode';

  @override
  String get actionCreate => 'Create';

  @override
  String get actionFormat => 'Format';

  @override
  String get actionMinify => 'Minify';

  @override
  String get actionGenerate => 'Generate';

  @override
  String get inputLabel => 'Input';

  @override
  String get outputLabel => 'Output';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeDescription => 'Choose how BitKit follows light and dark appearance.';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageDescription => 'Use the system language or force a specific interface language.';

  @override
  String get settingsLanguageSystem => 'System';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageChinese => 'Chinese';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAboutDescription => 'BitKit is a local-first toolbox for common developer tasks.';

  @override
  String get settingsVersion => 'Version 1.0.0';

  @override
  String get settingsCoverage => '27 tools · 7 categories · 2 languages';

  @override
  String settingsCurrentTheme(String value) {
    return 'Current theme: $value';
  }

  @override
  String settingsCurrentLanguage(String value) {
    return 'Current language: $value';
  }

  @override
  String get toolEmptyOutput => 'Output will appear here.';

  @override
  String get settingsClipboard => 'Clipboard';

  @override
  String get settingsClipboardDescription => 'When BitKit returns to the foreground, it can inspect clipboard text and route you to a matching tool.';

  @override
  String get settingsClipboardEnabled => 'Clipboard suggestions enabled';

  @override
  String get settingsClipboardDisabled => 'Clipboard suggestions disabled';

  @override
  String get settingsClipboardBehavior => 'Only high-confidence content opens directly. Ambiguous content stays on the home page as a recommendation.';

  @override
  String get clipboardSuggestionTitle => 'Recommended from clipboard';

  @override
  String get clipboardDismissSuggestion => 'Dismiss recommendation';

  @override
  String get clipboardOpenRecommendedTool => 'Open recommended tool';

  @override
  String get clipboardDetectedJwt => 'Detected a JWT token';

  @override
  String get clipboardDetectedBase64 => 'Detected Base64 content';

  @override
  String get clipboardDetectedBinaryBase64 => 'Detected binary Base64 content';

  @override
  String get clipboardDetectedColor => 'Detected a HEX color value';

  @override
  String get clipboardDetectedDateTime => 'Detected a timestamp or date string';

  @override
  String get clipboardDetectedJson => 'Detected JSON content';

  @override
  String get clipboardDetectedYaml => 'Detected YAML content';

  @override
  String get clipboardDetectedXml => 'Detected XML content';

  @override
  String get clipboardDetectedSvg => 'Detected SVG image content';

  @override
  String get clipboardDetectedSql => 'Detected SQL content';

  @override
  String get clipboardDetectedMarkdown => 'Detected Markdown content';

  @override
  String get clipboardDetectedUrl => 'Detected a URL';

  @override
  String get clipboardDetectedCodeString => 'Detected an escaped or concatenated code string';

  @override
  String get clipboardDetectedMultilineText => 'Detected multiline text';

  @override
  String get extractorSourceLabel => 'Code String Input';

  @override
  String get extractorSourceHint => 'Paste code strings, escaped JSON, or SQL snippets here...';

  @override
  String get extractorOutputLabel => 'Extracted Output';

  @override
  String get extractorOutputPlaceholder => 'Extracted text will appear here.';

  @override
  String get extractorDetectedKind => 'Detected Type';

  @override
  String get extractorSegments => 'Segments';

  @override
  String get extractorMode => 'Extraction Mode';

  @override
  String get extractorModeQuoted => 'Quoted strings';

  @override
  String get extractorModeRaw => 'Raw text';

  @override
  String get extractorActionsTitle => 'Next Step';

  @override
  String get extractorOpenJsonFormatter => 'Open JSON Formatter';

  @override
  String get extractorOpenSqlFormatter => 'Open SQL Formatter';

  @override
  String get extractorKindJson => 'JSON';

  @override
  String get extractorKindSql => 'SQL';

  @override
  String get extractorKindXml => 'XML';

  @override
  String get extractorKindText => 'Text';

  @override
  String extractorWarnings(int count) {
    return '$count warning(s)';
  }

  @override
  String get labelJson => 'JSON';

  @override
  String get builderInput => 'Multiline Text';

  @override
  String get builderInputHint => 'Paste text to turn into code string literals...';

  @override
  String get builderOutput => 'String Code';

  @override
  String get builderLanguage => 'Language';

  @override
  String get builderCompatibility => 'Compatibility';

  @override
  String get builderCompatible => 'Compatible';

  @override
  String get builderModern => 'Modern';

  @override
  String get builderOutputStyle => 'Output style';

  @override
  String get builderStyleLiteral => 'Literal';

  @override
  String get builderStyleConcatenated => 'Concatenated';

  @override
  String get builderStyleSingleLine => 'Single line';

  @override
  String get builderVariableName => 'Variable name';

  @override
  String get builderIncludeAssignment => 'Generate assignment';

  @override
  String get builderPreserveTextNewlines => 'Preserve text newlines';

  @override
  String get builderKeepCodeLineBreaks => 'Keep code line breaks';

  @override
  String get builderCompactMode => 'Compact mode';

  @override
  String get builderNormalizedInput => 'Normalized input';

  @override
  String get builderTrailingNewline => 'Trailing newline';

  @override
  String get builderModernFallback => 'Modern syntax fell back';

  @override
  String get builderYes => 'Yes';

  @override
  String get builderNo => 'No';

  @override
  String get labelJsonPath => 'JSONPath';

  @override
  String get labelYaml => 'YAML';

  @override
  String get labelBase64 => 'Base64';

  @override
  String get labelHtmlEntities => 'HTML Entities';

  @override
  String get labelUrlEncoded => 'URL Encoded';

  @override
  String get hintPasteJson => 'Paste JSON here...';

  @override
  String get hintPasteYaml => 'Paste YAML here...';

  @override
  String get hintPasteXml => 'Paste XML here...';

  @override
  String get hintPasteSql => 'Paste SQL here...';

  @override
  String get hintPasteJsonDocument => 'Paste JSON document here...';

  @override
  String get hintTextToEncode => 'Text to encode...';

  @override
  String get hintBase64ToDecode => 'Base64 to decode...';

  @override
  String get hintHtmlEntitiesToDecode => 'HTML entities to decode...';

  @override
  String get hintUrlEncodedToDecode => 'URL encoded text to decode...';

  @override
  String get hintPasteJwt => 'Paste JWT token here...';

  @override
  String get hintJwtSecret => 'Secret for HMAC signing...';

  @override
  String get hintRegexPattern => 'Enter regex pattern (e.g. \\d+)...';

  @override
  String get hintRegexTestString => 'Enter test string...';

  @override
  String get hintJsonPathExpression => 'Enter JSONPath expression (e.g. \$.store.book[*].author)...';

  @override
  String get labelPattern => 'Pattern';

  @override
  String get labelTestString => 'Test String';

  @override
  String get labelMatchPreview => 'Match Preview';

  @override
  String get labelGroups => 'Groups';

  @override
  String get labelRegexCaseInsensitive => 'Case-insensitive (i)';

  @override
  String get labelRegexMultiline => 'Multiline (m)';

  @override
  String get labelRegexDotAll => 'Dot-all (s)';

  @override
  String get labelHeader => 'Header';

  @override
  String get labelPayload => 'Payload';

  @override
  String get labelSignature => 'Signature';

  @override
  String get labelExpires => 'Expires';

  @override
  String get labelIssuedAt => 'Issued At';

  @override
  String get labelNotBefore => 'Not Before';

  @override
  String get labelHexInput => 'HEX Input';

  @override
  String get labelPreview => 'Preview';

  @override
  String get labelColorValues => 'Color Values';

  @override
  String get labelHistory => 'History';

  @override
  String get labelCurrentTime => 'Current Time';

  @override
  String get labelIso8601 => 'ISO 8601';

  @override
  String get labelDate => 'Date';

  @override
  String get labelTime => 'Time';

  @override
  String get labelDayOfWeek => 'Day of Week';

  @override
  String get labelRelative => 'Relative';

  @override
  String get labelTimestampMs => 'Timestamp (ms)';

  @override
  String get labelTimestampSeconds => 'Timestamp (s)';

  @override
  String get labelMarkdown => 'Markdown';

  @override
  String get labelConversions => 'Conversions';

  @override
  String get labelStatistics => 'Statistics';

  @override
  String get labelCharacters => 'Characters';

  @override
  String get labelNoSpaces => 'No Spaces';

  @override
  String get labelWords => 'Words';

  @override
  String get labelLines => 'Lines';

  @override
  String get labelSentences => 'Sentences';

  @override
  String get labelParagraphs => 'Paragraphs';

  @override
  String get labelReadingTime => 'Reading Time';

  @override
  String get labelDiff => 'Diff';

  @override
  String get labelUnified => 'Unified';

  @override
  String get labelSideBySide => 'Side-by-side';

  @override
  String get labelTextA => 'Text A';

  @override
  String get labelTextB => 'Text B';

  @override
  String get labelAddition => 'Addition';

  @override
  String get labelDeletion => 'Deletion';

  @override
  String get labelOptions => 'Options';

  @override
  String get labelAdvancedOptions => 'Advanced options';

  @override
  String get labelAlgorithm => 'Algorithm';

  @override
  String get labelSecret => 'Secret';

  @override
  String get labelIndent => 'Indent';

  @override
  String get labelSortKeys => 'Sort keys';

  @override
  String get labelBase64Padding => 'Include Base64 padding';

  @override
  String get binaryBase64OpenFile => 'Open file';

  @override
  String get binaryBase64Input => 'Data URL or Base64';

  @override
  String get binaryBase64InputHint => 'Paste data:image/png;base64,... or image Base64...';

  @override
  String get binaryBase64Details => 'Details';

  @override
  String get binaryBase64DataUrl => 'Data URL';

  @override
  String get binaryBase64MimeType => 'MIME type';

  @override
  String get binaryBase64Size => 'Size';

  @override
  String get binaryBase64PreviewAvailable => 'Image preview available';

  @override
  String get binaryBase64PreviewUnavailable => 'Preview unavailable';

  @override
  String get binaryBase64ShareDecodedFile => 'Share decoded file';

  @override
  String get labelLength => 'Length';

  @override
  String get labelUppercase => 'Uppercase (A-Z)';

  @override
  String get labelLowercase => 'Lowercase (a-z)';

  @override
  String get labelDigits => 'Digits (0-9)';

  @override
  String get labelSpecialCharacters => 'Special characters';

  @override
  String get labelErrorCorrection => 'Error Correction';

  @override
  String get labelParagraphCount => 'Paragraphs';

  @override
  String get labelSentencesPerParagraph => 'Sentences per paragraph';

  @override
  String get labelDecimal => 'DEC';

  @override
  String get labelHex => 'HEX';

  @override
  String get labelOctal => 'OCT';

  @override
  String get labelBinary => 'BIN';

  @override
  String get strengthWeak => 'Weak';

  @override
  String get strengthMedium => 'Medium';

  @override
  String get strengthStrong => 'Strong';

  @override
  String get strengthVeryStrong => 'Very Strong';

  @override
  String get actionSaveToHistory => 'Save to History';

  @override
  String get statusTokenExpired => 'Token Expired';

  @override
  String get statusTokenValid => 'Token Valid';

  @override
  String get messageNoMatchesFound => 'No matches found.';

  @override
  String get messageRegexPreviewPlaceholder => 'Test string will appear here...';

  @override
  String get messagePreviewWillAppear => 'Preview will appear here...';

  @override
  String get messageStartWithClassicLorem => 'Start with \"Lorem ipsum dolor sit amet...\"';

  @override
  String get messageEnterTextToGenerateQr => 'Enter text to generate QR code';

  @override
  String get messageJwtDecodeNotVerify => 'JWT decoding only parses token contents. It does not verify signatures unless you create a signed token with a secret.';

  @override
  String errorInvalidJson(Object error) {
    return 'Invalid JSON: $error';
  }

  @override
  String errorInvalidJsonPath(Object error) {
    return 'Invalid JSONPath: $error';
  }

  @override
  String get errorInvalidJwt => 'Invalid JWT: must have 3 parts separated by dots';

  @override
  String resultCount(int count) {
    return '$count results';
  }

  @override
  String matchCount(int count) {
    return '$count matches found';
  }

  @override
  String historyCount(int count) {
    return 'History (last $count)';
  }

  @override
  String readingTimeMinutes(int count) {
    return '$count min';
  }

  @override
  String get readingTimeLessThanMinute => '< 1 min';

  @override
  String get relativeAgo => 'ago';

  @override
  String get relativeFromNow => 'from now';

  @override
  String relativeSeconds(int count, String suffix) {
    return '${count}s $suffix';
  }

  @override
  String relativeMinutes(int count, String suffix) {
    return '${count}m $suffix';
  }

  @override
  String relativeHours(int count, String suffix) {
    return '${count}h $suffix';
  }

  @override
  String relativeDays(int count, String suffix) {
    return '${count}d $suffix';
  }

  @override
  String relativeMonths(int count, String suffix) {
    return '${count}mo $suffix';
  }

  @override
  String relativeYears(int count, String suffix) {
    return '${count}y $suffix';
  }

  @override
  String labelSizePx(int size) {
    return 'Size: ${size}px';
  }

  @override
  String get hintDateTimeInput => 'Timestamp or date string (e.g. 1714000000, 2024-01-01T00:00:00Z)...';

  @override
  String get hintTextToConvert => 'Enter text to convert...';

  @override
  String get hintTypeOrPasteText => 'Type or paste text here...';

  @override
  String get hintTypeMarkdown => 'Type Markdown here...';

  @override
  String get svgPreviewOpenFile => 'Open SVG file';

  @override
  String get svgPreviewInput => 'SVG Source or Data URL';

  @override
  String get svgPreviewInputHint => 'Paste <svg ...> or data:image/svg+xml,...';

  @override
  String get svgPreviewDetails => 'Details';

  @override
  String get svgPreviewSource => 'SVG Source';

  @override
  String get svgPreviewDataUrl => 'SVG Data URL';

  @override
  String get svgPreviewSourceKind => 'Source';

  @override
  String get svgPreviewSize => 'Size';

  @override
  String get svgPreviewSecurity => 'Security';

  @override
  String get svgPreviewSafeStatic => 'Static SVG accepted';

  @override
  String get svgPreviewKindSource => 'SVG source';

  @override
  String get svgPreviewKindDataUrl => 'UTF-8 Data URL';

  @override
  String get svgPreviewKindBase64DataUrl => 'Base64 Data URL';

  @override
  String get svgPreviewPreviewUnavailable => 'Preview unavailable';

  @override
  String get hintDiffOriginal => 'Enter original text...';

  @override
  String get hintDiffModified => 'Enter modified text...';

  @override
  String get hintTextToHash => 'Enter text to hash...';

  @override
  String get hintQrInput => 'Enter text or URL to encode...';

  @override
  String get hintHexColor => '#000000';

  @override
  String get errorInvalidDateTime => 'Unable to parse the date/time input.';

  @override
  String get errorInvalidInput => 'Invalid input';

  @override
  String get errorCannotDecode => 'Cannot decode input';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get feedbackNothingToCopy => 'Nothing to copy.';

  @override
  String get feedbackNothingToPaste => 'Clipboard is empty.';

  @override
  String toolStatusCharacters(int count) {
    return '$count chars';
  }

  @override
  String toolStatusLines(int count) {
    return '$count lines';
  }

  @override
  String get jsonExplorerInputTitle => 'Start with JSON';

  @override
  String get jsonExplorerInputDescription => 'Paste a JSON document, open a local JSON file, or load the sample to begin exploring.';

  @override
  String get jsonExplorerOpenFile => 'Open file';

  @override
  String get jsonExplorerChangeJson => 'Change JSON';

  @override
  String get jsonExplorerBrowse => 'Browse';

  @override
  String get jsonExplorerDetails => 'Details';

  @override
  String get jsonExplorerParse => 'Parse';

  @override
  String get jsonExplorerSample => 'Sample';

  @override
  String get jsonExplorerLoadingFile => 'Loading file...';

  @override
  String get jsonExplorerParsing => 'Parsing JSON...';

  @override
  String get jsonExplorerParsed => 'JSON parsed';

  @override
  String jsonExplorerStats(int nodes, int objects, int arrays, int depth) {
    return '$nodes nodes · $objects objects · $arrays arrays · depth $depth';
  }

  @override
  String get jsonExplorerSearchHint => 'Search key, path, or value...';

  @override
  String get jsonExplorerCopyPath => 'Copy path';

  @override
  String get jsonExplorerCopyValue => 'Copy value';

  @override
  String get jsonExplorerCopyFormatted => 'Copy formatted';

  @override
  String get jsonExplorerShowFormatted => 'Show formatted value';

  @override
  String get jsonExplorerFormattedDeferred => 'Formatted output is deferred for large values. Use Show formatted value or Copy formatted when you need the full JSON.';

  @override
  String get jsonExplorerRawValue => 'Raw value';

  @override
  String get jsonExplorerUtcTime => 'UTC time';

  @override
  String get jsonExplorerLocalTime => 'Local time';

  @override
  String get jsonExplorerBreadcrumbParsed => 'parsed';

  @override
  String get jsonExplorerExpandStringJson => 'Expand JSON string';

  @override
  String get jsonExplorerOpenUrl => 'Open URL';

  @override
  String get jsonExplorerPreviewImage => 'Preview image';

  @override
  String get jsonExplorerImageLoadFailed => 'Image preview failed.';

  @override
  String get jsonExplorerLargeInputNotice => 'Large input detected. Parsing may take a few seconds.';

  @override
  String get jsonExplorerEmptyFile => 'The selected file is empty.';

  @override
  String jsonExplorerLoadedFile(String name, String size) {
    return 'Loaded $name ($size)';
  }

  @override
  String jsonExplorerFileReadError(Object error) {
    return 'Could not read file: $error';
  }

  @override
  String get jsonExplorerLargeStringJsonTitle => 'Large JSON string';

  @override
  String get jsonExplorerLargeStringJsonMessage => 'This string is over 1 MB. Expanding it may take a few seconds.';

  @override
  String get jsonExplorerParsedStringColumn => 'Parsed string';

  @override
  String jsonExplorerResultsLimited(int count) {
    return 'Showing first $count results.';
  }

  @override
  String get jsonExplorerCannotOpenUrl => 'Could not open URL.';
}
