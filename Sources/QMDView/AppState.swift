import SwiftUI
import UniformTypeIdentifiers

@MainActor
class AppState: ObservableObject {
    static let shared = AppState()
    
    @Published var currentFile: URL?
    @Published var documentText: String = ""
    @Published var hasUnsavedChanges = false
    @Published var currentFolder: URL?
    @Published var markdownFiles: [URL] = []
    @Published var isAutoSaveEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isAutoSaveEnabled, forKey: "isAutoSaveEnabled")
            if isAutoSaveEnabled {
                startAutoSave()
            } else {
                stopAutoSave()
            }
        }
    }
    
    private var originalText: String = ""
    private var autoSaveTimer: Timer?
    private let autoSaveInterval: TimeInterval = 60 // 60秒
    
    init() {
        self.isAutoSaveEnabled = UserDefaults.standard.bool(forKey: "isAutoSaveEnabled")
        if self.isAutoSaveEnabled {
            startAutoSave()
        }
    }
    
    func loadFile(_ url: URL, completion: (() -> Void)? = nil) {
        do {
            let data = try Data(contentsOf: url)
            if let text = String(data: data, encoding: .utf8) {
                self.currentFile = url
                self.documentText = text
                self.originalText = text
                self.hasUnsavedChanges = false
                HistoryManager.shared.addFile(url)
                completion?()
            }
        } catch {
            print("Failed to load file: \(error)")
        }
    }
    
    func createNewDocument() {
        currentFile = nil
        documentText = "# 新文档\n\n在这里开始编写 Markdown..."
        originalText = documentText
        hasUnsavedChanges = false
    }
    
    func saveDocument(completion: (() -> Void)? = nil) {
        guard let url = currentFile else {
            saveAs(completion: completion)
            return
        }
        
        do {
            let data = documentText.data(using: .utf8)!
            try data.write(to: url)
            originalText = documentText
            hasUnsavedChanges = false
            completion?()
        } catch {
            print("Failed to save file: \(error)")
        }
    }
    
    func saveAs(completion: (() -> Void)? = nil) {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.plainText, .markdown]
        panel.nameFieldStringValue = currentFile?.lastPathComponent ?? "untitled.md"
        
        panel.beginSheetModal(for: NSApp.mainWindow!) { result in
            if result == .OK, let url = panel.url {
                self.currentFile = url
                self.saveDocument(completion: completion)
                HistoryManager.shared.addFile(url)
            }
        }
    }
    
    func updateText(_ newText: String) {
        documentText = newText
        hasUnsavedChanges = (documentText != originalText)
    }
    
    func openFolder(_ url: URL) {
        currentFolder = url
        loadMarkdownFiles(from: url)
    }
    
    /// 检查是否有未保存的更改，如果有则显示确认对话框
    /// - Returns: true 表示可以继续操作（已保存或用户选择放弃），false 表示用户取消
    func checkUnsavedChangesBeforeAction(action: @escaping () -> Void) -> Bool {
        guard hasUnsavedChanges else {
            action()
            return true
        }
        
        let alert = NSAlert()
        alert.messageText = "保存更改?"
        alert.informativeText = "文件「\(currentFile?.lastPathComponent ?? "未命名")」有未保存的更改。要保存吗?"
        alert.alertStyle = .warning
        
        alert.addButton(withTitle: "保存")
        alert.addButton(withTitle: "不保存")
        alert.addButton(withTitle: "取消")
        
        let response = alert.runModal()
        
        switch response {
        case .alertFirstButtonReturn: // 保存
            saveDocument {
                action()
            }
            return true
        case .alertSecondButtonReturn: // 不保存
            // 恢复原始文本
            documentText = originalText
            hasUnsavedChanges = false
            action()
            return true
        default: // 取消
            return false
        }
    }
    
    /// 切换到另一个文件，带保存确认
    func switchToFile(_ url: URL) {
        let _ = checkUnsavedChangesBeforeAction {
            self.loadFile(url)
        }
    }
    
    /// 创建新文档，带保存确认
    func createNewDocumentWithConfirmation() {
        let _ = checkUnsavedChangesBeforeAction {
            self.createNewDocument()
        }
    }
    
    /// 打开文件夹，带保存确认
    func openFolderWithConfirmation(_ url: URL) {
        let _ = checkUnsavedChangesBeforeAction {
            self.openFolder(url)
        }
    }
    
    /// 关闭应用时检查未保存更改
    func shouldTerminate() -> Bool {
        return checkUnsavedChangesBeforeAction {
            NSApp.terminate(nil)
        }
    }
    
    // MARK: - Auto Save
    
    private func startAutoSave() {
        stopAutoSave()
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: autoSaveInterval, repeats: true) { _ in
            Task { @MainActor in
                self.performAutoSave()
            }
        }
    }
    
    private func stopAutoSave() {
        autoSaveTimer?.invalidate()
        autoSaveTimer = nil
    }
    
    private func performAutoSave() {
        guard isAutoSaveEnabled && hasUnsavedChanges && currentFile != nil else { return }
        
        saveDocument {
            print("Auto saved: \(self.currentFile?.lastPathComponent ?? "unknown")")
        }
    }
    
    func cleanup() {
        stopAutoSave()
    }
    
    private func loadMarkdownFiles(from folder: URL) {
        Task {
            let fileManager = FileManager.default
            let keys: [URLResourceKey] = [.isRegularFileKey, .nameKey]
            
            guard let enumerator = fileManager.enumerator(
                at: folder,
                includingPropertiesForKeys: keys,
                options: [.skipsHiddenFiles]
            ) else {
                await MainActor.run {
                    markdownFiles = []
                }
                return
            }
            
            var files: [URL] = []
            for case let fileURL as URL in enumerator {
                if fileURL.pathExtension.lowercased() == "md" ||
                   fileURL.pathExtension.lowercased() == "markdown" {
                    files.append(fileURL)
                }
            }
            
            files.sort { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
            
            await MainActor.run {
                markdownFiles = files
            }
        }
    }
}
