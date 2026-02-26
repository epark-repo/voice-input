import Foundation

@MainActor
final class SettingsManager: ObservableObject {
    static let shared = SettingsManager()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let language = "selectedLanguage"
        static let launchAtLogin = "launchAtLogin"
    }

    @Published var selectedLanguage: SpeechLanguage {
        didSet {
            defaults.set(selectedLanguage.rawValue, forKey: Keys.language)
        }
    }

    @Published var launchAtLogin: Bool {
        didSet {
            defaults.set(launchAtLogin, forKey: Keys.launchAtLogin)
        }
    }

    private init() {
        let langRaw = defaults.string(forKey: Keys.language) ?? SpeechLanguage.auto.rawValue
        self.selectedLanguage = SpeechLanguage(rawValue: langRaw) ?? .auto
        self.launchAtLogin = defaults.bool(forKey: Keys.launchAtLogin)
    }
}
