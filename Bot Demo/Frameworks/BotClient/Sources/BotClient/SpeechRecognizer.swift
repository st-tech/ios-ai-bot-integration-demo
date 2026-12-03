import Foundation
@preconcurrency import Speech
@preconcurrency import AVFoundation

// Holds the mutable audio-engine references outside of @Observable so they can be
// passed across actor boundaries without triggering Swift 6 Sendable checks.
// AVAudioEngine / SFSpeechRecognitionTask are internally thread-safe for the
// operations we perform on them, so @unchecked Sendable is safe here.
private final class AudioState: @unchecked Sendable {
    var request: SFSpeechAudioBufferRecognitionRequest?
    var task: SFSpeechRecognitionTask?
    var engine: AVAudioEngine?
}

@Observable
@MainActor
final class SpeechRecognizer {

    private(set) var isRecording = false
    private(set) var transcript = ""

    private let audio = AudioState()

    func toggle() {
        if isRecording { stop(); return }
        let audio = self.audio
        Task.detached(priority: .userInitiated) { [weak self, audio] in
            await self?.startAudio(state: audio)
        }
    }

    func stop() {
        audio.engine?.inputNode.removeTap(onBus: 0)
        audio.engine?.stop()
        audio.request?.endAudio()
        audio.task?.cancel()
        audio.engine = nil
        audio.request = nil
        audio.task = nil
        isRecording = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // Runs off the main actor so AVAudioEngine.inputNode doesn't hit its
    // background-thread assertion (added in iOS 17).
    nonisolated private func startAudio(state: AudioState) async {
        let authStatus = await withCheckedContinuation { (c: CheckedContinuation<SFSpeechRecognizerAuthorizationStatus, Never>) in
            SFSpeechRecognizer.requestAuthorization { c.resume(returning: $0) }
        }
        guard authStatus == .authorized else { return }

        guard
            let recognizer = SFSpeechRecognizer(locale: .autoupdatingCurrent),
            recognizer.isAvailable
        else { return }

        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch { return }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.addsPunctuation = true

        let engine = AVAudioEngine()
        let inputNode = engine.inputNode
        let format = inputNode.outputFormat(forBus: 0)

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            request.append(buffer)
        }

        engine.prepare()
        do {
            try engine.start()
        } catch {
            try? session.setActive(false, options: .notifyOthersOnDeactivation)
            return
        }

        state.request = request
        state.engine = engine

        await MainActor.run {
            self.transcript = ""
            self.isRecording = true
        }

        // Extract Sendable values before crossing into the @MainActor Task —
        // SFSpeechRecognitionResult is non-Sendable and cannot be captured directly.
        state.task = recognizer.recognitionTask(with: request) { [weak self] result, error in
            let text = result?.bestTranscription.formattedString
            let isFinal = result?.isFinal ?? false
            Task { @MainActor [weak self] in
                guard let self else { return }
                if let text { self.transcript = text }
                if error != nil || isFinal { self.stop() }
            }
        }
    }
}
