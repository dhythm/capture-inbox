import SwiftUI
import AppKit

struct SettingsView: View {
    @EnvironmentObject private var state: AppState

    var body: some View {
        Form {
            Section("出力フォルダ") {
                Text(state.outputFolderPath).textSelection(.enabled)
                Button("フォルダを選ぶ…") {
                    let panel = NSOpenPanel()
                    panel.canChooseDirectories = true
                    panel.canChooseFiles = false
                    panel.canCreateDirectories = true
                    panel.allowsMultipleSelection = false
                    if panel.runModal() == .OK, let url = panel.url {
                        state.outputFolderPath = url.path
                    }
                }
            }
            Section("ホットキー") {
                Text("⌥⌘C（v1 では変更不可）")
                if !state.hotKeyRegistered { Text("登録できませんでした") }
            }
            Section("Foundation Models") {
                Text(state.modelAvailabilityMessage ?? "利用できます")
            }
        }
        .formStyle(.grouped)
        .frame(width: 480, height: 400)
        .onAppear { state.refreshAvailability() }
    }
}
