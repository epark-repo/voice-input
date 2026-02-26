import Foundation

@MainActor
final class WhisperManager {
    private static let whisperHome = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent(".voiceinput")

    static var binaryPath: String {
        let srcDir = whisperHome.appendingPathComponent("whisper.cpp")
        // cmake builds into build/bin/; also check root for legacy make builds
        let searchDirs = ["build/bin", "bin", ""]
        for dir in searchDirs {
            for name in ["whisper-cli", "main"] {
                let path: String
                if dir.isEmpty {
                    path = srcDir.appendingPathComponent(name).path
                } else {
                    path = srcDir.appendingPathComponent(dir).appendingPathComponent(name).path
                }
                if FileManager.default.isExecutableFile(atPath: path) {
                    return path
                }
            }
        }
        return srcDir.appendingPathComponent("build/bin/whisper-cli").path
    }

    static var modelPath: String {
        whisperHome.appendingPathComponent("models/ggml-small.bin").path
    }

    static func isAvailable() -> Bool {
        FileManager.default.isExecutableFile(atPath: binaryPath) &&
        FileManager.default.fileExists(atPath: modelPath)
    }

    /// Transcribe an audio file using whisper.cpp CLI.
    /// Runs on a background thread to avoid blocking the main thread.
    func transcribe(audioFile: URL, language: String = "auto") async -> String? {
        let binary = Self.binaryPath
        let model = Self.modelPath

        guard Self.isAvailable() else {
            NSLog("[Whisper] ERROR: Not installed. Run: make setup-whisper")
            return nil
        }

        return await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let result = self.runWhisper(audioFile: audioFile, binary: binary, model: model, language: language)
                continuation.resume(returning: result)
            }
        }
    }

    /// Synchronous whisper execution (called from background thread).
    private nonisolated func runWhisper(audioFile: URL, binary: String, model: String, language: String) -> String? {
        // Step 1: Convert to 16kHz mono WAV using macOS built-in afconvert
        let wavFile = audioFile.deletingPathExtension().appendingPathExtension("wav")

        let convertProcess = Process()
        convertProcess.executableURL = URL(fileURLWithPath: "/usr/bin/afconvert")
        convertProcess.arguments = [
            "-f", "WAVE",       // WAV format
            "-d", "LEI16@16000", // 16-bit little-endian integer, 16kHz
            "-c", "1",           // mono
            audioFile.path,
            wavFile.path,
        ]

        do {
            try convertProcess.run()
            convertProcess.waitUntilExit()
        } catch {
            NSLog("[Whisper] ERROR: afconvert failed: \(error)")
            return nil
        }

        guard convertProcess.terminationStatus == 0 else {
            NSLog("[Whisper] ERROR: afconvert exit code \(convertProcess.terminationStatus)")
            return nil
        }

        NSLog("[Whisper] Converted to WAV: \(wavFile.lastPathComponent)")

        // Step 2: Run whisper CLI
        let whisperProcess = Process()
        whisperProcess.executableURL = URL(fileURLWithPath: binary)
        whisperProcess.arguments = [
            "-m", model,
            "-f", wavFile.path,
            "-l", language,
            "--no-timestamps",
            "-t", "\(ProcessInfo.processInfo.activeProcessorCount)",
        ]

        let pipe = Pipe()
        whisperProcess.standardOutput = pipe
        whisperProcess.standardError = FileHandle.nullDevice

        do {
            try whisperProcess.run()
            whisperProcess.waitUntilExit()
        } catch {
            NSLog("[Whisper] ERROR: Failed to run whisper: \(error)")
            cleanup(audioFile, wavFile)
            return nil
        }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let output = String(data: data, encoding: .utf8)?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        NSLog("[Whisper] Result: \(output ?? "(nil)")")

        // Cleanup temp files
        cleanup(audioFile, wavFile)

        guard let text = output, !text.isEmpty else {
            return nil
        }

        return text
    }

    private nonisolated func cleanup(_ files: URL...) {
        for file in files {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
