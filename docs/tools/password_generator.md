# Password Generator 工具能力与配置参数

- 工具 ID：`password_generator`
- 路由：`/generators/password`
- 代码文件：`lib/features/generators/password_generator/password_generator_page.dart`

## 工具意图

Create strong random passwords with adjustable character rules.

## 已实现配置

- Length
- Uppercase
- Lowercase
- Digits
- Special characters

## 建议补齐配置

- Custom character set, exclude ambiguous characters

## URL 参数

- 暂未支持 URL 初始化参数

## 交互策略

- 常用配置直接放在工具主界面或输出工具栏。
- 不常用配置放在高级选项折叠区。
- 枚举/模式使用分段控件，布尔项使用开关或筛选 chips，数值范围使用滑块，自由输入使用文本框。
