import AppKit

@MainActor
final class TextInsertionManager {
    static let shared = TextInsertionManager()

    private init() {}

    func insertText(_ text: String, targetApp: NSRunningApplication?) {
        guard !text.isEmpty else { return }

        NSLog("[TextInsertion] Will insert %d chars into %@ (%@)",
              text.count,
              targetApp?.localizedName ?? "unknown",
              targetApp?.bundleIdentifier ?? "?")

        // Re-activate the target app, then insert after it's in front
        if let app = targetApp {
            app.activate()
            NSLog("[TextInsertion] Activated target app, waiting for focus...")
        }

        // Wait for the target app to actually come to front, then insert
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
            self?.performInsertion(text: text, targetApp: targetApp)
        }
    }

    private func performInsertion(text: String, targetApp: NSRunningApplication?) {
        let method = AppDetector.preferredMethod(for: targetApp)
        NSLog("[TextInsertion] Method: \(method), frontmost: \(NSWorkspace.shared.frontmostApplication?.localizedName ?? "?")")

        switch method {
        case .accessibility:
            if let app = targetApp, AccessibilityInserter.insert(text, into: app) {
                NSLog("[TextInsertion] Inserted via Accessibility API")
            } else {
                NSLog("[TextInsertion] AX failed, falling back to clipboard")
                ClipboardInserter.insert(text)
            }
        case .clipboard:
            ClipboardInserter.insert(text)
        }
    }
}
