import SwiftUI
import AppKit

struct MenuBarView: View {
    @EnvironmentObject private var state: AppState
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button(action: state.captureFromClipboard) {
                Label(state.isProcessing ? "取り込み中…" : "今すぐ取り込む",
                      systemImage: "tray.and.arrow.down.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(state.isProcessing)

            Text(state.lastStatus)
            Text(state.hotKeyRegistered ? "⌥⌘C でも取り込めます" : "⌥⌘C を登録できませんでした")
                .font(.caption)
                .foregroundStyle(.secondary)
            if let reason = state.modelAvailabilityMessage {
                Text(reason + " 分類なしで保存します。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Divider()
            Button("出力フォルダを開く", action: state.openFolder)
            HStack {
                Button("設定を開く…") {
                    NSApp.activate(ignoringOtherApps: true)
                    openSettings()
                }
                Spacer()
                Button("終了") { NSApplication.shared.terminate(nil) }
            }
        }
        .padding()
        .frame(width: 320)
        .onAppear { state.refreshAvailability() }
    }
}
