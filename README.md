# QMDView

一款简洁优雅的 macOS Markdown 编辑器，专为追求效率的写作者设计。

[![GitHub release](https://img.shields.io/github/v/release/zzwtokoyo/QMDView)](https://github.com/zzwtokoyo/QMDView/releases)
[![Platform](https://img.shields.io/badge/platform-macOS-blue)](https://github.com/zzwtokoyo/QMDView)
[![License](https://img.shields.io/badge/license-MIT-green)](LICENSE)

![QMDView](QMDView.png)

## ✨ 功能特性

- 📝 **实时预览** - 编辑时即时查看渲染效果，左右分栏显示
- 📂 **文件夹管理** - 轻松管理多个 Markdown 文件，快速切换
- 🎨 **简洁界面** - 无干扰的专注写作体验
- 💾 **自动保存** - 再也不用担心丢失内容
- 🌓 **深色模式** - 完美适配 macOS 系统主题
- ⌨️ **快捷键支持** - 常用操作一键完成
  - `⌘N` 新建文档
  - `⌘O` 打开文件
  - `⇧⌘O` 打开文件夹
  - `⌘S` 保存
  - `⇧⌘S` 另存为

## 📥 下载安装

### 最新版本

👉 **[点击下载 QMDView v1.0.0](https://github.com/zzwtokoyo/QMDView/releases/download/v1.0.0/QMDView-v1.0.0.zip)**

### 安装步骤

1. 下载 `QMDView-v1.0.0.zip`
2. 解压后将 `QMDView.app` 拖到 **应用程序** 文件夹
3. 首次打开时：
   - 右键点击应用 → 打开 → 点击"打开"
   - 或在 **系统设置 → 隐私与安全性** 中允许

> 💡 **提示**：由于应用未使用付费证书签名，macOS 会显示安全警告，这是正常的。参考上方步骤即可正常运行。

### 系统要求

- macOS 14.0 (Sonoma) 或更高版本
- Apple Silicon (M1/M2/M3) 或 Intel Mac

## 🏗️ 从源码构建

```bash
# 克隆仓库
git clone https://github.com/zzwtokoyo/QMDView.git
cd QMDView

# 构建
swift build -c release

# 打包成 .app
./build_app.sh

# 输出：build/QMDView.app
```

## 🛠️ 技术栈

- **Swift 5.9** - 主要编程语言
- **SwiftUI** - 用户界面框架
- **Ink** - Markdown 解析库

## 📄 项目结构

```
QMDView/
├── Sources/QMDView/           # 源代码
│   ├── QMDViewApp.swift       # 应用入口
│   ├── ContentView.swift      # 主界面
│   ├── EditorView.swift       # 编辑器视图
│   ├── PreviewView.swift      # 预览视图
│   ├── SidebarView.swift      # 侧边栏
│   ├── SettingsView.swift     # 设置界面
│   ├── WelcomeView.swift      # 欢迎界面
│   ├── ToolbarView.swift      # 工具栏
│   ├── AppState.swift         # 应用状态管理
│   ├── HistoryManager.swift   # 历史记录管理
│   └── MarkdownDocument.swift # 文档模型
├── Package.swift              # Swift Package 配置
├── QMDView.icns               # 应用图标
└── build_app.sh               # 构建脚本
```

## 🤝 参与贡献

欢迎提交 Issue 和 Pull Request！

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

## 📜 开源协议

本项目采用 [MIT 协议](LICENSE) 开源，完全免费，可自由使用和修改。

## 🙏 致谢

- [Ink](https://github.com/johnsundell/ink) - 优秀的 Markdown 解析库

## 📮 反馈与支持

如有问题或建议，请提交 [Issue](https://github.com/zzwtokoyo/QMDView/issues)。

---

<p align="center">Made with ❤️ by <a href="https://github.com/zzwtokoyo">zzwtokoyo</a></p>
