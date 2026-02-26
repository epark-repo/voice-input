import AppKit

enum TextInsertionMethod {
    case accessibility
    case clipboard
}

struct AppDetector {
    // Apps known to work reliably with AX API text insertion
    // Everything else uses clipboard (⌘V) which works universally
    private static let accessibilityApps: Set<String> = [
        "com.apple.TextEdit",
    ]

    static func preferredMethod(for app: NSRunningApplication?) -> TextInsertionMethod {
        guard let bundleID = app?.bundleIdentifier else {
            return .clipboard
        }

        if accessibilityApps.contains(bundleID) {
            return .accessibility
        }

        // Default to clipboard — works for Terminal, Notes, Electron apps, browsers, etc.
        return .clipboard
    }
}
