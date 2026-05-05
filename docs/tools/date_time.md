# Date Time Converter 工具能力与配置参数

- 工具 ID：`date_time`
- 路由：`/converters/date-time`
- 代码文件：`lib/features/converters/date_time/date_time_page.dart`

## 工具意图

Parse timestamps and date strings into common date/time views.

## 已实现配置

- Locale follows app locale
- Current time updates live

## 建议补齐配置

- UTC/local display toggle

## URL 参数

- prefill

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
