#!/bin/bash

# QMDView 发布脚本
# 使用方法：
# 1. 先在 GitHub 创建仓库
# 2. 修改下面的 GITHUB_USERNAME
# 3. 运行: ./publish.sh

GITHUB_USERNAME="YOUR_USERNAME"  # <-- 修改为你的 GitHub 用户名

if [ "$GITHUB_USERNAME" = "YOUR_USERNAME" ]; then
    echo "❌ 错误：请先修改脚本中的 GITHUB_USERNAME 变量！"
    exit 1
fi

echo "🚀 开始发布 QMDView v1.0.0..."

# 检查 Git
if ! command -v git &> /dev/null; then
    echo "❌ 未安装 Git，请先安装: brew install git"
    exit 1
fi

# 检查 GitHub CLI
if ! command -v gh &> /dev/null; then
    echo "📦 安装 GitHub CLI..."
    brew install gh
fi

# 登录 GitHub
echo "🔐 检查 GitHub 登录状态..."
gh auth status || gh auth login

# 初始化 Git
echo "📁 初始化 Git 仓库..."
git init

# 添加远程仓库
echo "🔗 添加远程仓库..."
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/${GITHUB_USERNAME}/QMDView.git"

# 创建 .gitignore
cat > .gitignore << 'EOF'
.build/
build/
*.xcodeproj
*.xcworkspace
.DS_Store
release-assets/
EOF

# 添加文件
echo "📤 添加文件到 Git..."
git add .

# 提交
echo "💾 提交更改..."
git commit -m "Initial commit: QMDView v1.0.0" || echo "无需提交"

# 推送
echo "⬆️ 推送到 GitHub..."
git branch -M main
git push -u origin main || {
    echo "❌ 推送失败，请确认："
    echo "   1. 已在 GitHub 创建名为 QMDView 的仓库"
    echo "   2. 已登录 GitHub: gh auth login"
    exit 1
}

# 构建应用
echo "🔨 构建应用..."
./build_app.sh

# 创建 Release
echo "📦 创建 GitHub Release..."
gh release create v1.0.0 \
  --title "QMDView v1.0.0 - 首次发布" \
  --notes "## 🎉 QMDView 首次发布

一款简洁优雅的 macOS Markdown 编辑器。

### ✨ 功能特性
- 📝 实时预览 - 编辑时即时查看渲染效果
- 📂 文件夹管理 - 轻松管理多个 Markdown 文件
- 🎨 简洁界面 - 无干扰的专注写作体验
- 💾 自动保存 - 不用担心丢失内容

### 📥 安装
1. 下载下方的 \`QMDView-v1.0.0.zip\`
2. 解压后将 \`QMDView.app\` 拖到 **应用程序** 文件夹
3. 首次打开时：右键 → 打开（绕过安全警告）

### 🖥️ 系统要求
- macOS 14.0+ 
- Apple Silicon 或 Intel

### 🔒 SHA256
\`\`\`
$(shasum -a 256 build/QMDView-v1.0.0.zip | cut -d' ' -f1)
\`\`\`" \
  build/QMDView-v1.0.0.zip

echo ""
echo "✅ 发布成功！"
echo "🌐 访问: https://github.com/${GITHUB_USERNAME}/QMDView/releases"
