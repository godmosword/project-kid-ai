import AVFAudio
import Foundation

/// 預錄音檔實作骨架：找得到 `audio_key`.m4a 就播，找不到就退回系統語音。
@MainActor
final class BundledAudioProvider: NSObject, PronunciationProvider, AVAudioPlayerDelegate {
    private let speech: ZhuyinSpeechText
    private let fallback: SystemTTSProvider
    private let bundle: Bundle
    private var player: AVAudioPlayer?
    private var continuation: CheckedContinuation<Void, Never>?

    init(speech: ZhuyinSpeechText, fallback: SystemTTSProvider, bundle: Bundle = .main) {
        self.speech = speech
        self.fallback = fallback
        self.bundle = bundle
        super.init()
    }

    func play(_ item: PronunciationItem) async {
        stop()
        if let url = audioURL(for: item) {
            await playFile(url)
            return
        }
        await fallback.play(item)
    }

    func stop() {
        player?.stop()
        player = nil
        finishPlayback()
        fallback.stop()
    }

    func canPlay(_ item: PronunciationItem) -> Bool {
        audioURL(for: item) != nil || fallback.canPlay(item)
    }

    /// 測試可注入：目前 bundle 裡有沒有這個項目的預錄音檔。
    func hasBundledAudio(for item: PronunciationItem) -> Bool {
        audioURL(for: item) != nil
    }

    private func audioURL(for item: PronunciationItem) -> URL? {
        guard let key = speech.audioKey(for: item), PronunciationAudioKey.isValid(key) else { return nil }
        return bundle.url(forResource: key, withExtension: "m4a")
            ?? bundle.url(forResource: key, withExtension: "m4a", subdirectory: "Audio")
    }

    private func playFile(_ url: URL) async {
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = self
            self.player = player
            await withCheckedContinuation { continuation in
                self.continuation = continuation
                if !player.play() { finishPlayback() }
            }
        } catch {
            await fallback.play(.word(url.deletingPathExtension().lastPathComponent))
        }
    }

    private func finishPlayback() {
        continuation?.resume()
        continuation = nil
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in self.finishPlayback() }
    }
}
