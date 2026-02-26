import AppKit

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarManager: MenuBarManager?
    private var hotKeyManager: HotKeyManager?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Redirect stderr to log file for debugging
        let logPath = "/tmp/vi_stderr.log"
        freopen(logPath, "w", stderr)
        NSLog("[App] VoiceInput started, logging to \(logPath)")

        menuBarManager = MenuBarManager()
        menuBarManager?.setup()

        hotKeyManager = HotKeyManager()
        hotKeyManager?.setup()

        Task {
            let permissions = await PermissionManager.shared.requestAllPermissions()
            NSLog("[Permissions] Microphone: \(permissions.microphone), Accessibility: \(permissions.accessibility)")
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        return false
    }
}
