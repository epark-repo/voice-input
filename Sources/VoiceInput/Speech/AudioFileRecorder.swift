import AVFoundation

@MainActor
final class AudioFileRecorder {
    private var audioEngine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var recordingURL: URL?

    func startRecording() -> URL? {
        stopRecording()

        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("voiceinput_\(UUID().uuidString).caf")

        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        guard format.sampleRate > 0 else {
            NSLog("[Recorder] ERROR: Invalid audio format (sampleRate=0)")
            return nil
        }

        do {
            audioFile = try AVAudioFile(forWriting: url, settings: format.settings)
        } catch {
            NSLog("[Recorder] ERROR: Failed to create audio file: \(error)")
            return nil
        }

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: format) { [weak self] buffer, _ in
            do {
                try self?.audioFile?.write(from: buffer)
            } catch {
                NSLog("[Recorder] ERROR writing buffer: \(error)")
            }
        }

        engine.prepare()
        do {
            try engine.start()
            self.audioEngine = engine
            self.recordingURL = url
            NSLog("[Recorder] Recording to: \(url.lastPathComponent)")
            return url
        } catch {
            NSLog("[Recorder] ERROR: Failed to start engine: \(error)")
            audioFile = nil
            return nil
        }
    }

    @discardableResult
    func stopRecording() -> URL? {
        if let engine = audioEngine {
            engine.inputNode.removeTap(onBus: 0)
            if engine.isRunning {
                engine.stop()
            }
            engine.reset()
        }
        audioEngine = nil
        audioFile = nil

        let url = recordingURL
        recordingURL = nil
        if let url = url {
            NSLog("[Recorder] Stopped. File: \(url.lastPathComponent)")
        }
        return url
    }
}
