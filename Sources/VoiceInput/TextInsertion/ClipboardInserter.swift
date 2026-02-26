import AppKit
import Carbon

struct ClipboardInserter {
    static func insert(_ text: String) {
        // Check Accessibility permission — required for CGEvent ⌘V
        let axTrusted = AXIsProcessTrusted()
        NSLog("[Clipboard] Accessibility trusted: %@", axTrusted ? "YES" : "NO")
        if !axTrusted {
            NSLog("[Clipboard] WARNING: ⌘V will fail without Accessibility permission. Add VoiceInput in System Settings > Privacy & Security > Accessibility")
            // Prompt the system dialog
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            AXIsProcessTrustedWithOptions(options)
        }

        // Save current clipboard contents
        let pasteboard = NSPasteboard.general
        let oldContents = pasteboard.string(forType: .string)
        let oldChangeCount = pasteboard.changeCount

        // Set new text to clipboard
        pasteboard.clearContents()
        let success = pasteboard.setString(text, forType: .string)
        NSLog("[Clipboard] Set text to clipboard: %@, changeCount: %d -> %d",
              success ? "YES" : "NO", oldChangeCount, pasteboard.changeCount)

        // Wait a bit for clipboard to settle, then paste
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            simulatePaste()

            // Restore previous clipboard after paste completes
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                pasteboard.clearContents()
                if let old = oldContents {
                    pasteboard.setString(old, forType: .string)
                }
                NSLog("[Clipboard] Restored previous clipboard")
            }
        }
    }

    private static func simulatePaste() {
        let source = CGEventSource(stateID: .hidSystemState)
        guard source != nil else {
            NSLog("[Clipboard] ERROR: Failed to create CGEventSource")
            return
        }

        let keyDown = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: source, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: false)

        guard let down = keyDown, let up = keyUp else {
            NSLog("[Clipboard] ERROR: Failed to create CGEvent for ⌘V")
            return
        }

        down.flags = .maskCommand
        up.flags = .maskCommand

        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
        NSLog("[Clipboard] Posted ⌘V keystroke (AX trusted: %@)", AXIsProcessTrusted() ? "YES" : "NO")
    }
}
