import SwiftUI

struct SettingsView: View {
    @StateObject private var appState = AppState.shared
    @AppStorage("editorFontSize") private var fontSize: Double = 14
    @AppStorage("showLineNumbers") private var showLineNumbers: Bool = true
    @AppStorage("editorTheme") private var editorTheme: String = "system"
    
    var body: some View {
        TabView {
            // 通用设置
            Form {
                Section("自动保存") {
                    Toggle("启用自动保存", isOn: $appState.isAutoSaveEnabled)
                    
                    if appState.isAutoSaveEnabled {
                        HStack {
                            Text("每 60 秒自动保存一次")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                        }
                    }
                    
                    Text("自动保存会在后台保存当前文件，不会影响您的编辑。关闭自动保存后，您需要手动保存文件。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                Section("编辑器") {
                    HStack {
                        Text("字体大小")
                        Spacer()
                        Slider(value: $fontSize, in: 10...24, step: 1) {
                            Text("\(Int(fontSize))pt")
                        }
                        Text("\(Int(fontSize))pt")
                            .foregroundStyle(.secondary)
                            .frame(width: 40)
                    }
                    
                    Toggle("显示行号", isOn: $showLineNumbers)
                    
                    Picker("主题", selection: $editorTheme) {
                        Text("跟随系统").tag("system")
                        Text("浅色").tag("light")
                        Text("深色").tag("dark")
                    }
                }
            }
            .tabItem {
                Label("通用", systemImage: "gear")
            }
            
            // 预览设置
            Form {
                Section("预览") {
                    Toggle("实时预览", isOn: .constant(true))
                        .disabled(true)
                    
                    Text("预览会实时反映您的编辑内容。")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .tabItem {
                Label("预览", systemImage: "eye")
            }
            
            // 关于
            VStack(spacing: 20) {
                Image(systemName: "doc.text.magnifyingglass")
                    .font(.system(size: 64))
                    .foregroundStyle(.blue)
                
                Text("QMDView")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text("版本 1.0")
                    .foregroundStyle(.secondary)
                
                Text("一个简洁的 Markdown 编辑器")
                    .foregroundStyle(.secondary)
                
                Spacer()
            }
            .padding()
            .tabItem {
                Label("关于", systemImage: "info.circle")
            }
        }
        .frame(width: 450, height: 350)
    }
}

#Preview {
    SettingsView()
}
