import Foundation

enum SpeechLanguage: String, CaseIterable, Identifiable {
    case auto = "auto"
    case english = "en-US"
    case korean = "ko-KR"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .auto: return "Auto (한영 혼합)"
        case .english: return "English (US)"
        case .korean: return "한국어"
        }
    }

    /// Language code for whisper.cpp CLI `-l` flag
    var whisperCode: String {
        switch self {
        case .auto: return "auto"
        case .english: return "en"
        case .korean: return "ko"
        }
    }
}
