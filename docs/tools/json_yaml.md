# JSON/YAML Converter 工具能力与配置参数

- 工具 ID：`json_yaml`
- 路由：`/converters/json-yaml`
- 代码文件：`lib/features/converters/json_yaml/json_yaml_page.dart`

## 工具意图

Convert structured data between JSON and YAML.

## 已实现配置

- Direction: JSON to YAML / YAML to JSON

## 建议补齐配置

- YAML output style options

## URL 参数

- prefill
- mode=yamlToJson

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
