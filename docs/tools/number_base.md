# Number Base Converter 工具能力与配置参数

- 工具 ID：`number_base`
- 路由：`/converters/number-base`
- 代码文件：`lib/features/converters/number_base/number_base_page.dart`

## 工具意图

Convert numeric values across decimal, hexadecimal, octal, and binary.

## 已实现配置

- Input base is selected by editing the matching field

## 建议补齐配置

- Prefix display toggle, signed/unsigned interpretation

## URL 参数

- 暂未支持 URL 初始化参数

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
