import SwiftUI

@main
struct QMDViewApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var appState = AppState.shared
    
    var body: some Scene {
        WindowGroup {
            MainView()
                .environmentObject(appState)
        }
        .windowResizability(.contentSize)
        .defaultSize(width: 1200, height: 800)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("新建") {
                    appState.createNewDocumentWithConfirmation()
                }
                .keyboardShortcut("n", modifiers: .command)
                
                Button("打开...") {
                    openFile()
                }
                .keyboardShortcut("o", modifiers: .command)
                
                Button("打开文件夹...") {
                    openFolder()
                }
                .keyboardShortcut("o", modifiers: [.command, .shift])
            }
            
            CommandGroup(replacing: .saveItem) {
                Button("保存") {
                    appState.saveDocument()
                }
                .keyboardShortcut("s", modifiers: .command)
                
                Button("另存为...") {
                    appState.saveAs()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])
            }
            
            CommandGroup(replacing: .help) {
                Button("QMDView Help") {
                    // Open help
                }
                .keyboardShortcut("?", modifiers: .command)
            }
        }
        
        Settings {
            SettingsView()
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
                appState.switchToFile(url)
            }
        }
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
            }
        }
    }
}

struct MainView: View {
    @EnvironmentObject var appState: AppState
    @State private var showWelcome = true
    
    var body: some View {
        Group {
            if showWelcome && appState.currentFile == nil && !hasContent() {
                WelcomeViewWrapper(showWelcome: $showWelcome)
                    .frame(width: 600, height: 600)
            } else {
                ContentView()
                    .frame(minWidth: 1000, minHeight: 600)
            }
        }
    }
    
    private func hasContent() -> Bool {
        // 检查是否有实际内容（不是默认的新文档文本）
        let defaultText = "# 新文档\n\n在这里开始编写 Markdown..."
        return appState.documentText != defaultText && !appState.documentText.isEmpty
    }
}

struct WelcomeViewWrapper: View {
    @Binding var showWelcome: Bool
    @EnvironmentObject var appState: AppState
    
    var body: some View {
        WelcomeView(onOpenFile: { file in
            // 文件已通过 switchToFile 加载
            showWelcome = false
        }, onNewDocument: {
            showWelcome = false
        })
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return true
    }
    
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        // 检查未保存更改
        if AppState.shared.hasUnsavedChanges {
            let alert = NSAlert()
            alert.messageText = "保存更改?"
            alert.informativeText = "有未保存的更改。要保存吗?"
            alert.alertStyle = .warning
            
            alert.addButton(withTitle: "保存")
            alert.addButton(withTitle: "不保存")
            alert.addButton(withTitle: "取消")
            
            let response = alert.runModal()
            
            switch response {
            case .alertFirstButtonReturn: // 保存
                AppState.shared.saveDocument {
                    NSApp.reply(toApplicationShouldTerminate: true)
                }
                return .terminateLater // 等待保存完成
                
            case .alertSecondButtonReturn: // 不保存
                return .terminateNow
                
            default: // 取消
                return .terminateCancel
            }
        }
        return .terminateNow
    }
    
    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            AppState.shared.loadFile(url)
        }
    }
}
