import Foundation

/// 注音符號 → 系統語音要念的文字。不把單獨的「ㄅ」直接丟給語音引擎。
struct ZhuyinSpeechText: Sendable {
    let catalog: ZhuyinCatalog
    /// 車車小遊戲的詞：audio_key → tts_text。舊課程詞仍走 `wordText`。
    var words: [String: String] = [:]
    /// 車車小遊戲的音節：audio_key → tts_text。比舊課程的 `syllableText` 優先。
    var syllables: [String: String] = [:]

    func text(for item: PronunciationItem) -> String? {
        switch item {
        case .symbol(let value):
            if let symbol = catalog.symbol(id: value) ?? catalog.symbol(glyph: value) {
                return symbol.ttsText
            }
            return nil
        case .tone(let tone):
            return catalog.tones.first { $0.tone == tone }?.ttsText
        case .compound(let id):
            return catalog.compound(id: id)?.ttsText
        case .syllable(let id):
            return syllables[id] ?? Self.syllableText[id] ?? catalog.compound(id: id)?.ttsText
        case .word(let value):
            return words[value] ?? Self.wordText[value] ?? (value.hasPrefix("word_") ? nil : value)
        }
    }

    func audioKey(for item: PronunciationItem) -> String? {
        switch item {
        case .symbol(let value):
            return (catalog.symbol(id: value) ?? catalog.symbol(glyph: value))?.audioKey
        case .tone(let tone):
            return catalog.tones.first { $0.tone == tone }?.audioKey
        case .compound(let id):
            return catalog.compound(id: id)?.audioKey
        case .syllable(let id):
            return id.hasPrefix("syllable_") ? id : "syllable_\(id)"
        case .word(let value):
            return value.hasPrefix("word_") ? value : PronunciationAudioKey.word(value)
        }
    }

    /// 課程裡出現的音節原型讀音。之後補預錄音檔時仍用同一個 id。
    static let syllableText: [String: String] = [
        "syllable_ba1": "八",
        "syllable_ma1": "媽",
        "syllable_di4": "弟",
        "syllable_guo1": "鍋",
        "syllable_hua1": "花",
    ]

    static let wordText: [String: String] = [
        "word_ba4ba5": "爸爸",
        "word_ma1ma5": "媽媽",
        "word_ge1ge5": "哥哥",
        "word_yi2yi5": "阿姨",
    ]
}
