import AppKit
import Combine
import AVFoundation
import UserNotifications

enum RecordingState {
    case idle
    case recording
    case processing
}

@MainActor
final class AppState: ObservableObject {
    static let shared = AppState()

    @Published var recordingState: RecordingState = .idle
    @Published var lastTranscription: String = ""
    @Published var errorMessage: String?

    private let audioFileRecorder = AudioFileRecorder()
    private let whisperManager = WhisperManager()
    private var targetApp: NSRunningApplication?

    private init() {}

    func toggleRecording() {
        NSLog("[AppState] toggleRecording called, current state: \(recordingState)")
        switch recordingState {
        case .idle:
            startRecording()
        case .recording:
            stopAndProcess()
        case .processing:
            break
        }
    }

    private func startRecording() {
        errorMessage = nil

        Task {
            let micPermission = await PermissionManager.shared.requestMicrophonePermission()
            guard micPermission else {
                handleError("Microphone permission denied. Grant in System Settings > Privacy & Security > Microphone.")
                return
            }

            if !WhisperManager.isAvailable() {
                handleError("Whisper not installed. Run: make setup-whisper")
                return
            }

            // Save currently focused app before anything
            targetApp = NSWorkspace.shared.frontmostApplication
            NSLog("[AppState] Target app: \(targetApp?.localizedName ?? "none") (\(targetApp?.bundleIdentifier ?? "?"))")

            recordingState = .recording
            lastTranscription = ""

            guard audioFileRecorder.startRecording() != nil else {
                handleError("Failed to start audio recording.")
                recordingState = .idle
                return
            }
            NSLog("[AppState] Recording started")
        }
    }

    private func stopAndProcess() {
        recordingState = .processing
        NSLog("[AppState] Stopping recognition...")

        guard let audioURL = audioFileRecorder.stopRecording() else {
            NSLog("[AppState] No audio file recorded")
            finishProcessing()
            return
        }

        let language = SettingsManager.shared.selectedLanguage.whisperCode
        NSLog("[AppState] Whisper transcribing \(audioURL.lastPathComponent), language: \(language)")

        Task {
            let text = await whisperManager.transcribe(audioFile: audioURL, language: language)
            let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            if !trimmed.isEmpty {
                NSLog("[AppState] Whisper result: \(trimmed)")
                insertText(trimmed)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
                    self?.finishProcessing()
                }
            } else {
                NSLog("[AppState] Whisper: no text transcribed")
                finishProcessing()
            }
        }
    }

    func finishProcessing() {
        recordingState = .idle
        NSLog("[AppState] Back to idle")
    }

    func stopRecording() {
        audioFileRecorder.stopRecording()
        recordingState = .idle
    }

    private func insertText(_ text: String) {
        guard !text.isEmpty else { return }
        TextInsertionManager.shared.insertText(text, targetApp: targetApp)
    }

    // MARK: - Error Handling

    private func handleError(_ message: String) {
        NSLog("[Error] \(message)")
        errorMessage = message
        showNotification(message)
    }

    private func showNotification(_ message: String) {
        let content = UNMutableNotificationContent()
        content.title = "Voice Input"
        content.body = message
        content.sound = .default

        let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
        UNUserNotificationCenter.current().add(request)
    }
}
