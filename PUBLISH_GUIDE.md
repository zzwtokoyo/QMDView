# 📦 QMDView 发布到 GitHub 完整指南

## 🚀 快速开始（5分钟完成）

### 步骤 1：创建 GitHub 仓库

如果你还没有 GitHub 仓库：

1. 访问 https://github.com/new
2. 填写信息：
   - **Repository name**: `QMDView`
   - **Description**: 一款简洁优雅的 macOS Markdown 编辑器
   - **Visibility**: 🌐 Public（推荐，免费且可见）
   - ☑️ 勾选 "Add a README file"
   - ☑️ 勾选 "Add .gitignore" → 选择 "Swift"
3. 点击 **Create repository**

### 步骤 2：推送代码到 GitHub

```bash
# 1. 进入项目目录
cd /Users/tokoyo/Desktop/Project\&Development/05-DecisionMakingOneMap/QMDView

# 2. 初始化 Git（如果还没有）
git init

# 3. 添加远程仓库（替换 YOUR_USERNAME 为你的 GitHub 用户名）
git remote add origin https://github.com/YOUR_USERNAME/QMDView.git

# 4. 添加所有文件
git add .

# 5. 提交
git commit -m "Initial commit: QMDView v1.0.0"

# 6. 推送到 GitHub
git branch -M main
git push -u origin main
```

### 步骤 3：计算文件的 SHA256 校验值

```bash
# 计算 SHA256
cd /Users/tokoyo/Desktop/Project\&Development/05-DecisionMakingOneMap/QMDView
shasum -a 256 build/QMDView-v1.0.0.zip
```

### 步骤 4：创建 GitHub Release

**方式 A：通过网页界面（推荐新手）**

1. 打开你的 GitHub 仓库页面
2. 点击右侧的 **"Releases"** 标签
3. 点击 **"Create a new release"** 按钮
4. 填写发布信息：

```
Choose a tag: v1.0.0（点击"Create new tag"）
Target: main
Release title: QMDView v1.0.0 - 首次发布
```

5. 在描述框中粘贴以下内容：

```markdown
## 🎉 QMDView 首次发布

一款简洁优雅的 macOS Markdown 编辑器。

### ✨ 功能特性
- 📝 实时预览 - 编辑时即时查看渲染效果
- 📂 文件夹管理 - 轻松管理多个 Markdown 文件
- 🎨 简洁界面 - 无干扰的专注写作体验
- 💾 自动保存 - 不用担心丢失内容

### 📥 安装
1. 下载下方的 `QMDView-v1.0.0.zip`
2. 解压后将 `QMDView.app` 拖到 **应用程序** 文件夹
3. 首次打开时：右键 → 打开（绕过安全警告）

### 🖥️ 系统要求
- macOS 14.0+ 
- Apple Silicon 或 Intel

### 🔒 校验值
```
SHA256: （填入步骤3计算的值）
```
```

6. 拖拽上传文件：
   - 将 `build/QMDView-v1.0.0.zip` 拖到 "Attach binaries" 区域

7. ☑️ 勾选 **"Set as a pre-release"**（如果是测试版）或 **"Set as the latest release"**（正式版）

8. 点击 **"Publish release"**

**方式 B：通过命令行（高级用户）**

```bash
# 安装 GitHub CLI（如果还没有）
brew install gh

# 登录 GitHub
gh auth login

# 创建 Release
gh release create v1.0.0 \
  --title "QMDView v1.0.0 - 首次发布" \
  --notes-file RELEASE_NOTES.md \
  build/QMDView-v1.0.0.zip
```

### 步骤 5：验证发布

1. 访问 `https://github.com/YOUR_USERNAME/QMDView/releases`
2. 确认能看到 v1.0.0 发布
3. 点击下载测试是否能正常下载和解压
4. 运行应用测试是否正常

---

## 🎨 优化发布（可选但推荐）

### 添加应用截图

1. 运行 QMDView 应用
2. 截取 3-5 张应用界面截图（Cmd + Shift + 4，然后按空格点击窗口）
3. 将截图上传到 GitHub Release 描述中：
   - 编辑 Release
   - 直接将图片拖拽到描述框
   - GitHub 会自动上传并生成链接

### 创建项目主页（GitHub Pages）

```bash
# 创建 docs 目录存放网页
mkdir docs
cd docs

# 创建简单的宣传页
cat > index.html << 'HTMLEOF'
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>QMDView - 简洁的 macOS Markdown 编辑器</title>
    <style>
        body { font-family: -apple-system, sans-serif; max-width: 800px; margin: 0 auto; padding: 40px; }
        h1 { color: #333; }
        .download { background: #007AFF; color: white; padding: 15px 30px; text-decoration: none; border-radius: 8px; display: inline-block; margin: 20px 0; }
    </style>
</head>
<body>
    <h1>QMDView</h1>
    <p>一款简洁优雅的 macOS Markdown 编辑器</p>
    <a href="https://github.com/YOUR_USERNAME/QMDView/releases/latest" class="download">免费下载</a>
    <h2>功能特性</h2>
    <ul>
        <li>实时预览</li>
        <li>文件夹管理</li>
        <li>自动保存</li>
    </ul>
</body>
</html>
HTMLEOF

# 提交
cd ..
git add docs
git commit -m "Add GitHub Pages"
git push
```

然后在 GitHub 仓库设置中启用 Pages。

---

## 📋 发布清单

- [ ] 代码已推送到 GitHub
- [ ] 应用构建成功 (`build/QMDView-v1.0.0.zip`)
- [ ] 计算了 SHA256 校验值
- [ ] 创建了 Git Release (v1.0.0)
- [ ] 上传了应用包
- [ ] 测试下载链接可用
- [ ] 应用能正常运行
- [ ] （可选）添加了截图
- [ ] （可选）创建了 GitHub Pages

---

## 🔧 后续更新流程

当有新版本时：

```bash
# 1. 更新版本号（修改 build_app.sh 中的 VERSION）
# 2. 重新构建
./build_app.sh

# 3. 提交代码
git add .
git commit -m "Release v1.1.0"
git push

# 4. 创建新 Release
gh release create v1.1.0 \
  --title "QMDView v1.1.0" \
  --notes "更新内容..." \
  build/QMDView-v1.1.0.zip
```

---

## ❓ 常见问题

**Q: 用户下载后打不开怎么办？**
A: 提示 "无法验证开发者" 是正常的（没有付费签名）。用户需要：
   - 右键点击应用 → 打开 → 点击"打开"
   - 或在 系统设置 → 隐私与安全性 → 允许

**Q: 如何让应用自动更新？**
A: 可以集成 Sparkle 框架（需要额外开发），或让用户关注 GitHub Releases。

**Q: 可以收费吗？**
A: GitHub Release 免费。如果要收费，需要 Mac App Store 或其他平台。

---

## 📞 需要帮助？

如有问题，可以：
1. 查看 GitHub 文档：https://docs.github.com/cn/repositories/releasing-projects-on-github
2. 提交 Issue 询问
