import KeyboardShortcuts
import AppKit

extension KeyboardShortcuts.Name {
    // Default: ⌃⌥S — less likely to conflict with other apps
    static let toggleRecording = Self("toggleRecording", default: .init(.s, modifiers: [.control, .option]))
}

@MainActor
final class HotKeyManager {
    private let appState = AppState.shared

    func setup() {
        KeyboardShortcuts.onKeyUp(for: .toggleRecording) { [weak self] in
            NSLog("[HotKey] Toggle recording triggered")
            self?.appState.toggleRecording()
        }
        NSLog("[HotKey] Registered shortcut: \(KeyboardShortcuts.getShortcut(for: .toggleRecording).map { "\($0)" } ?? "none")")
    }
}
