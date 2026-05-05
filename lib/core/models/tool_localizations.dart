import 'package:bitkit/app/l10n/generated/app_localizations.dart';
import 'package:bitkit/core/models/tool_definition.dart';
import 'package:flutter/material.dart';

String getToolName(AppLocalizations l10n, ToolDefinition tool) {
  final names = {
    'toolJsonYaml': l10n.toolJsonYaml,
    'toolCodeExtractor': l10n.toolCodeExtractor,
    'toolCodeStringBuilder': l10n.toolCodeStringBuilder,
    'toolDateTime': l10n.toolDateTime,
    'toolNumberBase': l10n.toolNumberBase,
    'toolHtmlEncoder': l10n.toolHtmlEncoder,
    'toolUrlEncoder': l10n.toolUrlEncoder,
    'toolBase64Encoder': l10n.toolBase64Encoder,
    'toolBinaryBase64': l10n.toolBinaryBase64,
    'toolJwtDecoder': l10n.toolJwtDecoder,
    'toolQrCode': l10n.toolQrCode,
    'toolJsonFormatter': l10n.toolJsonFormatter,
    'toolJsonExplorer': l10n.toolJsonExplorer,
    'toolSqlFormatter': l10n.toolSqlFormatter,
    'toolXmlFormatter': l10n.toolXmlFormatter,
    'toolHashGenerator': l10n.toolHashGenerator,
    'toolLoremIpsum': l10n.toolLoremIpsum,
    'toolPasswordGenerator': l10n.toolPasswordGenerator,
    'toolRegexTester': l10n.toolRegexTester,
    'toolJsonPath': l10n.toolJsonPath,
    'toolMarkdownPreview': l10n.toolMarkdownPreview,
    'toolSvgPreview': l10n.toolSvgPreview,
    'toolDiffViewer': l10n.toolDiffViewer,
    'toolCaseConverter': l10n.toolCaseConverter,
    'toolTextCounter': l10n.toolTextCounter,
    'toolColorPicker': l10n.toolColorPicker,
    'toolMaterialPalette': l10n.toolMaterialPalette,
  };
  return names[tool.nameL10nKey] ?? tool.id;
}

String getToolDescription(AppLocalizations l10n, ToolDefinition tool) {
  final descriptions = {
    'toolJsonYamlDesc': l10n.toolJsonYamlDesc,
    'toolCodeExtractorDesc': l10n.toolCodeExtractorDesc,
    'toolCodeStringBuilderDesc': l10n.toolCodeStringBuilderDesc,
    'toolDateTimeDesc': l10n.toolDateTimeDesc,
    'toolNumberBaseDesc': l10n.toolNumberBaseDesc,
    'toolHtmlEncoderDesc': l10n.toolHtmlEncoderDesc,
    'toolUrlEncoderDesc': l10n.toolUrlEncoderDesc,
    'toolBase64EncoderDesc': l10n.toolBase64EncoderDesc,
    'toolBinaryBase64Desc': l10n.toolBinaryBase64Desc,
    'toolJwtDecoderDesc': l10n.toolJwtDecoderDesc,
    'toolQrCodeDesc': l10n.toolQrCodeDesc,
    'toolJsonFormatterDesc': l10n.toolJsonFormatterDesc,
    'toolJsonExplorerDesc': l10n.toolJsonExplorerDesc,
    'toolSqlFormatterDesc': l10n.toolSqlFormatterDesc,
    'toolXmlFormatterDesc': l10n.toolXmlFormatterDesc,
    'toolHashGeneratorDesc': l10n.toolHashGeneratorDesc,
    'toolLoremIpsumDesc': l10n.toolLoremIpsumDesc,
    'toolPasswordGeneratorDesc': l10n.toolPasswordGeneratorDesc,
    'toolRegexTesterDesc': l10n.toolRegexTesterDesc,
    'toolJsonPathDesc': l10n.toolJsonPathDesc,
    'toolMarkdownPreviewDesc': l10n.toolMarkdownPreviewDesc,
    'toolSvgPreviewDesc': l10n.toolSvgPreviewDesc,
    'toolDiffViewerDesc': l10n.toolDiffViewerDesc,
    'toolCaseConverterDesc': l10n.toolCaseConverterDesc,
    'toolTextCounterDesc': l10n.toolTextCounterDesc,
    'toolColorPickerDesc': l10n.toolColorPickerDesc,
    'toolMaterialPaletteDesc': l10n.toolMaterialPaletteDesc,
  };
  return descriptions[tool.descriptionL10nKey] ?? '';
}

String getCategoryName(AppLocalizations l10n, ToolCategory category) {
  switch (category) {
    case ToolCategory.converters:
      return l10n.categoryConverters;
    case ToolCategory.encoders:
      return l10n.categoryEncoders;
    case ToolCategory.formatters:
      return l10n.categoryFormatters;
    case ToolCategory.generators:
      return l10n.categoryGenerators;
    case ToolCategory.testers:
      return l10n.categoryTesters;
    case ToolCategory.text:
      return l10n.categoryText;
    case ToolCategory.color:
      return l10n.categoryColor;
  }
}

IconData getCategoryIcon(ToolCategory category) {
  switch (category) {
    case ToolCategory.converters:
      return Icons.swap_horiz;
    case ToolCategory.encoders:
      return Icons.lock_outline;
    case ToolCategory.formatters:
      return Icons.data_object;
    case ToolCategory.generators:
      return Icons.auto_awesome;
    case ToolCategory.testers:
      return Icons.science_outlined;
    case ToolCategory.text:
      return Icons.text_fields;
    case ToolCategory.color:
      return Icons.palette_outlined;
  }
}

List<ToolDefinition> filterTools(AppLocalizations l10n, String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) return allTools;

  return allTools.where((tool) {
    final name = getToolName(l10n, tool).toLowerCase();
    final description = getToolDescription(l10n, tool).toLowerCase();
    return name.contains(normalized) || description.contains(normalized);
  }).toList();
}
