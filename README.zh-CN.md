# app-settings-guide

[English](README.md) · [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Swift 6](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![iOS 17+](https://img.shields.io/badge/iOS-17%2B-blue.svg)](https://developer.apple.com/ios/)
[![Claude Code Skill](https://img.shields.io/badge/Claude_Code-Skill-8A63D2.svg)](https://docs.claude.com/en/docs/claude-code)

> 一个用来构建 **iOS SwiftUI 设置 / 偏好 / 关于** 页面的交互式 [Claude Code](https://docs.claude.com/en/docs/claude-code) 技能。会先问你要哪些能力，再收集对应输入（App Store ID、客服邮箱、隐私协议链接……），写规划文档，最后把 `SettingsKit.swift` 落进项目并拼装整张设置页。

<p align="center">
  <img src="screenshot.png" alt="SettingsScreen 在 iPhone 模拟器中运行" width="360">
</p>

## 它能给你什么

一张统一的 modal sheet，替代散落各处的菜单和单独的「关于」页。所有行长得一样，因为它们都是从一套固定的小组件拼出来的，不是逐个手写的视图。

核心原则：**行是数据，不是布局。** 一行 = `(图标, 配色, 标题, 尾部控件, 动作)`。封闭的 `SettingsRowAccessory` 枚举（`.none` / `.chevron` / `.value(String)` / `.check(Bool)`）是唯一允许的尾部控件 —— 正是这个约束让整张页面看起来一致。

`SettingsKit.swift` 是自包含的、可直接拖进项目的实现，单文件，能在空白 SwiftUI iOS 应用里编译通过（iOS 17+、Swift 6），只用 SwiftUI 原生组件。

## 安装

克隆到你的 Claude Code skills 目录：

```bash
git clone https://github.com/atian8179/app-settings-guide ~/.claude/skills/app-settings-guide
```

重启 Claude Code，技能就生效了。

## 用法

在任意 iOS / SwiftUI 项目里，让 Claude Code 做一个设置页：

```
做一个设置页 / 加个 about 页
build a settings screen
add a preferences sheet
```

技能接管后，会跑 5 步工作流：

1. **能力选择** —— 从能力清单里多选（语言切换、会员、兑换码、权限入口、评分、联系、隐私、用户协议……）
2. **输入收集** —— 只问你选中能力所需要的字段（App Store ID、客服邮箱、社群账号、协议链接）
3. **确认** —— 把组装好的需求复述给你确认
4. **规划** —— 在项目里写一份规划文档
5. **执行** —— 把 `SettingsKit.swift` 放进项目，填好 `AppInfo`，用你选中的 section 拼出 `SettingsView`，连好入口

## 能力清单

| 能力 | 需要的输入 |
|------|------------|
| 语言切换 | 支持的语言列表（默认 `System / English / 中文`） |
| 主题切换 | 支持的主题列表（默认 `System / Light / Dark`） |
| 通知开关 | 无 |
| 权限入口 | 哪些权限：麦克风 / 相机 / 相册 |
| 多选偏好列表 | 数据源枚举 + 持久化目标 |
| 会员 / Paywall 行 | Paywall 视图名；`isPro` 状态来源 |
| 兑换码 | 无（用 StoreKit 系统弹窗） |
| 恢复购买 | 无 |
| 应用评分 | App Store ID（不填则回退到 `requestReview`） |
| 联系开发者 | 客服邮箱 |
| 加入社群 | IM 平台 + 账号（复制到剪贴板 + toast 提示） |
| 隐私政策链接 | URL |
| 用户协议链接 | URL |

总是包含（不需要选）：应用徽标（logo + 名称 + 版本）、带 Done 按钮的标题栏、toast 框架。

## 不用 Claude Code，手动用

只想要源码：直接把 `SettingsKit.swift` 复制进项目，填好 `AppInfo`，用里面的组件拼出你的页面。文件约 410 行，除了 `SwiftUI` / `StoreKit` / `UIKit` 没有任何外部依赖。

完整架构、行模式、常见踩坑见 [SKILL.md](SKILL.md)。

## 接入你的设计系统

`SettingsKit.swift` 用的是 SwiftUI 原生原语，所以哪里都能编译。按顺序替换：

- `.accentColor` / `.orange` / `.blue` → 你的颜色 token
- `.font(.body)` / `.font(.caption)` → 你的字体 token
- `GlassCard` 里的 `.ultraThinMaterial` + `.separator` → 你的卡片样式
- 字面量字符串 → 你的本地化方案
- 写死的 padding → 你的间距 token

组件的*边界*不变，只换底层样式原语。

## 环境要求

- iOS 17+
- Swift 6
- Xcode 16+

## 许可

[MIT](LICENSE)
