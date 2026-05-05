# Base64 Encoder 工具能力与配置参数

- 工具 ID：`base64_encoder`
- 路由：`/encoders/base64`
- 代码文件：`lib/features/encoders/base64_encoder/base64_encoder_page.dart`

## 工具意图

Transform UTF-8 text to and from Base64.

## 已实现配置

- Direction: encode / decode
- Variant: standard / URL-safe
- Encode padding: include / omit

## 建议补齐配置

- Binary/file mode

## URL 参数

- prefill
- mode=decode
- variant=urlSafe
- padding=false

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
