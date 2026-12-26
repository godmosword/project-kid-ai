import Foundation

/// 要發的音：單一符號、聲調、結合韻、完整音節或詞彙。
enum PronunciationItem: Hashable, Sendable {
    case symbol(String)
    case tone(Int)
    case compound(String)
    case syllable(String)
    case word(String)
}

enum PronunciationProviderKind: String, Sendable {
    case systemTTS
    case bundledAudio
}

enum PronunciationSettings {
    /// 預設走系統語音；之後補音檔時改這個值即可切換，呼叫端不用改。
    static let provider: PronunciationProviderKind = .systemTTS
}

/// 預錄音檔命名規範。程式不從符號猜檔名，一律讀課程資料的 `audio_key`。
enum PronunciationAudioKey {
    static func symbol(_ latin: String) -> String { "zhuyin_\(latin)" }
    static func tone(_ tone: Int) -> String { tone == 5 ? "tone_neutral" : "tone_\(tone)" }
    static func syllable(pinyin: String, tone: Int) -> String {
        tone == 5 ? "syllable_\(pinyin)_neutral" : "syllable_\(pinyin)\(tone)"
    }
    static func word(_ parts: String) -> String { "word_\(parts)" }

    static func isValid(_ key: String) -> Bool {
        key.range(of: #"^(zhuyin_[a-z0-9]+|tone_(?:[1-4]|neutral)|syllable_[a-z]+(?:[1-5]|_neutral)|word_[a-z0-9_]+)$"#, options: .regularExpression) != nil
    }
}

@MainActor
protocol PronunciationProvider: AnyObject {
    /// 播完、失敗或被取消都會返回。
    func play(_ item: PronunciationItem) async
    func stop()
    /// 這個項目目前能不能正確發音（系統語音沒有 zh-TW 時為 false）。
    func canPlay(_ item: PronunciationItem) -> Bool
}

enum PronunciationFactory {
    @MainActor
    static func make(catalog: ZhuyinCatalog, words: [String: String] = [:], syllables: [String: String] = [:],
                     kind: PronunciationProviderKind = PronunciationSettings.provider) -> any PronunciationProvider {
        let speech = ZhuyinSpeechText(catalog: catalog, words: words, syllables: syllables)
        let system = SystemTTSProvider(speech: speech)
        switch kind {
        case .systemTTS:
            return system
        case .bundledAudio:
            return BundledAudioProvider(speech: speech, fallback: system)
        }
    }
}
