import AVFoundation
import Foundation

@MainActor
final class AudioCaptureManager {
    private let audioEngine = AVAudioEngine()
    private var isRunning = false

    var audioBufferHandler: ((AVAudioPCMBuffer, AVAudioTime) -> Void)?

    var inputNode: AVAudioInputNode {
        audioEngine.inputNode
    }

    var inputFormat: AVAudioFormat {
        audioEngine.inputNode.outputFormat(forBus: 0)
    }

    func startCapture() throws {
        guard !isRunning else { return }

        let inputNode = audioEngine.inputNode
        let recordingFormat = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, time in
            self?.audioBufferHandler?(buffer, time)
        }

        audioEngine.prepare()
        try audioEngine.start()
        isRunning = true
        NSLog("[AudioCapture] Started capturing audio")
    }

    func stopCapture() {
        guard isRunning else { return }

        audioEngine.inputNode.removeTap(onBus: 0)
        audioEngine.stop()
        isRunning = false
        NSLog("[AudioCapture] Stopped capturing audio")
    }
}
