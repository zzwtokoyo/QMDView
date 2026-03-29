import SwiftUI

struct SidebarView: View {
    @EnvironmentObject var appState: AppState
    @Binding var searchText: String
    @StateObject private var historyManager = HistoryManager.shared
    @State private var showingClearHistoryConfirmation = false
    @State private var showingNonExistentFileAlert = false
    @State private var nonExistentItem: HistoryManager.HistoryItem?
    
    var filteredFiles: [URL] {
        if searchText.isEmpty {
            return appState.markdownFiles
        } else {
            return appState.markdownFiles.filter { $0.lastPathComponent.localizedCaseInsensitiveContains(searchText) }
        }
    }
    
    var filteredHistory: [HistoryManager.HistoryItem] {
        if searchText.isEmpty {
            return historyManager.historyItems
        } else {
            return historyManager.historyItems.filter { 
                $0.fileName.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Search field
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("搜索文件...", text: $searchText)
                    .textFieldStyle(.plain)
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                }
            }
            .padding(8)
            .background(Color.secondary.opacity(0.1))
            .cornerRadius(8)
            .padding(.horizontal, 12)
            .padding(.top, 12)
            
            Divider()
                .padding(.vertical, 8)
            
            // File list
            List {
                // 工作区部分
                Section {
                    Button(action: openFolder) {
                        HStack {
                            Image(systemName: "folder.badge.plus")
                                .foregroundStyle(.blue)
                            Text(appState.currentFolder?.lastPathComponent ?? "打开文件夹...")
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(appState.currentFolder == nil ? .secondary : .primary)
                    
                    if appState.currentFolder != nil {
                        Button(action: { 
                            appState.currentFolder = nil
                            appState.markdownFiles = []
                        }) {
                            HStack {
                                Image(systemName: "eject")
                                    .foregroundStyle(.secondary)
                                Text("关闭文件夹")
                            }
                        }
                        .buttonStyle(.plain)
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    }
                } header: {
                    Text("工作区")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                // 当前文件夹的 Markdown 文件
                if !filteredFiles.isEmpty {
                    Section {
                        ForEach(filteredFiles, id: \.self) { file in
                            fileRow(file)
                        }
                    } header: {
                        Text("Markdown 文件")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                
                // 历史记录
                if !filteredHistory.isEmpty {
                    Section {
                        ForEach(filteredHistory) { item in
                            historyRow(item)
                        }
                        .onDelete(perform: deleteHistoryItems)
                    } header: {
                        HStack {
                            Text("最近打开")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Menu {
                                Button("清理已删除的文件", action: clearNonExistentFiles)
                                Button("清空历史记录", action: { showingClearHistoryConfirmation = true })
                            } label: {
                                Image(systemName: "ellipsis.circle")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .listStyle(.sidebar)
            
            if let folder = appState.currentFolder {
                Divider()
                HStack {
                    Image(systemName: "folder")
                        .foregroundStyle(.secondary)
                        .font(.caption)
                    Text(folder.path)
                        .font(.caption)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
            
            // 自动保存状态
            if appState.isAutoSaveEnabled {
                Divider()
                HStack {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundStyle(.green)
                        .font(.caption)
                    Text("自动保存已启用")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
            }
        }
        .alert("文件不存在", isPresented: $showingNonExistentFileAlert, presenting: nonExistentItem) { item in
            Button("取消", role: .cancel) { }
            Button("删除记录", role: .destructive) {
                historyManager.removeItem(item)
            }
        } message: { item in
            Text("文件「\(item.fileName)」已被删除或移动。是否从历史记录中删除该条目？")
        }
        .alert("确认清空", isPresented: $showingClearHistoryConfirmation) {
            Button("取消", role: .cancel) { }
            Button("清空", role: .destructive) {
                historyManager.clearHistory()
            }
        } message: {
            Text("确定要清空所有历史记录吗？此操作不可撤销。")
        }
    }
    
    private func fileRow(_ file: URL) -> some View {
        Button(action: { openFile(file) }) {
            HStack {
                Image(systemName: "doc.text")
                    .foregroundStyle(.secondary)
                Text(file.lastPathComponent)
                    .lineLimit(1)
                Spacer()
                if appState.currentFile == file {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
        }
        .buttonStyle(.plain)
        .tag(file)
        .help(file.path)
        .background(appState.currentFile == file ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(4)
    }
    
    private func historyRow(_ item: HistoryManager.HistoryItem) -> some View {
        Button(action: { openHistoryItem(item) }) {
            HStack {
                Image(systemName: item.isFileExists ? "doc.text" : "doc.text.badge.xmark")
                    .foregroundStyle(item.isFileExists ? Color.secondary : Color.red)
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.fileName)
                        .lineLimit(1)
                    Text(item.formattedDate)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if appState.currentFile == item.fileURL {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
                if !item.isFileExists {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundStyle(.orange)
                        .font(.caption)
                }
            }
        }
        .buttonStyle(.plain)
        .help(item.fileURL.path)
        .background(appState.currentFile == item.fileURL ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(4)
    }
    
    private func openFolder() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.prompt = "选择"
        panel.message = "选择一个包含 Markdown 文件的文件夹"
        
        panel.beginSheetModal(for: NSApp.mainWindow!) { result in
            if result == .OK, let url = panel.url {
                appState.openFolderWithConfirmation(url)
            }
        }
    }
    
    private func openFile(_ file: URL) {
        // 检查是否需要保存当前文件
        appState.switchToFile(file)
    }
    
    private func openHistoryItem(_ item: HistoryManager.HistoryItem) {
        if !item.isFileExists {
            nonExistentItem = item
            showingNonExistentFileAlert = true
            return
        }
        
        appState.switchToFile(item.fileURL)
    }
    
    private func deleteHistoryItems(at indexSet: IndexSet) {
        historyManager.removeItem(at: indexSet)
    }
    
    private func clearNonExistentFiles() {
        historyManager.clearNonExistentFiles()
    }
}

#Preview {
    SidebarView(searchText: .constant(""))
        .frame(width: 250, height: 600)
        .environmentObject(AppState.shared)
}
