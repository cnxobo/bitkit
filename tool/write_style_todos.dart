import 'dart:io';

const tools = [
  ToolDoc(
    id: 'code_extractor',
    name: 'Code String Extractor',
    route: '/converters/code-extractor',
    codePath:
        'lib/features/converters/code_string_extractor/code_string_extractor_page.dart',
    intent: 'Extract JSON, SQL, XML, or plain text from escaped code strings.',
    existingConfig: ['Extraction mode: quoted strings / raw text'],
    missingConfig: ['Language hint for ambiguous strings'],
    urlConfig: ['prefill'],
  ),
  ToolDoc(
    id: 'json_yaml',
    name: 'JSON/YAML Converter',
    route: '/converters/json-yaml',
    codePath: 'lib/features/converters/json_yaml/json_yaml_page.dart',
    intent: 'Convert structured data between JSON and YAML.',
    existingConfig: ['Direction: JSON to YAML / YAML to JSON'],
    missingConfig: ['YAML output style options'],
    urlConfig: ['prefill', 'mode=yamlToJson'],
  ),
  ToolDoc(
    id: 'date_time',
    name: 'Date Time Converter',
    route: '/converters/date-time',
    codePath: 'lib/features/converters/date_time/date_time_page.dart',
    intent: 'Parse timestamps and date strings into common date/time views.',
    existingConfig: ['Locale follows app locale', 'Current time updates live'],
    missingConfig: ['UTC/local display toggle'],
    urlConfig: ['prefill'],
  ),
  ToolDoc(
    id: 'number_base',
    name: 'Number Base Converter',
    route: '/converters/number-base',
    codePath: 'lib/features/converters/number_base/number_base_page.dart',
    intent:
        'Convert numeric values across decimal, hexadecimal, octal, and binary.',
    existingConfig: ['Input base is selected by editing the matching field'],
    missingConfig: ['Prefix display toggle, signed/unsigned interpretation'],
  ),
  ToolDoc(
    id: 'html_encoder',
    name: 'HTML Encoder',
    route: '/encoders/html',
    codePath: 'lib/features/encoders/html_encoder/html_encoder_page.dart',
    intent: 'Escape or unescape HTML entities.',
    existingConfig: ['Direction: encode / decode'],
    missingConfig: ['Named vs numeric entity output'],
  ),
  ToolDoc(
    id: 'url_encoder',
    name: 'URL Encoder',
    route: '/encoders/url',
    codePath: 'lib/features/encoders/url_encoder/url_encoder_page.dart',
    intent: 'Encode or decode URL component text.',
    existingConfig: ['Direction: encode / decode'],
    missingConfig: ['Component vs full URL mode'],
    urlConfig: ['prefill', 'mode=decode'],
  ),
  ToolDoc(
    id: 'base64_encoder',
    name: 'Base64 Encoder',
    route: '/encoders/base64',
    codePath: 'lib/features/encoders/base64_encoder/base64_encoder_page.dart',
    intent: 'Transform UTF-8 text to and from Base64.',
    existingConfig: [
      'Direction: encode / decode',
      'Variant: standard / URL-safe',
      'Encode padding: include / omit',
    ],
    missingConfig: ['Binary/file mode'],
    urlConfig: ['prefill', 'mode=decode', 'variant=urlSafe', 'padding=false'],
  ),
  ToolDoc(
    id: 'jwt_decoder',
    name: 'JWT Decoder',
    route: '/encoders/jwt',
    codePath: 'lib/features/encoders/jwt_decoder/jwt_decoder_page.dart',
    intent: 'Decode JWT contents and create HMAC-signed JWTs for testing.',
    existingConfig: [
      'Mode: decode / create',
      'Create algorithm: HS256 / HS384 / HS512',
      'Create secret',
    ],
    missingConfig: ['Signature verification, RSA/ECDSA algorithms'],
    urlConfig: ['prefill', 'mode=create'],
  ),
  ToolDoc(
    id: 'qr_code',
    name: 'QR Code',
    route: '/encoders/qr-code',
    codePath: 'lib/features/encoders/qr_code/qr_code_page.dart',
    intent: 'Generate QR codes from text or links.',
    existingConfig: ['Error correction level', 'Size in pixels'],
    missingConfig: ['Foreground/background colors, export image'],
  ),
  ToolDoc(
    id: 'json_formatter',
    name: 'JSON Formatter',
    route: '/formatters/json',
    codePath: 'lib/features/formatters/json_formatter/json_formatter_page.dart',
    intent: 'Pretty-print, minify, and normalize JSON payloads.',
    existingConfig: ['Indent: 2 / 4', 'Minify', 'Sort keys'],
    missingConfig: ['Trailing comma / JSON5 support'],
    urlConfig: ['prefill', 'sortKeys=true'],
  ),
  ToolDoc(
    id: 'json_explorer',
    name: 'JSON Explorer',
    route: '/formatters/json-explorer',
    codePath: 'lib/features/formatters/json_explorer/json_explorer_page.dart',
    intent: 'Browse, search, and inspect JSON documents.',
    existingConfig: [
      'Search query',
      'Column selection',
      'Deferred formatting for large values',
    ],
    missingConfig: ['Configurable result limit'],
    urlConfig: ['prefill'],
  ),
  ToolDoc(
    id: 'sql_formatter',
    name: 'SQL Formatter',
    route: '/formatters/sql',
    codePath: 'lib/features/formatters/sql_formatter/sql_formatter_page.dart',
    intent: 'Format raw SQL into a readable clause layout.',
    existingConfig: ['Built-in keyword uppercasing and clause line breaks'],
    missingConfig: ['Dialect, keyword case, indentation width'],
    urlConfig: ['prefill'],
  ),
  ToolDoc(
    id: 'xml_formatter',
    name: 'XML Formatter',
    route: '/formatters/xml',
    codePath: 'lib/features/formatters/xml_formatter/xml_formatter_page.dart',
    intent: 'Pretty-print or minify XML documents.',
    existingConfig: ['Mode: format / minify', 'Indent: 2 / 4'],
    missingConfig: ['Attribute wrapping, XML declaration handling'],
    urlConfig: ['prefill', 'mode=minify', 'indent=4'],
  ),
  ToolDoc(
    id: 'hash_generator',
    name: 'Hash Generator',
    route: '/generators/hash',
    codePath: 'lib/features/generators/hash_generator/hash_generator_page.dart',
    intent: 'Generate common hashes from text.',
    existingConfig: ['Algorithms shown together: MD5, SHA-1, SHA-256, SHA-512'],
    missingConfig: ['HMAC mode, selectable output casing'],
  ),
  ToolDoc(
    id: 'lorem_ipsum',
    name: 'Lorem Ipsum',
    route: '/generators/lorem-ipsum',
    codePath: 'lib/features/generators/lorem_ipsum/lorem_ipsum_page.dart',
    intent: 'Generate placeholder paragraphs for design mockups.',
    existingConfig: [
      'Paragraph count',
      'Sentences per paragraph',
      'Classic first sentence',
    ],
    missingConfig: ['Words/sentences/paragraph output mode'],
  ),
  ToolDoc(
    id: 'password_generator',
    name: 'Password Generator',
    route: '/generators/password',
    codePath:
        'lib/features/generators/password_generator/password_generator_page.dart',
    intent: 'Create strong random passwords with adjustable character rules.',
    existingConfig: [
      'Length',
      'Uppercase',
      'Lowercase',
      'Digits',
      'Special characters',
    ],
    missingConfig: ['Custom character set, exclude ambiguous characters'],
  ),
  ToolDoc(
    id: 'regex_tester',
    name: 'Regex Tester',
    route: '/testers/regex',
    codePath: 'lib/features/testers/regex_tester/regex_tester_page.dart',
    intent: 'Test regular expressions against sample text.',
    existingConfig: ['Case-insensitive', 'Multiline', 'Dot-all'],
    missingConfig: ['Global replacement mode'],
  ),
  ToolDoc(
    id: 'json_path',
    name: 'JSONPath Tester',
    route: '/testers/json-path',
    codePath:
        'lib/features/testers/json_path_tester/json_path_tester_page.dart',
    intent: 'Run JSONPath queries against JSON documents.',
    existingConfig: ['JSON document', 'JSONPath expression'],
    missingConfig: ['Result formatting mode'],
  ),
  ToolDoc(
    id: 'markdown_preview',
    name: 'Markdown Preview',
    route: '/text/markdown-preview',
    codePath: 'lib/features/text/markdown_preview/markdown_preview_page.dart',
    intent: 'Write Markdown and preview rendered output.',
    existingConfig: ['Live preview'],
    missingConfig: ['Preview-only / split mode'],
    urlConfig: ['prefill'],
  ),
  ToolDoc(
    id: 'diff_viewer',
    name: 'Diff Viewer',
    route: '/text/diff',
    codePath: 'lib/features/text/diff_viewer/diff_viewer_page.dart',
    intent: 'Compare two text blocks and inspect additions/deletions.',
    existingConfig: ['Unified / side-by-side view'],
    missingConfig: ['Whitespace-insensitive comparison'],
  ),
  ToolDoc(
    id: 'case_converter',
    name: 'Case Converter',
    route: '/text/case-converter',
    codePath: 'lib/features/text/case_converter/case_converter_page.dart',
    intent: 'Convert text into common naming conventions.',
    existingConfig: ['All target cases are shown at once'],
    missingConfig: ['Acronym preservation, custom separator'],
  ),
  ToolDoc(
    id: 'text_counter',
    name: 'Text Counter',
    route: '/text/counter',
    codePath: 'lib/features/text/text_counter/text_counter_page.dart',
    intent: 'Count text length, words, lines, sentences, and reading time.',
    existingConfig: ['Live statistics'],
    missingConfig: ['Reading speed setting'],
  ),
  ToolDoc(
    id: 'color_picker',
    name: 'Color Picker',
    route: '/color/picker',
    codePath: 'lib/features/color/color_picker/color_picker_page.dart',
    intent: 'Pick a color and copy common color values.',
    existingConfig: ['HEX input', 'Color history'],
    missingConfig: ['Alpha channel toggle'],
    urlConfig: ['prefill'],
  ),
  ToolDoc(
    id: 'material_palette',
    name: 'Material Palette',
    route: '/color/palette',
    codePath: 'lib/features/color/material_palette/material_palette_page.dart',
    intent: 'Browse Material color swatches and copy values.',
    existingConfig: ['Palette and shade selection'],
    missingConfig: ['Custom seed color palette'],
  ),
];

void main() {
  final docsDir = Directory('docs/tools')..createSync(recursive: true);

  for (final tool in tools) {
    File('${docsDir.path}/${tool.id}.md').writeAsStringSync(tool.content);
  }
}

class ToolDoc {
  final String id;
  final String name;
  final String route;
  final String codePath;
  final String intent;
  final List<String> existingConfig;
  final List<String> missingConfig;
  final List<String> urlConfig;

  const ToolDoc({
    required this.id,
    required this.name,
    required this.route,
    required this.codePath,
    required this.intent,
    this.existingConfig = const [],
    this.missingConfig = const [],
    this.urlConfig = const [],
  });

  String get content => '''
# $name 工具能力与配置参数

- 工具 ID：`$id`
- 路由：`$route`
- 代码文件：`$codePath`

## 工具意图

$intent

## 已实现配置

${_list(existingConfig)}

## 建议补齐配置

${_list(missingConfig)}

## URL 参数

${urlConfig.isEmpty ? '- 暂未支持 URL 初始化参数' : _list(urlConfig)}

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
''';

  String _list(List<String> values) {
    if (values.isEmpty) return '- 暂无';
    return values.map((value) => '- $value').join('\n');
  }
}
