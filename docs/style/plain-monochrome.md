# BitKit 黑白灰素雅风格

BitKit 的界面风格统一为黑白灰工具感：清爽、克制、低干扰，接近当前首页的视觉气质。页面应优先使用白色、浅灰、炭黑文字和灰色边框，避免用彩色抢走工具内容本身的注意力。

## 色彩原则

- UI 高亮、选中态、聚焦态、按钮、提示条、图标强调色只使用灰阶。
- 禁用蓝、靛、青、蓝灰等作为界面高亮色。
- 允许颜色工具展示真实颜色色板，例如 Material Palette 中的 Blue、Cyan、Teal、Blue Grey。这些颜色属于工具内容，不属于应用高亮。
- 错误、警告等语义色可继续使用 Material 语义色，但不要把它们用作普通强调色。

## 推荐灰阶

- 主强调：`#303030`
- 强调容器：`#E6E6E6`
- 页面背景：`#FAFAFA`
- 卡片和输入背景：`#FFFFFF`
- 弱背景：`#F4F4F4`
- 边框：`#DADADA`
- 正文：`#1D1D1D`
- 次级文字：`#666666`

## 组件约定

- 选中态优先使用浅灰背景、炭黑文字、灰色边框或窄条标记。
- 聚焦态使用炭黑描边，不使用蓝色描边。
- 图标默认使用正文色或次级文字色，只有关键状态才使用主强调灰。
- 卡片、输入框、按钮保持现有紧凑圆角和低阴影风格。
- 工具页如需区分信息块，优先使用 `surfaceContainer*`、`outlineVariant`、`onSurfaceVariant`。

## 换肤机制

BitKit 的应用内 UI 颜色统一通过 `AppPalette` 语义色读取：

- 定义位置：`lib/app/theme/app_tokens.dart`
- 浅色/深色赋值位置：`lib/app/theme/app_theme.dart`
- 页面读取方式：`Theme.of(context).palette`

页面代码不要直接使用 `ColorScheme` 判断普通 UI 颜色，也不要写死高亮色。新增界面时优先使用：

- `palette.accent` / `palette.accentContainer`：普通强调、选中态、聚焦态
- `palette.panelBackground` / `palette.subtleBackground` / `palette.elevatedBackground`：卡片、弱背景、分组背景
- `palette.border` / `palette.borderStrong`：边框
- `palette.textPrimary` / `palette.textMuted`：正文和弱文字
- `palette.success*` / `palette.danger*`：差异、强弱提示、错误或危险语义

换皮肤时优先修改 `AppTheme` 中的 `_lightPalette` 和 `_darkPalette`，再让 `ColorScheme` 与 palette 保持同一套基调。Material Palette、Color Picker 预览、QR 黑白块等工具内容色可以保留真实颜色，不视为界面皮肤色。

## 扫描标准

完成风格调整后，运行：

```powershell
rg -n "Colors\.(blue|indigo|cyan|teal|lightBlue|blueGrey)|Color\(0xFF0067C0\)|0xFFD8EAFF|00365F" D:\repo\BitKit\lib
```

预期结果只允许出现颜色工具内容色板，或在对应工具文档中注明的例外。
