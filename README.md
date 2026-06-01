# Oasis - macOS 健身记录菜单栏应用

macOS 菜单栏健身追踪应用，支持力量训练、有氧运动和身体数据的记录与可视化。

## 截图

点击菜单栏图标弹出面板，三标签切换：

- **记录** — 快速添加力量训练（支持多动作）、有氧运动（MET 自动计算卡路里）、身体数据
- **历史** — 统一记录列表，按日期分组，支持搜索和类型过滤
- **统计** — 本周训练容量/时长/天数卡片 + 体重趋势点图（悬浮交互）

## 技术栈

- SwiftUI + AppKit
- MVVM 架构 + 编程式 CoreData（无 `.xcdatamodeld`）
- Swift Charts（体重趋势图）
- macOS 14.0+，纯 Apple 框架，零第三方依赖

## 构建

```bash
# 安装 xcodegen（如未安装）
brew install xcodegen

# 生成 Xcode 项目
xcodegen generate

# 用 Xcode 打开
open Oasis.xcodeproj
```

## 数据存储

`~/Library/Application Support/Oasis/Oasis.sqlite`

## License

MIT
