# XML Formatter 工具能力与配置参数

- 工具 ID：`xml_formatter`
- 路由：`/formatters/xml`
- 代码文件：`lib/features/formatters/xml_formatter/xml_formatter_page.dart`

## 工具意图

Pretty-print or minify XML documents.

## 已实现配置

- Mode: format / minify
- Indent: 2 / 4

## 建议补齐配置

- Attribute wrapping, XML declaration handling

## URL 参数

- prefill
- mode=minify
- indent=4

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
