import 'package:flutter/material.dart';

enum ToolCategory {
  converters('categoryConverters'),
  encoders('categoryEncoders'),
  formatters('categoryFormatters'),
  generators('categoryGenerators'),
  testers('categoryTesters'),
  text('categoryText'),
  color('categoryColor');

  final String l10nKey;
  const ToolCategory(this.l10nKey);
}

class ToolDefinition {
  final String id;
  final String nameL10nKey;
  final String descriptionL10nKey;
  final IconData icon;
  final ToolCategory category;
  final String routePath;

  const ToolDefinition({
    required this.id,
    required this.nameL10nKey,
    required this.descriptionL10nKey,
    required this.icon,
    required this.category,
    required this.routePath,
  });
}

ToolDefinition? findToolById(String? id) {
  if (id == null) return null;
  for (final tool in allTools) {
    if (tool.id == id) return tool;
  }
  return null;
}

const allTools = <ToolDefinition>[
  // Converters
  ToolDefinition(
    id: 'code_extractor',
    nameL10nKey: 'toolCodeExtractor',
    descriptionL10nKey: 'toolCodeExtractorDesc',
    icon: Icons.cleaning_services_outlined,
    category: ToolCategory.converters,
    routePath: '/converters/code-extractor',
  ),
  ToolDefinition(
    id: 'code_string_builder',
    nameL10nKey: 'toolCodeStringBuilder',
    descriptionL10nKey: 'toolCodeStringBuilderDesc',
    icon: Icons.integration_instructions_outlined,
    category: ToolCategory.converters,
    routePath: '/converters/code-string-builder',
  ),
  ToolDefinition(
    id: 'json_yaml',
    nameL10nKey: 'toolJsonYaml',
    descriptionL10nKey: 'toolJsonYamlDesc',
    icon: Icons.swap_horiz,
    category: ToolCategory.converters,
    routePath: '/converters/json-yaml',
  ),
  ToolDefinition(
    id: 'date_time',
    nameL10nKey: 'toolDateTime',
    descriptionL10nKey: 'toolDateTimeDesc',
    icon: Icons.access_time,
    category: ToolCategory.converters,
    routePath: '/converters/date-time',
  ),
  ToolDefinition(
    id: 'number_base',
    nameL10nKey: 'toolNumberBase',
    descriptionL10nKey: 'toolNumberBaseDesc',
    icon: Icons.calculate,
    category: ToolCategory.converters,
    routePath: '/converters/number-base',
  ),
  // Encoders
  ToolDefinition(
    id: 'html_encoder',
    nameL10nKey: 'toolHtmlEncoder',
    descriptionL10nKey: 'toolHtmlEncoderDesc',
    icon: Icons.code,
    category: ToolCategory.encoders,
    routePath: '/encoders/html',
  ),
  ToolDefinition(
    id: 'url_encoder',
    nameL10nKey: 'toolUrlEncoder',
    descriptionL10nKey: 'toolUrlEncoderDesc',
    icon: Icons.link,
    category: ToolCategory.encoders,
    routePath: '/encoders/url',
  ),
  ToolDefinition(
    id: 'base64_encoder',
    nameL10nKey: 'toolBase64Encoder',
    descriptionL10nKey: 'toolBase64EncoderDesc',
    icon: Icons.lock_outline,
    category: ToolCategory.encoders,
    routePath: '/encoders/base64',
  ),
  ToolDefinition(
    id: 'binary_base64',
    nameL10nKey: 'toolBinaryBase64',
    descriptionL10nKey: 'toolBinaryBase64Desc',
    icon: Icons.image_search_outlined,
    category: ToolCategory.encoders,
    routePath: '/encoders/binary-base64',
  ),
  ToolDefinition(
    id: 'jwt_decoder',
    nameL10nKey: 'toolJwtDecoder',
    descriptionL10nKey: 'toolJwtDecoderDesc',
    icon: Icons.vpn_key,
    category: ToolCategory.encoders,
    routePath: '/encoders/jwt',
  ),
  ToolDefinition(
    id: 'qr_code',
    nameL10nKey: 'toolQrCode',
    descriptionL10nKey: 'toolQrCodeDesc',
    icon: Icons.qr_code,
    category: ToolCategory.encoders,
    routePath: '/encoders/qr-code',
  ),
  // Formatters
  ToolDefinition(
    id: 'json_formatter',
    nameL10nKey: 'toolJsonFormatter',
    descriptionL10nKey: 'toolJsonFormatterDesc',
    icon: Icons.data_object,
    category: ToolCategory.formatters,
    routePath: '/formatters/json',
  ),
  ToolDefinition(
    id: 'json_explorer',
    nameL10nKey: 'toolJsonExplorer',
    descriptionL10nKey: 'toolJsonExplorerDesc',
    icon: Icons.view_column_outlined,
    category: ToolCategory.formatters,
    routePath: '/formatters/json-explorer',
  ),
  ToolDefinition(
    id: 'sql_formatter',
    nameL10nKey: 'toolSqlFormatter',
    descriptionL10nKey: 'toolSqlFormatterDesc',
    icon: Icons.storage,
    category: ToolCategory.formatters,
    routePath: '/formatters/sql',
  ),
  ToolDefinition(
    id: 'xml_formatter',
    nameL10nKey: 'toolXmlFormatter',
    descriptionL10nKey: 'toolXmlFormatterDesc',
    icon: Icons.description,
    category: ToolCategory.formatters,
    routePath: '/formatters/xml',
  ),
  // Generators
  ToolDefinition(
    id: 'hash_generator',
    nameL10nKey: 'toolHashGenerator',
    descriptionL10nKey: 'toolHashGeneratorDesc',
    icon: Icons.fingerprint,
    category: ToolCategory.generators,
    routePath: '/generators/hash',
  ),
  ToolDefinition(
    id: 'lorem_ipsum',
    nameL10nKey: 'toolLoremIpsum',
    descriptionL10nKey: 'toolLoremIpsumDesc',
    icon: Icons.text_fields,
    category: ToolCategory.generators,
    routePath: '/generators/lorem-ipsum',
  ),
  ToolDefinition(
    id: 'password_generator',
    nameL10nKey: 'toolPasswordGenerator',
    descriptionL10nKey: 'toolPasswordGeneratorDesc',
    icon: Icons.password,
    category: ToolCategory.generators,
    routePath: '/generators/password',
  ),
  // Testers
  ToolDefinition(
    id: 'regex_tester',
    nameL10nKey: 'toolRegexTester',
    descriptionL10nKey: 'toolRegexTesterDesc',
    icon: Icons.pattern,
    category: ToolCategory.testers,
    routePath: '/testers/regex',
  ),
  ToolDefinition(
    id: 'json_path',
    nameL10nKey: 'toolJsonPath',
    descriptionL10nKey: 'toolJsonPathDesc',
    icon: Icons.alt_route,
    category: ToolCategory.testers,
    routePath: '/testers/json-path',
  ),
  // Text
  ToolDefinition(
    id: 'markdown_preview',
    nameL10nKey: 'toolMarkdownPreview',
    descriptionL10nKey: 'toolMarkdownPreviewDesc',
    icon: Icons.article,
    category: ToolCategory.text,
    routePath: '/text/markdown-preview',
  ),
  ToolDefinition(
    id: 'svg_preview',
    nameL10nKey: 'toolSvgPreview',
    descriptionL10nKey: 'toolSvgPreviewDesc',
    icon: Icons.polyline_outlined,
    category: ToolCategory.text,
    routePath: '/text/svg-preview',
  ),
  ToolDefinition(
    id: 'diff_viewer',
    nameL10nKey: 'toolDiffViewer',
    descriptionL10nKey: 'toolDiffViewerDesc',
    icon: Icons.compare,
    category: ToolCategory.text,
    routePath: '/text/diff',
  ),
  ToolDefinition(
    id: 'case_converter',
    nameL10nKey: 'toolCaseConverter',
    descriptionL10nKey: 'toolCaseConverterDesc',
    icon: Icons.text_rotation_none,
    category: ToolCategory.text,
    routePath: '/text/case-converter',
  ),
  ToolDefinition(
    id: 'text_counter',
    nameL10nKey: 'toolTextCounter',
    descriptionL10nKey: 'toolTextCounterDesc',
    icon: Icons.format_list_numbered,
    category: ToolCategory.text,
    routePath: '/text/counter',
  ),
  // Color
  ToolDefinition(
    id: 'color_picker',
    nameL10nKey: 'toolColorPicker',
    descriptionL10nKey: 'toolColorPickerDesc',
    icon: Icons.color_lens,
    category: ToolCategory.color,
    routePath: '/color/picker',
  ),
  ToolDefinition(
    id: 'material_palette',
    nameL10nKey: 'toolMaterialPalette',
    descriptionL10nKey: 'toolMaterialPaletteDesc',
    icon: Icons.palette,
    category: ToolCategory.color,
    routePath: '/color/palette',
  ),
];
