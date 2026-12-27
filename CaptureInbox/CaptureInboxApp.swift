import SwiftUI

@main
struct CaptureInboxApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("Capture Inbox", systemImage: "tray.and.arrow.down.fill") {
            MenuBarView().environmentObject(AppState.shared)
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView().environmentObject(AppState.shared)
        }
    }
}
