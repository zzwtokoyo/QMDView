import SwiftUI

struct WelcomeView: View {
    var onOpenFile: ((URL) -> Void)?
    var onNewDocument: (() -> Void)?
    
    @EnvironmentObject var appState: AppState
    @StateObject private var historyManager = HistoryManager.shared
    @State private var showingNonExistentAlert = false
    @State private var nonExistentItem: HistoryManager.HistoryItem?
    @State private var isLoading = false
    
    var recentFiles: [HistoryManager.HistoryItem] {
        historyManager.historyItems
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 64))
                    .foregroundStyle(.blue)
                    .symbolRenderingMode(.hierarchical)
                
                Text("QMDView")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                
                Text("Markdown 编辑器")
                    .font(.title3)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 40)
            .padding(.bottom, 30)
            
            // Quick Actions
            HStack(spacing: 20) {
                QuickActionButton(
                    icon: "doc.badge.plus",
                    title: "新建文档",
                    subtitle: "创建空白 Markdown 文件"
                ) {
                    createNewDocument()
                }
                
                QuickActionButton(
                    icon: "folder",
                    title: "打开文件夹",
                    subtitle: "选择工作目录"
                ) {
                    openFolder()
                }
                
                QuickActionButton(
                    icon: "doc.text",
                    title: "打开文件",
                    subtitle: "选择 Markdown 文件"
                ) {
                    openFile()
                }
            }
            .padding(.horizontal, 40)
            
            Divider()
                .padding(.vertical, 30)
            
            // Recent Files Section
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("最近打开")
                        .font(.headline)
                    
                    Spacer()
                    
                    if !recentFiles.isEmpty {
                        Button("清空") {
                            historyManager.clearHistory()
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .buttonStyle(.plain)
                    }
                }
                
                if recentFiles.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 32))
                            .foregroundStyle(.secondary)
                        Text("暂无历史记录")
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 120)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(recentFiles.prefix(10)) { item in
                                RecentFileRow(item: item) {
                                    openRecentFile(item)
                                }
                            }
                        }
                    }
                    .frame(maxHeight: 280)
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
            
            // Footer - 显示自动保存状态
            HStack(spacing: 8) {
                if appState.isAutoSaveEnabled {
                    Image(systemName: "clock.badge.checkmark")
                        .foregroundStyle(.green)
                    Text("自动保存已启用 (60秒)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Image(systemName: "clock")
                        .foregroundStyle(.secondary)
                    Text("自动保存已关闭")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Text("•")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text("\(recentFiles.count) 个历史文件")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.bottom, 20)
        }
        .frame(width: 600, height: 600)
        .background(Color(NSColor.windowBackgroundColor))
        .alert("文件不存在", isPresented: $showingNonExistentAlert, presenting: nonExistentItem) { item in
            Button("取消", role: .cancel) { }
            Button("删除记录", role: .destructive) {
                historyManager.removeItem(item)
            }
        } message: { item in
            Text("文件「\(item.fileName)」已被删除或移动。是否从历史记录中删除该条目？")
        }
    }
    
    private func createNewDocument() {
        appState.createNewDocumentWithConfirmation()
        onNewDocument?()
    }
    
    private func openFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "选择"
        panel.message = "选择一个包含 Markdown 文件的文件夹"
        
        panel.begin { result in
            if result == .OK, let url = panel.url {
                appState.openFolderWithConfirmation(url)
                // 加载文件夹后进入主界面
                if !appState.markdownFiles.isEmpty {
                    // 有文件时打开第一个
                    appState.switchToFile(appState.markdownFiles[0])
                    onNewDocument?() // 触发进入主界面
                } else {
                    // 没有文件时，也进入主界面（显示空编辑器）
                    onNewDocument?()
                }
            }
        }
    }
    
    private func openFile() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.prompt = "打开"
        panel.message = "选择一个 Markdown 文件"
        panel.allowedContentTypes = [.plainText, .markdown]
        
        panel.begin { result in
            if result == .OK, let url = panel.url {
                // 检查未保存更改
                if appState.hasUnsavedChanges {
                    let _ = appState.checkUnsavedChangesBeforeAction {
                        appState.loadFile(url) {
                            self.onOpenFile?(url)
                        }
                    }
                } else {
                    appState.loadFile(url) {
                        self.onOpenFile?(url)
                    }
                }
            }
        }
    }
    
    private func openRecentFile(_ item: HistoryManager.HistoryItem) {
        guard item.isFileExists else {
            nonExistentItem = item
            showingNonExistentAlert = true
            return
        }
        
        appState.switchToFile(item.fileURL)
        onOpenFile?(item.fileURL)
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundStyle(.blue)
                    .frame(height: 40)
                
                VStack(spacing: 4) {
                    Text(title)
                        .font(.system(size: 14, weight: .medium))
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
            }
            .frame(width: 120, height: 120)
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            if hovering {
                NSCursor.pointingHand.push()
            } else {
                NSCursor.pop()
            }
        }
    }
}

struct RecentFileRow: View {
    let item: HistoryManager.HistoryItem
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: item.isFileExists ? "doc.text" : "doc.text.badge.xmark")
                    .foregroundStyle(item.isFileExists ? .blue : .red)
                    .font(.system(size: 20))
                    .frame(width: 24)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.fileName)
                        .font(.system(size: 13))
                        .lineLimit(1)
                    
                    HStack(spacing: 4) {
                        Text(item.fileURL.deletingLastPathComponent().path)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)
                        
                        Text("•")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        
                        Text(item.formattedDate)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                Spacer()
                
                if !item.isFileExists {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                        .font(.caption)
                }
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(Color.secondary.opacity(0.05))
        .cornerRadius(8)
        .contextMenu {
            Button("在 Finder 中显示") {
                NSWorkspace.shared.activateFileViewerSelecting([item.fileURL])
            }
            .disabled(!item.isFileExists)
            
            Divider()
            
            Button("删除记录", role: .destructive) {
                HistoryManager.shared.removeItem(item)
            }
        }
    }
}

#Preview {
    WelcomeView()
        .environmentObject(AppState.shared)
}
