import SwiftUI

struct GeneralSettingsView: View {
    @ObservedObject private var settings = SettingsManager.shared

    var body: some View {
        Form {
            if !WhisperManager.isAvailable() {
                Text("Whisper not installed. Run: make setup-whisper")
                    .font(.caption)
                    .foregroundColor(.red)
            }

            Picker("Language:", selection: $settings.selectedLanguage) {
                ForEach(SpeechLanguage.allCases) { language in
                    Text(language.displayName).tag(language)
                }
            }
            .pickerStyle(.menu)

            Toggle("Launch at Login", isOn: $settings.launchAtLogin)
        }
        .padding()
        .frame(width: 300)
    }
}
