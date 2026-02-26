import SwiftUI
import KeyboardShortcuts

struct ShortcutSettingsView: View {
    var body: some View {
        Form {
            HStack {
                Text("Toggle Recording:")
                KeyboardShortcuts.Recorder(for: .toggleRecording)
            }
            Text("Default: ⌃⌥S")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(width: 300)
    }
}
