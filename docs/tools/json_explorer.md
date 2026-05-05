# JSON Explorer 工具能力与配置参数

- 工具 ID：`json_explorer`
- 路由：`/formatters/json-explorer`
- 代码文件：`lib/features/formatters/json_explorer/json_explorer_page.dart`

## 工具意图

Browse, search, and inspect JSON documents.

## 已实现配置

- Search query
- Column selection
- Deferred formatting for large values

## 建议补齐配置

- Configurable result limit

## URL 参数

- prefill

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
