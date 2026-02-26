import AppKit
import ApplicationServices

struct AccessibilityInserter {
    static func insert(_ text: String, into app: NSRunningApplication) -> Bool {
        let pid = app.processIdentifier
        let appElement = AXUIElementCreateApplication(pid)

        var focusedElement: AnyObject?
        let result = AXUIElementCopyAttributeValue(appElement, kAXFocusedUIElementAttribute as CFString, &focusedElement)

        guard result == .success, let element = focusedElement else {
            NSLog("[AX] Failed to get focused element for %@ (pid %d): error %d",
                  app.localizedName ?? "?", pid, result.rawValue)
            return false
        }

        let axElement = element as! AXUIElement

        // Get the role of the focused element for debugging
        var role: AnyObject?
        AXUIElementCopyAttributeValue(axElement, kAXRoleAttribute as CFString, &role)
        NSLog("[AX] Focused element role: %@", (role as? String) ?? "unknown")

        // Method 1: Replace selected text (works at cursor position)
        var selectedRange: AnyObject?
        let rangeResult = AXUIElementCopyAttributeValue(axElement, kAXSelectedTextRangeAttribute as CFString, &selectedRange)

        if rangeResult == .success {
            let setResult = AXUIElementSetAttributeValue(axElement, kAXSelectedTextAttribute as CFString, text as CFTypeRef)
            if setResult == .success {
                NSLog("[AX] Inserted via kAXSelectedTextAttribute")
                return true
            }
            NSLog("[AX] kAXSelectedTextAttribute set failed: %d", setResult.rawValue)
        } else {
            NSLog("[AX] kAXSelectedTextRangeAttribute not available: %d", rangeResult.rawValue)
        }

        // Method 2: Append to value
        var currentValue: AnyObject?
        let valueResult = AXUIElementCopyAttributeValue(axElement, kAXValueAttribute as CFString, &currentValue)

        if valueResult == .success, let currentString = currentValue as? String {
            let newValue = currentString + text
            let setResult = AXUIElementSetAttributeValue(axElement, kAXValueAttribute as CFString, newValue as CFTypeRef)
            if setResult == .success {
                NSLog("[AX] Inserted via kAXValueAttribute append")
                return true
            }
            NSLog("[AX] kAXValueAttribute set failed: %d", setResult.rawValue)
        } else {
            NSLog("[AX] kAXValueAttribute not available: %d", valueResult.rawValue)
        }

        NSLog("[AX] All insertion methods failed for %@", app.localizedName ?? "?")
        return false
    }
}
