import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BitKit'**
  String get appName;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Developer Tools'**
  String get homeTitle;

  /// No description provided for @homeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search tools...'**
  String get homeSearch;

  /// No description provided for @homeSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Showing results for \"{query}\"'**
  String homeSearchResults(String query);

  /// No description provided for @homeCollapseCategories.
  ///
  /// In en, this message translates to:
  /// **'Collapse categories'**
  String get homeCollapseCategories;

  /// No description provided for @homeExpandCategories.
  ///
  /// In en, this message translates to:
  /// **'Expand categories'**
  String get homeExpandCategories;

  /// No description provided for @homeNoToolsFound.
  ///
  /// In en, this message translates to:
  /// **'No matching tools in this category'**
  String get homeNoToolsFound;

  /// No description provided for @homeNoToolsFoundDescription.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword, or clear the search to browse the full toolbox again.'**
  String get homeNoToolsFoundDescription;

  /// No description provided for @homeToolCount.
  ///
  /// In en, this message translates to:
  /// **'{count} tools'**
  String homeToolCount(int count);

  /// No description provided for @homeAllTools.
  ///
  /// In en, this message translates to:
  /// **'All tools'**
  String get homeAllTools;

  /// No description provided for @categoryConverters.
  ///
  /// In en, this message translates to:
  /// **'Converters'**
  String get categoryConverters;

  /// No description provided for @categoryEncoders.
  ///
  /// In en, this message translates to:
  /// **'Encoders / Decoders'**
  String get categoryEncoders;

  /// No description provided for @categoryFormatters.
  ///
  /// In en, this message translates to:
  /// **'Formatters'**
  String get categoryFormatters;

  /// No description provided for @categoryGenerators.
  ///
  /// In en, this message translates to:
  /// **'Generators'**
  String get categoryGenerators;

  /// No description provided for @categoryTesters.
  ///
  /// In en, this message translates to:
  /// **'Testers'**
  String get categoryTesters;

  /// No description provided for @categoryText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get categoryText;

  /// No description provided for @categoryColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get categoryColor;

  /// No description provided for @toolJsonYaml.
  ///
  /// In en, this message translates to:
  /// **'JSON ↔ YAML'**
  String get toolJsonYaml;

  /// No description provided for @toolJsonYamlDesc.
  ///
  /// In en, this message translates to:
  /// **'Convert structured data between JSON and YAML.'**
  String get toolJsonYamlDesc;

  /// No description provided for @toolCodeExtractor.
  ///
  /// In en, this message translates to:
  /// **'Code String Extractor'**
  String get toolCodeExtractor;

  /// No description provided for @toolCodeExtractorDesc.
  ///
  /// In en, this message translates to:
  /// **'Extract JSON, SQL, or text from escaped code strings.'**
  String get toolCodeExtractorDesc;

  /// No description provided for @toolCodeStringBuilder.
  ///
  /// In en, this message translates to:
  /// **'Code String Builder'**
  String get toolCodeStringBuilder;

  /// No description provided for @toolCodeStringBuilderDesc.
  ///
  /// In en, this message translates to:
  /// **'Turn multiline text into language-specific string code.'**
  String get toolCodeStringBuilderDesc;

  /// No description provided for @toolDateTime.
  ///
  /// In en, this message translates to:
  /// **'Date / Time'**
  String get toolDateTime;

  /// No description provided for @toolDateTimeDesc.
  ///
  /// In en, this message translates to:
  /// **'Parse timestamps and inspect common date formats.'**
  String get toolDateTimeDesc;

  /// No description provided for @toolNumberBase.
  ///
  /// In en, this message translates to:
  /// **'Number Base'**
  String get toolNumberBase;

  /// No description provided for @toolNumberBaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Convert values across decimal, hex, octal, and binary.'**
  String get toolNumberBaseDesc;

  /// No description provided for @toolHtmlEncoder.
  ///
  /// In en, this message translates to:
  /// **'HTML Encode / Decode'**
  String get toolHtmlEncoder;

  /// No description provided for @toolHtmlEncoderDesc.
  ///
  /// In en, this message translates to:
  /// **'Escape or unescape HTML entities.'**
  String get toolHtmlEncoderDesc;

  /// No description provided for @toolUrlEncoder.
  ///
  /// In en, this message translates to:
  /// **'URL Encode / Decode'**
  String get toolUrlEncoder;

  /// No description provided for @toolUrlEncoderDesc.
  ///
  /// In en, this message translates to:
  /// **'Encode or decode URL-safe text.'**
  String get toolUrlEncoderDesc;

  /// No description provided for @toolBase64Encoder.
  ///
  /// In en, this message translates to:
  /// **'Base64 Encode / Decode'**
  String get toolBase64Encoder;

  /// No description provided for @toolBase64EncoderDesc.
  ///
  /// In en, this message translates to:
  /// **'Transform text to and from Base64.'**
  String get toolBase64EncoderDesc;

  /// No description provided for @toolBinaryBase64.
  ///
  /// In en, this message translates to:
  /// **'Binary Base64 / Data URL'**
  String get toolBinaryBase64;

  /// No description provided for @toolBinaryBase64Desc.
  ///
  /// In en, this message translates to:
  /// **'Preview image Data URLs and convert files to Base64.'**
  String get toolBinaryBase64Desc;

  /// No description provided for @toolJwtDecoder.
  ///
  /// In en, this message translates to:
  /// **'JWT Decoder'**
  String get toolJwtDecoder;

  /// No description provided for @toolJwtDecoderDesc.
  ///
  /// In en, this message translates to:
  /// **'Inspect token header, payload, and expiry state.'**
  String get toolJwtDecoderDesc;

  /// No description provided for @toolQrCode.
  ///
  /// In en, this message translates to:
  /// **'QR Code Generator'**
  String get toolQrCode;

  /// No description provided for @toolQrCodeDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate QR codes from text or links.'**
  String get toolQrCodeDesc;

  /// No description provided for @toolJsonFormatter.
  ///
  /// In en, this message translates to:
  /// **'JSON Formatter'**
  String get toolJsonFormatter;

  /// No description provided for @toolJsonFormatterDesc.
  ///
  /// In en, this message translates to:
  /// **'Pretty-print or minify JSON payloads.'**
  String get toolJsonFormatterDesc;

  /// No description provided for @toolJsonExplorer.
  ///
  /// In en, this message translates to:
  /// **'JSON Explorer'**
  String get toolJsonExplorer;

  /// No description provided for @toolJsonExplorerDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse JSON with Finder-style columns, search, JSONPath, and rich value insights.'**
  String get toolJsonExplorerDesc;

  /// No description provided for @toolSqlFormatter.
  ///
  /// In en, this message translates to:
  /// **'SQL Formatter'**
  String get toolSqlFormatter;

  /// No description provided for @toolSqlFormatterDesc.
  ///
  /// In en, this message translates to:
  /// **'Format raw SQL into a more readable layout.'**
  String get toolSqlFormatterDesc;

  /// No description provided for @toolXmlFormatter.
  ///
  /// In en, this message translates to:
  /// **'XML Formatter'**
  String get toolXmlFormatter;

  /// No description provided for @toolXmlFormatterDesc.
  ///
  /// In en, this message translates to:
  /// **'Pretty-print or compact XML documents.'**
  String get toolXmlFormatterDesc;

  /// No description provided for @toolHashGenerator.
  ///
  /// In en, this message translates to:
  /// **'Hash Generator'**
  String get toolHashGenerator;

  /// No description provided for @toolHashGeneratorDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate common hashes from plain text input.'**
  String get toolHashGeneratorDesc;

  /// No description provided for @toolLoremIpsum.
  ///
  /// In en, this message translates to:
  /// **'Lorem Ipsum'**
  String get toolLoremIpsum;

  /// No description provided for @toolLoremIpsumDesc.
  ///
  /// In en, this message translates to:
  /// **'Generate placeholder paragraphs for mock content.'**
  String get toolLoremIpsumDesc;

  /// No description provided for @toolPasswordGenerator.
  ///
  /// In en, this message translates to:
  /// **'Password Generator'**
  String get toolPasswordGenerator;

  /// No description provided for @toolPasswordGeneratorDesc.
  ///
  /// In en, this message translates to:
  /// **'Create strong passwords with adjustable rules.'**
  String get toolPasswordGeneratorDesc;

  /// No description provided for @toolRegexTester.
  ///
  /// In en, this message translates to:
  /// **'Regex Tester'**
  String get toolRegexTester;

  /// No description provided for @toolRegexTesterDesc.
  ///
  /// In en, this message translates to:
  /// **'Test regular expressions against sample text.'**
  String get toolRegexTesterDesc;

  /// No description provided for @toolJsonPath.
  ///
  /// In en, this message translates to:
  /// **'JSON Path'**
  String get toolJsonPath;

  /// No description provided for @toolJsonPathDesc.
  ///
  /// In en, this message translates to:
  /// **'Query JSON documents with JSONPath expressions.'**
  String get toolJsonPathDesc;

  /// No description provided for @toolMarkdownPreview.
  ///
  /// In en, this message translates to:
  /// **'Markdown Preview'**
  String get toolMarkdownPreview;

  /// No description provided for @toolMarkdownPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Write Markdown and preview the rendered result.'**
  String get toolMarkdownPreviewDesc;

  /// No description provided for @toolSvgPreview.
  ///
  /// In en, this message translates to:
  /// **'SVG Preview'**
  String get toolSvgPreview;

  /// No description provided for @toolSvgPreviewDesc.
  ///
  /// In en, this message translates to:
  /// **'Preview SVG source and convert SVG Data URLs.'**
  String get toolSvgPreviewDesc;

  /// No description provided for @toolDiffViewer.
  ///
  /// In en, this message translates to:
  /// **'Text Diff'**
  String get toolDiffViewer;

  /// No description provided for @toolDiffViewerDesc.
  ///
  /// In en, this message translates to:
  /// **'Compare two text blocks and inspect changes.'**
  String get toolDiffViewerDesc;

  /// No description provided for @toolCaseConverter.
  ///
  /// In en, this message translates to:
  /// **'Case Converter'**
  String get toolCaseConverter;

  /// No description provided for @toolCaseConverterDesc.
  ///
  /// In en, this message translates to:
  /// **'Switch text between common naming conventions.'**
  String get toolCaseConverterDesc;

  /// No description provided for @toolTextCounter.
  ///
  /// In en, this message translates to:
  /// **'Text Counter'**
  String get toolTextCounter;

  /// No description provided for @toolTextCounterDesc.
  ///
  /// In en, this message translates to:
  /// **'Count characters, words, lines, and reading time.'**
  String get toolTextCounterDesc;

  /// No description provided for @toolColorPicker.
  ///
  /// In en, this message translates to:
  /// **'Color Picker'**
  String get toolColorPicker;

  /// No description provided for @toolColorPickerDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick a color and inspect multiple color values.'**
  String get toolColorPickerDesc;

  /// No description provided for @toolMaterialPalette.
  ///
  /// In en, this message translates to:
  /// **'Material Palette'**
  String get toolMaterialPalette;

  /// No description provided for @toolMaterialPaletteDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse Material color swatches and copy values.'**
  String get toolMaterialPaletteDesc;

  /// No description provided for @homeBrowseAll.
  ///
  /// In en, this message translates to:
  /// **'Browse all tools'**
  String get homeBrowseAll;

  /// No description provided for @homeClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get homeClearSearch;

  /// No description provided for @homeOpenTool.
  ///
  /// In en, this message translates to:
  /// **'Open tool'**
  String get homeOpenTool;

  /// No description provided for @homeFiltered.
  ///
  /// In en, this message translates to:
  /// **'Filtered'**
  String get homeFiltered;

  /// No description provided for @homeSidebarTitle.
  ///
  /// In en, this message translates to:
  /// **'Toolbox'**
  String get homeSidebarTitle;

  /// No description provided for @homeSidebarSubtitle.
  ///
  /// In en, this message translates to:
  /// **'27 tools across 7 categories'**
  String get homeSidebarSubtitle;

  /// No description provided for @homeRecentTools.
  ///
  /// In en, this message translates to:
  /// **'Recent tools'**
  String get homeRecentTools;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get actionPaste;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionSwap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get actionSwap;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionEncode.
  ///
  /// In en, this message translates to:
  /// **'Encode'**
  String get actionEncode;

  /// No description provided for @actionDecode.
  ///
  /// In en, this message translates to:
  /// **'Decode'**
  String get actionDecode;

  /// No description provided for @actionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// No description provided for @actionFormat.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get actionFormat;

  /// No description provided for @actionMinify.
  ///
  /// In en, this message translates to:
  /// **'Minify'**
  String get actionMinify;

  /// No description provided for @actionGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate'**
  String get actionGenerate;

  /// No description provided for @inputLabel.
  ///
  /// In en, this message translates to:
  /// **'Input'**
  String get inputLabel;

  /// No description provided for @outputLabel.
  ///
  /// In en, this message translates to:
  /// **'Output'**
  String get outputLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how BitKit follows light and dark appearance.'**
  String get settingsThemeDescription;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the system language or force a specific interface language.'**
  String get settingsLanguageDescription;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @settingsLanguageChinese.
  ///
  /// In en, this message translates to:
  /// **'Chinese'**
  String get settingsLanguageChinese;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsAboutDescription.
  ///
  /// In en, this message translates to:
  /// **'BitKit is a local-first toolbox for common developer tasks.'**
  String get settingsAboutDescription;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version 1.0.0'**
  String get settingsVersion;

  /// No description provided for @settingsCoverage.
  ///
  /// In en, this message translates to:
  /// **'27 tools · 7 categories · 2 languages'**
  String get settingsCoverage;

  /// No description provided for @settingsCurrentTheme.
  ///
  /// In en, this message translates to:
  /// **'Current theme: {value}'**
  String settingsCurrentTheme(String value);

  /// No description provided for @settingsCurrentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Current language: {value}'**
  String settingsCurrentLanguage(String value);

  /// No description provided for @toolEmptyOutput.
  ///
  /// In en, this message translates to:
  /// **'Output will appear here.'**
  String get toolEmptyOutput;

  /// No description provided for @settingsClipboard.
  ///
  /// In en, this message translates to:
  /// **'Clipboard'**
  String get settingsClipboard;

  /// No description provided for @settingsClipboardDescription.
  ///
  /// In en, this message translates to:
  /// **'When BitKit returns to the foreground, it can inspect clipboard text and route you to a matching tool.'**
  String get settingsClipboardDescription;

  /// No description provided for @settingsClipboardEnabled.
  ///
  /// In en, this message translates to:
  /// **'Clipboard suggestions enabled'**
  String get settingsClipboardEnabled;

  /// No description provided for @settingsClipboardDisabled.
  ///
  /// In en, this message translates to:
  /// **'Clipboard suggestions disabled'**
  String get settingsClipboardDisabled;

  /// No description provided for @settingsClipboardBehavior.
  ///
  /// In en, this message translates to:
  /// **'Only high-confidence content opens directly. Ambiguous content stays on the home page as a recommendation.'**
  String get settingsClipboardBehavior;

  /// No description provided for @clipboardSuggestionTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended from clipboard'**
  String get clipboardSuggestionTitle;

  /// No description provided for @clipboardDismissSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Dismiss recommendation'**
  String get clipboardDismissSuggestion;

  /// No description provided for @clipboardOpenRecommendedTool.
  ///
  /// In en, this message translates to:
  /// **'Open recommended tool'**
  String get clipboardOpenRecommendedTool;

  /// No description provided for @clipboardDetectedJwt.
  ///
  /// In en, this message translates to:
  /// **'Detected a JWT token'**
  String get clipboardDetectedJwt;

  /// No description provided for @clipboardDetectedBase64.
  ///
  /// In en, this message translates to:
  /// **'Detected Base64 content'**
  String get clipboardDetectedBase64;

  /// No description provided for @clipboardDetectedBinaryBase64.
  ///
  /// In en, this message translates to:
  /// **'Detected binary Base64 content'**
  String get clipboardDetectedBinaryBase64;

  /// No description provided for @clipboardDetectedColor.
  ///
  /// In en, this message translates to:
  /// **'Detected a HEX color value'**
  String get clipboardDetectedColor;

  /// No description provided for @clipboardDetectedDateTime.
  ///
  /// In en, this message translates to:
  /// **'Detected a timestamp or date string'**
  String get clipboardDetectedDateTime;

  /// No description provided for @clipboardDetectedJson.
  ///
  /// In en, this message translates to:
  /// **'Detected JSON content'**
  String get clipboardDetectedJson;

  /// No description provided for @clipboardDetectedYaml.
  ///
  /// In en, this message translates to:
  /// **'Detected YAML content'**
  String get clipboardDetectedYaml;

  /// No description provided for @clipboardDetectedXml.
  ///
  /// In en, this message translates to:
  /// **'Detected XML content'**
  String get clipboardDetectedXml;

  /// No description provided for @clipboardDetectedSvg.
  ///
  /// In en, this message translates to:
  /// **'Detected SVG image content'**
  String get clipboardDetectedSvg;

  /// No description provided for @clipboardDetectedSql.
  ///
  /// In en, this message translates to:
  /// **'Detected SQL content'**
  String get clipboardDetectedSql;

  /// No description provided for @clipboardDetectedMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Detected Markdown content'**
  String get clipboardDetectedMarkdown;

  /// No description provided for @clipboardDetectedUrl.
  ///
  /// In en, this message translates to:
  /// **'Detected a URL'**
  String get clipboardDetectedUrl;

  /// No description provided for @clipboardDetectedCodeString.
  ///
  /// In en, this message translates to:
  /// **'Detected an escaped or concatenated code string'**
  String get clipboardDetectedCodeString;

  /// No description provided for @clipboardDetectedMultilineText.
  ///
  /// In en, this message translates to:
  /// **'Detected multiline text'**
  String get clipboardDetectedMultilineText;

  /// No description provided for @extractorSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Code String Input'**
  String get extractorSourceLabel;

  /// No description provided for @extractorSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Paste code strings, escaped JSON, or SQL snippets here...'**
  String get extractorSourceHint;

  /// No description provided for @extractorOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'Extracted Output'**
  String get extractorOutputLabel;

  /// No description provided for @extractorOutputPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Extracted text will appear here.'**
  String get extractorOutputPlaceholder;

  /// No description provided for @extractorDetectedKind.
  ///
  /// In en, this message translates to:
  /// **'Detected Type'**
  String get extractorDetectedKind;

  /// No description provided for @extractorSegments.
  ///
  /// In en, this message translates to:
  /// **'Segments'**
  String get extractorSegments;

  /// No description provided for @extractorMode.
  ///
  /// In en, this message translates to:
  /// **'Extraction Mode'**
  String get extractorMode;

  /// No description provided for @extractorModeQuoted.
  ///
  /// In en, this message translates to:
  /// **'Quoted strings'**
  String get extractorModeQuoted;

  /// No description provided for @extractorModeRaw.
  ///
  /// In en, this message translates to:
  /// **'Raw text'**
  String get extractorModeRaw;

  /// No description provided for @extractorActionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Next Step'**
  String get extractorActionsTitle;

  /// No description provided for @extractorOpenJsonFormatter.
  ///
  /// In en, this message translates to:
  /// **'Open JSON Formatter'**
  String get extractorOpenJsonFormatter;

  /// No description provided for @extractorOpenSqlFormatter.
  ///
  /// In en, this message translates to:
  /// **'Open SQL Formatter'**
  String get extractorOpenSqlFormatter;

  /// No description provided for @extractorKindJson.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get extractorKindJson;

  /// No description provided for @extractorKindSql.
  ///
  /// In en, this message translates to:
  /// **'SQL'**
  String get extractorKindSql;

  /// No description provided for @extractorKindXml.
  ///
  /// In en, this message translates to:
  /// **'XML'**
  String get extractorKindXml;

  /// No description provided for @extractorKindText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get extractorKindText;

  /// No description provided for @extractorWarnings.
  ///
  /// In en, this message translates to:
  /// **'{count} warning(s)'**
  String extractorWarnings(int count);

  /// No description provided for @labelJson.
  ///
  /// In en, this message translates to:
  /// **'JSON'**
  String get labelJson;

  /// No description provided for @builderInput.
  ///
  /// In en, this message translates to:
  /// **'Multiline Text'**
  String get builderInput;

  /// No description provided for @builderInputHint.
  ///
  /// In en, this message translates to:
  /// **'Paste text to turn into code string literals...'**
  String get builderInputHint;

  /// No description provided for @builderOutput.
  ///
  /// In en, this message translates to:
  /// **'String Code'**
  String get builderOutput;

  /// No description provided for @builderLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get builderLanguage;

  /// No description provided for @builderCompatibility.
  ///
  /// In en, this message translates to:
  /// **'Compatibility'**
  String get builderCompatibility;

  /// No description provided for @builderCompatible.
  ///
  /// In en, this message translates to:
  /// **'Compatible'**
  String get builderCompatible;

  /// No description provided for @builderModern.
  ///
  /// In en, this message translates to:
  /// **'Modern'**
  String get builderModern;

  /// No description provided for @builderOutputStyle.
  ///
  /// In en, this message translates to:
  /// **'Output style'**
  String get builderOutputStyle;

  /// No description provided for @builderStyleLiteral.
  ///
  /// In en, this message translates to:
  /// **'Literal'**
  String get builderStyleLiteral;

  /// No description provided for @builderStyleConcatenated.
  ///
  /// In en, this message translates to:
  /// **'Concatenated'**
  String get builderStyleConcatenated;

  /// No description provided for @builderStyleSingleLine.
  ///
  /// In en, this message translates to:
  /// **'Single line'**
  String get builderStyleSingleLine;

  /// No description provided for @builderVariableName.
  ///
  /// In en, this message translates to:
  /// **'Variable name'**
  String get builderVariableName;

  /// No description provided for @builderIncludeAssignment.
  ///
  /// In en, this message translates to:
  /// **'Generate assignment'**
  String get builderIncludeAssignment;

  /// No description provided for @builderPreserveTextNewlines.
  ///
  /// In en, this message translates to:
  /// **'Preserve text newlines'**
  String get builderPreserveTextNewlines;

  /// No description provided for @builderKeepCodeLineBreaks.
  ///
  /// In en, this message translates to:
  /// **'Keep code line breaks'**
  String get builderKeepCodeLineBreaks;

  /// No description provided for @builderCompactMode.
  ///
  /// In en, this message translates to:
  /// **'Compact mode'**
  String get builderCompactMode;

  /// No description provided for @builderNormalizedInput.
  ///
  /// In en, this message translates to:
  /// **'Normalized input'**
  String get builderNormalizedInput;

  /// No description provided for @builderTrailingNewline.
  ///
  /// In en, this message translates to:
  /// **'Trailing newline'**
  String get builderTrailingNewline;

  /// No description provided for @builderModernFallback.
  ///
  /// In en, this message translates to:
  /// **'Modern syntax fell back'**
  String get builderModernFallback;

  /// No description provided for @builderYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get builderYes;

  /// No description provided for @builderNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get builderNo;

  /// No description provided for @labelJsonPath.
  ///
  /// In en, this message translates to:
  /// **'JSONPath'**
  String get labelJsonPath;

  /// No description provided for @labelYaml.
  ///
  /// In en, this message translates to:
  /// **'YAML'**
  String get labelYaml;

  /// No description provided for @labelBase64.
  ///
  /// In en, this message translates to:
  /// **'Base64'**
  String get labelBase64;

  /// No description provided for @labelHtmlEntities.
  ///
  /// In en, this message translates to:
  /// **'HTML Entities'**
  String get labelHtmlEntities;

  /// No description provided for @labelUrlEncoded.
  ///
  /// In en, this message translates to:
  /// **'URL Encoded'**
  String get labelUrlEncoded;

  /// No description provided for @hintPasteJson.
  ///
  /// In en, this message translates to:
  /// **'Paste JSON here...'**
  String get hintPasteJson;

  /// No description provided for @hintPasteYaml.
  ///
  /// In en, this message translates to:
  /// **'Paste YAML here...'**
  String get hintPasteYaml;

  /// No description provided for @hintPasteXml.
  ///
  /// In en, this message translates to:
  /// **'Paste XML here...'**
  String get hintPasteXml;

  /// No description provided for @hintPasteSql.
  ///
  /// In en, this message translates to:
  /// **'Paste SQL here...'**
  String get hintPasteSql;

  /// No description provided for @hintPasteJsonDocument.
  ///
  /// In en, this message translates to:
  /// **'Paste JSON document here...'**
  String get hintPasteJsonDocument;

  /// No description provided for @hintTextToEncode.
  ///
  /// In en, this message translates to:
  /// **'Text to encode...'**
  String get hintTextToEncode;

  /// No description provided for @hintBase64ToDecode.
  ///
  /// In en, this message translates to:
  /// **'Base64 to decode...'**
  String get hintBase64ToDecode;

  /// No description provided for @hintHtmlEntitiesToDecode.
  ///
  /// In en, this message translates to:
  /// **'HTML entities to decode...'**
  String get hintHtmlEntitiesToDecode;

  /// No description provided for @hintUrlEncodedToDecode.
  ///
  /// In en, this message translates to:
  /// **'URL encoded text to decode...'**
  String get hintUrlEncodedToDecode;

  /// No description provided for @hintPasteJwt.
  ///
  /// In en, this message translates to:
  /// **'Paste JWT token here...'**
  String get hintPasteJwt;

  /// No description provided for @hintJwtSecret.
  ///
  /// In en, this message translates to:
  /// **'Secret for HMAC signing...'**
  String get hintJwtSecret;

  /// No description provided for @hintRegexPattern.
  ///
  /// In en, this message translates to:
  /// **'Enter regex pattern (e.g. \\d+)...'**
  String get hintRegexPattern;

  /// No description provided for @hintRegexTestString.
  ///
  /// In en, this message translates to:
  /// **'Enter test string...'**
  String get hintRegexTestString;

  /// No description provided for @hintJsonPathExpression.
  ///
  /// In en, this message translates to:
  /// **'Enter JSONPath expression (e.g. \$.store.book[*].author)...'**
  String get hintJsonPathExpression;

  /// No description provided for @labelPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern'**
  String get labelPattern;

  /// No description provided for @labelTestString.
  ///
  /// In en, this message translates to:
  /// **'Test String'**
  String get labelTestString;

  /// No description provided for @labelMatchPreview.
  ///
  /// In en, this message translates to:
  /// **'Match Preview'**
  String get labelMatchPreview;

  /// No description provided for @labelGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get labelGroups;

  /// No description provided for @labelRegexCaseInsensitive.
  ///
  /// In en, this message translates to:
  /// **'Case-insensitive (i)'**
  String get labelRegexCaseInsensitive;

  /// No description provided for @labelRegexMultiline.
  ///
  /// In en, this message translates to:
  /// **'Multiline (m)'**
  String get labelRegexMultiline;

  /// No description provided for @labelRegexDotAll.
  ///
  /// In en, this message translates to:
  /// **'Dot-all (s)'**
  String get labelRegexDotAll;

  /// No description provided for @labelHeader.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get labelHeader;

  /// No description provided for @labelPayload.
  ///
  /// In en, this message translates to:
  /// **'Payload'**
  String get labelPayload;

  /// No description provided for @labelSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get labelSignature;

  /// No description provided for @labelExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get labelExpires;

  /// No description provided for @labelIssuedAt.
  ///
  /// In en, this message translates to:
  /// **'Issued At'**
  String get labelIssuedAt;

  /// No description provided for @labelNotBefore.
  ///
  /// In en, this message translates to:
  /// **'Not Before'**
  String get labelNotBefore;

  /// No description provided for @labelHexInput.
  ///
  /// In en, this message translates to:
  /// **'HEX Input'**
  String get labelHexInput;

  /// No description provided for @labelPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get labelPreview;

  /// No description provided for @labelColorValues.
  ///
  /// In en, this message translates to:
  /// **'Color Values'**
  String get labelColorValues;

  /// No description provided for @labelHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get labelHistory;

  /// No description provided for @labelCurrentTime.
  ///
  /// In en, this message translates to:
  /// **'Current Time'**
  String get labelCurrentTime;

  /// No description provided for @labelIso8601.
  ///
  /// In en, this message translates to:
  /// **'ISO 8601'**
  String get labelIso8601;

  /// No description provided for @labelDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get labelDate;

  /// No description provided for @labelTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get labelTime;

  /// No description provided for @labelDayOfWeek.
  ///
  /// In en, this message translates to:
  /// **'Day of Week'**
  String get labelDayOfWeek;

  /// No description provided for @labelRelative.
  ///
  /// In en, this message translates to:
  /// **'Relative'**
  String get labelRelative;

  /// No description provided for @labelTimestampMs.
  ///
  /// In en, this message translates to:
  /// **'Timestamp (ms)'**
  String get labelTimestampMs;

  /// No description provided for @labelTimestampSeconds.
  ///
  /// In en, this message translates to:
  /// **'Timestamp (s)'**
  String get labelTimestampSeconds;

  /// No description provided for @labelMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Markdown'**
  String get labelMarkdown;

  /// No description provided for @labelConversions.
  ///
  /// In en, this message translates to:
  /// **'Conversions'**
  String get labelConversions;

  /// No description provided for @labelStatistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get labelStatistics;

  /// No description provided for @labelCharacters.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get labelCharacters;

  /// No description provided for @labelNoSpaces.
  ///
  /// In en, this message translates to:
  /// **'No Spaces'**
  String get labelNoSpaces;

  /// No description provided for @labelWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get labelWords;

  /// No description provided for @labelLines.
  ///
  /// In en, this message translates to:
  /// **'Lines'**
  String get labelLines;

  /// No description provided for @labelSentences.
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get labelSentences;

  /// No description provided for @labelParagraphs.
  ///
  /// In en, this message translates to:
  /// **'Paragraphs'**
  String get labelParagraphs;

  /// No description provided for @labelReadingTime.
  ///
  /// In en, this message translates to:
  /// **'Reading Time'**
  String get labelReadingTime;

  /// No description provided for @labelDiff.
  ///
  /// In en, this message translates to:
  /// **'Diff'**
  String get labelDiff;

  /// No description provided for @labelUnified.
  ///
  /// In en, this message translates to:
  /// **'Unified'**
  String get labelUnified;

  /// No description provided for @labelSideBySide.
  ///
  /// In en, this message translates to:
  /// **'Side-by-side'**
  String get labelSideBySide;

  /// No description provided for @labelTextA.
  ///
  /// In en, this message translates to:
  /// **'Text A'**
  String get labelTextA;

  /// No description provided for @labelTextB.
  ///
  /// In en, this message translates to:
  /// **'Text B'**
  String get labelTextB;

  /// No description provided for @labelAddition.
  ///
  /// In en, this message translates to:
  /// **'Addition'**
  String get labelAddition;

  /// No description provided for @labelDeletion.
  ///
  /// In en, this message translates to:
  /// **'Deletion'**
  String get labelDeletion;

  /// No description provided for @labelOptions.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get labelOptions;

  /// No description provided for @labelAdvancedOptions.
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get labelAdvancedOptions;

  /// No description provided for @labelAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Algorithm'**
  String get labelAlgorithm;

  /// No description provided for @labelSecret.
  ///
  /// In en, this message translates to:
  /// **'Secret'**
  String get labelSecret;

  /// No description provided for @labelIndent.
  ///
  /// In en, this message translates to:
  /// **'Indent'**
  String get labelIndent;

  /// No description provided for @labelSortKeys.
  ///
  /// In en, this message translates to:
  /// **'Sort keys'**
  String get labelSortKeys;

  /// No description provided for @labelBase64Padding.
  ///
  /// In en, this message translates to:
  /// **'Include Base64 padding'**
  String get labelBase64Padding;

  /// No description provided for @binaryBase64OpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get binaryBase64OpenFile;

  /// No description provided for @binaryBase64Input.
  ///
  /// In en, this message translates to:
  /// **'Data URL or Base64'**
  String get binaryBase64Input;

  /// No description provided for @binaryBase64InputHint.
  ///
  /// In en, this message translates to:
  /// **'Paste data:image/png;base64,... or image Base64...'**
  String get binaryBase64InputHint;

  /// No description provided for @binaryBase64Details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get binaryBase64Details;

  /// No description provided for @binaryBase64DataUrl.
  ///
  /// In en, this message translates to:
  /// **'Data URL'**
  String get binaryBase64DataUrl;

  /// No description provided for @binaryBase64MimeType.
  ///
  /// In en, this message translates to:
  /// **'MIME type'**
  String get binaryBase64MimeType;

  /// No description provided for @binaryBase64Size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get binaryBase64Size;

  /// No description provided for @binaryBase64PreviewAvailable.
  ///
  /// In en, this message translates to:
  /// **'Image preview available'**
  String get binaryBase64PreviewAvailable;

  /// No description provided for @binaryBase64PreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get binaryBase64PreviewUnavailable;

  /// No description provided for @binaryBase64ShareDecodedFile.
  ///
  /// In en, this message translates to:
  /// **'Share decoded file'**
  String get binaryBase64ShareDecodedFile;

  /// No description provided for @labelLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get labelLength;

  /// No description provided for @labelUppercase.
  ///
  /// In en, this message translates to:
  /// **'Uppercase (A-Z)'**
  String get labelUppercase;

  /// No description provided for @labelLowercase.
  ///
  /// In en, this message translates to:
  /// **'Lowercase (a-z)'**
  String get labelLowercase;

  /// No description provided for @labelDigits.
  ///
  /// In en, this message translates to:
  /// **'Digits (0-9)'**
  String get labelDigits;

  /// No description provided for @labelSpecialCharacters.
  ///
  /// In en, this message translates to:
  /// **'Special characters'**
  String get labelSpecialCharacters;

  /// No description provided for @labelErrorCorrection.
  ///
  /// In en, this message translates to:
  /// **'Error Correction'**
  String get labelErrorCorrection;

  /// No description provided for @labelParagraphCount.
  ///
  /// In en, this message translates to:
  /// **'Paragraphs'**
  String get labelParagraphCount;

  /// No description provided for @labelSentencesPerParagraph.
  ///
  /// In en, this message translates to:
  /// **'Sentences per paragraph'**
  String get labelSentencesPerParagraph;

  /// No description provided for @labelDecimal.
  ///
  /// In en, this message translates to:
  /// **'DEC'**
  String get labelDecimal;

  /// No description provided for @labelHex.
  ///
  /// In en, this message translates to:
  /// **'HEX'**
  String get labelHex;

  /// No description provided for @labelOctal.
  ///
  /// In en, this message translates to:
  /// **'OCT'**
  String get labelOctal;

  /// No description provided for @labelBinary.
  ///
  /// In en, this message translates to:
  /// **'BIN'**
  String get labelBinary;

  /// No description provided for @strengthWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak'**
  String get strengthWeak;

  /// No description provided for @strengthMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get strengthMedium;

  /// No description provided for @strengthStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get strengthStrong;

  /// No description provided for @strengthVeryStrong.
  ///
  /// In en, this message translates to:
  /// **'Very Strong'**
  String get strengthVeryStrong;

  /// No description provided for @actionSaveToHistory.
  ///
  /// In en, this message translates to:
  /// **'Save to History'**
  String get actionSaveToHistory;

  /// No description provided for @statusTokenExpired.
  ///
  /// In en, this message translates to:
  /// **'Token Expired'**
  String get statusTokenExpired;

  /// No description provided for @statusTokenValid.
  ///
  /// In en, this message translates to:
  /// **'Token Valid'**
  String get statusTokenValid;

  /// No description provided for @messageNoMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found.'**
  String get messageNoMatchesFound;

  /// No description provided for @messageRegexPreviewPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Test string will appear here...'**
  String get messageRegexPreviewPlaceholder;

  /// No description provided for @messagePreviewWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Preview will appear here...'**
  String get messagePreviewWillAppear;

  /// No description provided for @messageStartWithClassicLorem.
  ///
  /// In en, this message translates to:
  /// **'Start with \"Lorem ipsum dolor sit amet...\"'**
  String get messageStartWithClassicLorem;

  /// No description provided for @messageEnterTextToGenerateQr.
  ///
  /// In en, this message translates to:
  /// **'Enter text to generate QR code'**
  String get messageEnterTextToGenerateQr;

  /// No description provided for @messageJwtDecodeNotVerify.
  ///
  /// In en, this message translates to:
  /// **'JWT decoding only parses token contents. It does not verify signatures unless you create a signed token with a secret.'**
  String get messageJwtDecodeNotVerify;

  /// No description provided for @errorInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSON: {error}'**
  String errorInvalidJson(Object error);

  /// No description provided for @errorInvalidJsonPath.
  ///
  /// In en, this message translates to:
  /// **'Invalid JSONPath: {error}'**
  String errorInvalidJsonPath(Object error);

  /// No description provided for @errorInvalidJwt.
  ///
  /// In en, this message translates to:
  /// **'Invalid JWT: must have 3 parts separated by dots'**
  String get errorInvalidJwt;

  /// No description provided for @resultCount.
  ///
  /// In en, this message translates to:
  /// **'{count} results'**
  String resultCount(int count);

  /// No description provided for @matchCount.
  ///
  /// In en, this message translates to:
  /// **'{count} matches found'**
  String matchCount(int count);

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'History (last {count})'**
  String historyCount(int count);

  /// No description provided for @readingTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String readingTimeMinutes(int count);

  /// No description provided for @readingTimeLessThanMinute.
  ///
  /// In en, this message translates to:
  /// **'< 1 min'**
  String get readingTimeLessThanMinute;

  /// No description provided for @relativeAgo.
  ///
  /// In en, this message translates to:
  /// **'ago'**
  String get relativeAgo;

  /// No description provided for @relativeFromNow.
  ///
  /// In en, this message translates to:
  /// **'from now'**
  String get relativeFromNow;

  /// No description provided for @relativeSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count}s {suffix}'**
  String relativeSeconds(int count, String suffix);

  /// No description provided for @relativeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count}m {suffix}'**
  String relativeMinutes(int count, String suffix);

  /// No description provided for @relativeHours.
  ///
  /// In en, this message translates to:
  /// **'{count}h {suffix}'**
  String relativeHours(int count, String suffix);

  /// No description provided for @relativeDays.
  ///
  /// In en, this message translates to:
  /// **'{count}d {suffix}'**
  String relativeDays(int count, String suffix);

  /// No description provided for @relativeMonths.
  ///
  /// In en, this message translates to:
  /// **'{count}mo {suffix}'**
  String relativeMonths(int count, String suffix);

  /// No description provided for @relativeYears.
  ///
  /// In en, this message translates to:
  /// **'{count}y {suffix}'**
  String relativeYears(int count, String suffix);

  /// No description provided for @labelSizePx.
  ///
  /// In en, this message translates to:
  /// **'Size: {size}px'**
  String labelSizePx(int size);

  /// No description provided for @hintDateTimeInput.
  ///
  /// In en, this message translates to:
  /// **'Timestamp or date string (e.g. 1714000000, 2024-01-01T00:00:00Z)...'**
  String get hintDateTimeInput;

  /// No description provided for @hintTextToConvert.
  ///
  /// In en, this message translates to:
  /// **'Enter text to convert...'**
  String get hintTextToConvert;

  /// No description provided for @hintTypeOrPasteText.
  ///
  /// In en, this message translates to:
  /// **'Type or paste text here...'**
  String get hintTypeOrPasteText;

  /// No description provided for @hintTypeMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Type Markdown here...'**
  String get hintTypeMarkdown;

  /// No description provided for @svgPreviewOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open SVG file'**
  String get svgPreviewOpenFile;

  /// No description provided for @svgPreviewInput.
  ///
  /// In en, this message translates to:
  /// **'SVG Source or Data URL'**
  String get svgPreviewInput;

  /// No description provided for @svgPreviewInputHint.
  ///
  /// In en, this message translates to:
  /// **'Paste <svg ...> or data:image/svg+xml,...'**
  String get svgPreviewInputHint;

  /// No description provided for @svgPreviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get svgPreviewDetails;

  /// No description provided for @svgPreviewSource.
  ///
  /// In en, this message translates to:
  /// **'SVG Source'**
  String get svgPreviewSource;

  /// No description provided for @svgPreviewDataUrl.
  ///
  /// In en, this message translates to:
  /// **'SVG Data URL'**
  String get svgPreviewDataUrl;

  /// No description provided for @svgPreviewSourceKind.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get svgPreviewSourceKind;

  /// No description provided for @svgPreviewSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get svgPreviewSize;

  /// No description provided for @svgPreviewSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get svgPreviewSecurity;

  /// No description provided for @svgPreviewSafeStatic.
  ///
  /// In en, this message translates to:
  /// **'Static SVG accepted'**
  String get svgPreviewSafeStatic;

  /// No description provided for @svgPreviewKindSource.
  ///
  /// In en, this message translates to:
  /// **'SVG source'**
  String get svgPreviewKindSource;

  /// No description provided for @svgPreviewKindDataUrl.
  ///
  /// In en, this message translates to:
  /// **'UTF-8 Data URL'**
  String get svgPreviewKindDataUrl;

  /// No description provided for @svgPreviewKindBase64DataUrl.
  ///
  /// In en, this message translates to:
  /// **'Base64 Data URL'**
  String get svgPreviewKindBase64DataUrl;

  /// No description provided for @svgPreviewPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Preview unavailable'**
  String get svgPreviewPreviewUnavailable;

  /// No description provided for @hintDiffOriginal.
  ///
  /// In en, this message translates to:
  /// **'Enter original text...'**
  String get hintDiffOriginal;

  /// No description provided for @hintDiffModified.
  ///
  /// In en, this message translates to:
  /// **'Enter modified text...'**
  String get hintDiffModified;

  /// No description provided for @hintTextToHash.
  ///
  /// In en, this message translates to:
  /// **'Enter text to hash...'**
  String get hintTextToHash;

  /// No description provided for @hintQrInput.
  ///
  /// In en, this message translates to:
  /// **'Enter text or URL to encode...'**
  String get hintQrInput;

  /// No description provided for @hintHexColor.
  ///
  /// In en, this message translates to:
  /// **'#000000'**
  String get hintHexColor;

  /// No description provided for @errorInvalidDateTime.
  ///
  /// In en, this message translates to:
  /// **'Unable to parse the date/time input.'**
  String get errorInvalidDateTime;

  /// No description provided for @errorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid input'**
  String get errorInvalidInput;

  /// No description provided for @errorCannotDecode.
  ///
  /// In en, this message translates to:
  /// **'Cannot decode input'**
  String get errorCannotDecode;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @feedbackNothingToCopy.
  ///
  /// In en, this message translates to:
  /// **'Nothing to copy.'**
  String get feedbackNothingToCopy;

  /// No description provided for @feedbackNothingToPaste.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty.'**
  String get feedbackNothingToPaste;

  /// No description provided for @toolStatusCharacters.
  ///
  /// In en, this message translates to:
  /// **'{count} chars'**
  String toolStatusCharacters(int count);

  /// No description provided for @toolStatusLines.
  ///
  /// In en, this message translates to:
  /// **'{count} lines'**
  String toolStatusLines(int count);

  /// No description provided for @jsonExplorerInputTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with JSON'**
  String get jsonExplorerInputTitle;

  /// No description provided for @jsonExplorerInputDescription.
  ///
  /// In en, this message translates to:
  /// **'Paste a JSON document, open a local JSON file, or load the sample to begin exploring.'**
  String get jsonExplorerInputDescription;

  /// No description provided for @jsonExplorerOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get jsonExplorerOpenFile;

  /// No description provided for @jsonExplorerChangeJson.
  ///
  /// In en, this message translates to:
  /// **'Change JSON'**
  String get jsonExplorerChangeJson;

  /// No description provided for @jsonExplorerBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse'**
  String get jsonExplorerBrowse;

  /// No description provided for @jsonExplorerDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get jsonExplorerDetails;

  /// No description provided for @jsonExplorerParse.
  ///
  /// In en, this message translates to:
  /// **'Parse'**
  String get jsonExplorerParse;

  /// No description provided for @jsonExplorerSample.
  ///
  /// In en, this message translates to:
  /// **'Sample'**
  String get jsonExplorerSample;

  /// No description provided for @jsonExplorerLoadingFile.
  ///
  /// In en, this message translates to:
  /// **'Loading file...'**
  String get jsonExplorerLoadingFile;

  /// No description provided for @jsonExplorerParsing.
  ///
  /// In en, this message translates to:
  /// **'Parsing JSON...'**
  String get jsonExplorerParsing;

  /// No description provided for @jsonExplorerParsed.
  ///
  /// In en, this message translates to:
  /// **'JSON parsed'**
  String get jsonExplorerParsed;

  /// No description provided for @jsonExplorerStats.
  ///
  /// In en, this message translates to:
  /// **'{nodes} nodes · {objects} objects · {arrays} arrays · depth {depth}'**
  String jsonExplorerStats(int nodes, int objects, int arrays, int depth);

  /// No description provided for @jsonExplorerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search key, path, or value...'**
  String get jsonExplorerSearchHint;

  /// No description provided for @jsonExplorerCopyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy path'**
  String get jsonExplorerCopyPath;

  /// No description provided for @jsonExplorerCopyValue.
  ///
  /// In en, this message translates to:
  /// **'Copy value'**
  String get jsonExplorerCopyValue;

  /// No description provided for @jsonExplorerCopyFormatted.
  ///
  /// In en, this message translates to:
  /// **'Copy formatted'**
  String get jsonExplorerCopyFormatted;

  /// No description provided for @jsonExplorerShowFormatted.
  ///
  /// In en, this message translates to:
  /// **'Show formatted value'**
  String get jsonExplorerShowFormatted;

  /// No description provided for @jsonExplorerFormattedDeferred.
  ///
  /// In en, this message translates to:
  /// **'Formatted output is deferred for large values. Use Show formatted value or Copy formatted when you need the full JSON.'**
  String get jsonExplorerFormattedDeferred;

  /// No description provided for @jsonExplorerRawValue.
  ///
  /// In en, this message translates to:
  /// **'Raw value'**
  String get jsonExplorerRawValue;

  /// No description provided for @jsonExplorerUtcTime.
  ///
  /// In en, this message translates to:
  /// **'UTC time'**
  String get jsonExplorerUtcTime;

  /// No description provided for @jsonExplorerLocalTime.
  ///
  /// In en, this message translates to:
  /// **'Local time'**
  String get jsonExplorerLocalTime;

  /// No description provided for @jsonExplorerBreadcrumbParsed.
  ///
  /// In en, this message translates to:
  /// **'parsed'**
  String get jsonExplorerBreadcrumbParsed;

  /// No description provided for @jsonExplorerExpandStringJson.
  ///
  /// In en, this message translates to:
  /// **'Expand JSON string'**
  String get jsonExplorerExpandStringJson;

  /// No description provided for @jsonExplorerOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Open URL'**
  String get jsonExplorerOpenUrl;

  /// No description provided for @jsonExplorerPreviewImage.
  ///
  /// In en, this message translates to:
  /// **'Preview image'**
  String get jsonExplorerPreviewImage;

  /// No description provided for @jsonExplorerImageLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Image preview failed.'**
  String get jsonExplorerImageLoadFailed;

  /// No description provided for @jsonExplorerLargeInputNotice.
  ///
  /// In en, this message translates to:
  /// **'Large input detected. Parsing may take a few seconds.'**
  String get jsonExplorerLargeInputNotice;

  /// No description provided for @jsonExplorerEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'The selected file is empty.'**
  String get jsonExplorerEmptyFile;

  /// No description provided for @jsonExplorerLoadedFile.
  ///
  /// In en, this message translates to:
  /// **'Loaded {name} ({size})'**
  String jsonExplorerLoadedFile(String name, String size);

  /// No description provided for @jsonExplorerFileReadError.
  ///
  /// In en, this message translates to:
  /// **'Could not read file: {error}'**
  String jsonExplorerFileReadError(Object error);

  /// No description provided for @jsonExplorerLargeStringJsonTitle.
  ///
  /// In en, this message translates to:
  /// **'Large JSON string'**
  String get jsonExplorerLargeStringJsonTitle;

  /// No description provided for @jsonExplorerLargeStringJsonMessage.
  ///
  /// In en, this message translates to:
  /// **'This string is over 1 MB. Expanding it may take a few seconds.'**
  String get jsonExplorerLargeStringJsonMessage;

  /// No description provided for @jsonExplorerParsedStringColumn.
  ///
  /// In en, this message translates to:
  /// **'Parsed string'**
  String get jsonExplorerParsedStringColumn;

  /// No description provided for @jsonExplorerResultsLimited.
  ///
  /// In en, this message translates to:
  /// **'Showing first {count} results.'**
  String jsonExplorerResultsLimited(int count);

  /// No description provided for @jsonExplorerCannotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open URL.'**
  String get jsonExplorerCannotOpenUrl;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
