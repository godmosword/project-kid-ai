import AVFAudio
import Foundation

/// 系統語音原型：只用裝置上已安裝的 zh-TW 語音，不觸發下載、不錄音。
@MainActor
final class SystemTTSProvider: NSObject, PronunciationProvider, AVSpeechSynthesizerDelegate {
    private struct Pending {
        let continuation: CheckedContinuation<Void, Never>
        let timer: Task<Void, Never>
    }

    private let speech: ZhuyinSpeechText
    private let synthesizer = AVSpeechSynthesizer()
    private var pending: [ObjectIdentifier: Pending] = [:]
    private var generation = 0
    let hasChineseVoice: Bool

    init(speech: ZhuyinSpeechText) {
        self.speech = speech
        hasChineseVoice = AVSpeechSynthesisVoice.speechVoices().contains { $0.language == "zh-TW" }
        super.init()
        synthesizer.delegate = self
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    func play(_ item: PronunciationItem) async {
        stop()
        guard canPlay(item), let text = speech.text(for: item) else { return }
        let mine = generation
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-TW")
        utterance.rate = 0.4
        utterance.pitchMultiplier = 1.0
        utterance.postUtteranceDelay = 0.2
        let id = ObjectIdentifier(utterance)
        let timeout = Int(Double(text.count) * 280 * 3) + 2000
        await withCheckedContinuation { continuation in
            let timer = Task { [weak self] in
                try? await Task.sleep(for: .milliseconds(timeout))
                guard !Task.isCancelled else { return }
                self?.finish(id)
            }
            pending[id] = Pending(continuation: continuation, timer: timer)
            synthesizer.speak(utterance)
        }
        if mine != generation { return }
    }

    func stop() {
        generation += 1
        synthesizer.stopSpeaking(at: .immediate)
        for id in Array(pending.keys) { finish(id) }
    }

    func canPlay(_ item: PronunciationItem) -> Bool {
        hasChineseVoice && speech.text(for: item) != nil
    }

    private func finish(_ id: ObjectIdentifier) {
        guard let entry = pending.removeValue(forKey: id) else { return }
        entry.timer.cancel()
        entry.continuation.resume()
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finish(id) }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        let id = ObjectIdentifier(utterance)
        Task { @MainActor in self.finish(id) }
    }
}
