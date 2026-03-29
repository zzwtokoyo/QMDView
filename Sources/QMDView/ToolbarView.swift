import SwiftUI

struct ToolbarView: ToolbarContent {
    @EnvironmentObject var appState: AppState
    @Binding var showPreview: Bool
    @Binding var fontSize: CGFloat
    
    var body: some ToolbarContent {
        ToolbarItemGroup(placement: .navigation) {
            Button(action: { appState.createNewDocumentWithConfirmation() }) {
                Image(systemName: "doc.badge.plus")
            }
            .help("新建文件 (Cmd+N)")
            
            Button(action: { openFolder() }) {
                Image(systemName: "folder")
            }
            .help("打开文件夹 (Cmd+Shift+O)")
            
            Button(action: { openFile() }) {
                Image(systemName: "doc.text")
            }
            .help("打开文件 (Cmd+O)")
        }
        
        ToolbarItemGroup(placement: .principal) {
            Picker("视图模式", selection: $showPreview) {
                Image(systemName: "square.and.pencil")
                    .tag(false)
                Image(systemName: "doc.text.magnifyingglass")
                    .tag(true)
            }
            .pickerStyle(.segmented)
            .help("切换预览")
        }
        
        ToolbarItemGroup(placement: .primaryAction) {
            Button(action: { appState.saveDocument() }) {
                Image(systemName: appState.hasUnsavedChanges ? "square.and.arrow.down.fill" : "square.and.arrow.down")
            }
            .help("保存 (Cmd+S)")
            .disabled(!appState.hasUnsavedChanges && appState.currentFile != nil)
            
            // 自动保存指示器
            if appState.isAutoSaveEnabled {
                Image(systemName: "clock.badge.checkmark")
                    .foregroundStyle(.green)
                    .help("自动保存已启用")
            }
            
            Menu {
                Button("导出为 HTML") {
                    // Export HTML
                }
                Button("导出为 PDF") {
                    // Export PDF
                }
                Divider()
                Button("分享") {
                    // Share
                }
            } label: {
                Image(systemName: "square.and.arrow.up")
            }
            .help("导出")
            
            Menu {
                Button(action: { fontSize = max(10, fontSize - 2) }) {
                    Label("减小字体", systemImage: "textformat.size.smaller")
                }
                Button(action: { fontSize = 14 }) {
                    Label("默认字体", systemImage: "textformat.size")
                }
                Button(action: { fontSize = min(24, fontSize + 2) }) {
                    Label("增大字体", systemImage: "textformat.size.larger")
                }
            } label: {
                Image(systemName: "textformat.size")
            }
            .help("字体大小")
        }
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
    
    private func openFile() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.prompt = "打开"
        panel.message = "选择一个 Markdown 文件"
        panel.allowedContentTypes = [.plainText, .markdown]
        
        panel.beginSheetModal(for: NSApp.mainWindow!) { result in
            if result == .OK, let url = panel.url {
                appState.switchToFile(url)
            }
        }
    }
}
