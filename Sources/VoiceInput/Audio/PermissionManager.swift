import AVFoundation
import AppKit

@MainActor
final class PermissionManager {
    static let shared = PermissionManager()

    private init() {}

    func requestMicrophonePermission() async -> Bool {
        let status = AVCaptureDevice.authorizationStatus(for: .audio)
        switch status {
        case .authorized:
            return true
        case .notDetermined:
            return await AVCaptureDevice.requestAccess(for: .audio)
        case .denied, .restricted:
            return false
        @unknown default:
            return false
        }
    }

    func checkAccessibilityPermission() -> Bool {
        let trusted = AXIsProcessTrusted()
        if !trusted {
            // Prompt user to grant accessibility
            let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            AXIsProcessTrustedWithOptions(options)
        }
        return trusted
    }

    func requestAllPermissions() async -> (microphone: Bool, accessibility: Bool) {
        let mic = await requestMicrophonePermission()
        let ax = checkAccessibilityPermission()
        return (mic, ax)
    }
}
