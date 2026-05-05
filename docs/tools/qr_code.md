# QR Code 工具能力与配置参数

- 工具 ID：`qr_code`
- 路由：`/encoders/qr-code`
- 代码文件：`lib/features/encoders/qr_code/qr_code_page.dart`

## 工具意图

Generate QR codes from text or links.

## 已实现配置

- Error correction level
- Size in pixels

## 建议补齐配置

- Foreground/background colors, export image

## URL 参数

- 暂未支持 URL 初始化参数

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
