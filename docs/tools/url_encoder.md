# URL Encoder 工具能力与配置参数

- 工具 ID：`url_encoder`
- 路由：`/encoders/url`
- 代码文件：`lib/features/encoders/url_encoder/url_encoder_page.dart`

## 工具意图

Encode or decode URL component text.

## 已实现配置

- Direction: encode / decode

## 建议补齐配置

- Component vs full URL mode

## URL 参数

- prefill
- mode=decode

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
