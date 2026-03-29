import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appState: AppState
    @State private var showPreview = true
    @State private var searchText = ""
    @State private var editorFontSize: CGFloat = 14
    @State private var showingSaveAlert = false
    @State private var pendingAction: (() -> Void)?
    
    var windowTitle: String {
        if let file = appState.currentFile {
            let name = file.lastPathComponent
            return appState.hasUnsavedChanges ? "\(name) ●" : name
        } else {
            return appState.hasUnsavedChanges ? "未命名 ●" : "未命名"
        }
    }
    
    var body: some View {
        NavigationSplitView {
            SidebarView(searchText: $searchText)
                .frame(minWidth: 200, idealWidth: 280)
        } content: {
            EditorView(text: Binding(
                get: { appState.documentText },
                set: { appState.updateText($0) }
            ), fontSize: $editorFontSize)
                .frame(minWidth: 400)
        } detail: {
            if showPreview {
                PreviewView(markdown: appState.documentText)
                    .frame(minWidth: 400)
            }
        }
        .toolbar {
            ToolbarView(showPreview: $showPreview, fontSize: $editorFontSize)
        }
        .frame(minWidth: 1000, minHeight: 600)
        .navigationTitle(windowTitle)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.willCloseNotification)) { _ in
            // 窗口关闭时检查未保存更改
            if appState.hasUnsavedChanges {
                // 阻止关闭，显示确认对话框
                let _ = appState.checkUnsavedChangesBeforeAction {}
            }
        }
    }
}
