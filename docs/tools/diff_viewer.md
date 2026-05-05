# Diff Viewer 工具能力与配置参数

- 工具 ID：`diff_viewer`
- 路由：`/text/diff`
- 代码文件：`lib/features/text/diff_viewer/diff_viewer_page.dart`

## 工具意图

Compare two text blocks and inspect additions/deletions.

## 已实现配置

- Unified / side-by-side view

## 建议补齐配置

- Whitespace-insensitive comparison

## URL 参数

- 暂未支持 URL 初始化参数

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
