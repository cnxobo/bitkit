# JWT Decoder 工具能力与配置参数

- 工具 ID：`jwt_decoder`
- 路由：`/encoders/jwt`
- 代码文件：`lib/features/encoders/jwt_decoder/jwt_decoder_page.dart`

## 工具意图

Decode JWT contents and create HMAC-signed JWTs for testing.

## 已实现配置

- Mode: decode / create
- Create algorithm: HS256 / HS384 / HS512
- Create secret

## 建议补齐配置

- Signature verification, RSA/ECDSA algorithms

## URL 参数

- prefill
- mode=create

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
