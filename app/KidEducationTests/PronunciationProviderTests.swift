import Foundation
import Testing
@testable import KidEducation

@MainActor
final class MockPronunciationProvider: PronunciationProvider {
    private(set) var played: [PronunciationItem] = []
    var available = true

    func play(_ item: PronunciationItem) async {
        played.append(item)
    }

    func stop() {}

    func canPlay(_ item: PronunciationItem) -> Bool { available }
}

@Suite("發音抽象層")
@MainActor
struct PronunciationProviderTests {
    @Test("對照表每個符號都有 tts_text，而且不直接念注音符號本身")
    func everySymbolHasSpokenText() throws {
        let catalog = try RepoContent.course().catalog
        let speech = ZhuyinSpeechText(catalog: catalog)
        for symbol in catalog.symbols {
            let text = try #require(speech.text(for: .symbol(symbol.id)))
            #expect(text == symbol.ttsText)
            #expect(text != symbol.symbol)
            #expect(speech.audioKey(for: .symbol(symbol.symbol)) == symbol.audioKey)
        }
        #expect(speech.text(for: .tone(1)) == "媽")
        #expect(speech.text(for: .word("word_ba4ba5")) == "爸爸")
        #expect(speech.text(for: .syllable("syllable_ba1")) == "八")
        let episodeSpeech = ZhuyinSpeechText(catalog: catalog, words: try RepoContent.episodes().wordSpeech)
        #expect(episodeSpeech.text(for: .word("word_jiuhuche")) == "救護車")
        #expect(episodeSpeech.text(for: .word("word_bashi")) == "巴士")
        #expect(episodeSpeech.audioKey(for: .word("word_jiuhuche")) == "word_jiuhuche")
        let syllableSpeech = ZhuyinSpeechText(catalog: catalog, syllables: try RepoContent.episodes().syllableSpeech)
        #expect(["syllable_ba1", "syllable_che1", "syllable_hua1", "syllable_deng1"].map { syllableSpeech.text(for: .syllable($0)) }
            == ["巴", "車", "花", "燈"])
    }

    @Test("音檔 key 命名符合規範")
    func audioKeyNaming() {
        #expect(PronunciationAudioKey.symbol("b") == "zhuyin_b")
        #expect(PronunciationAudioKey.tone(1) == "tone_1")
        #expect(PronunciationAudioKey.tone(5) == "tone_neutral")
        #expect(PronunciationAudioKey.syllable(pinyin: "ba", tone: 1) == "syllable_ba1")
        #expect(PronunciationAudioKey.word("ba4ba5") == "word_ba4ba5")
        #expect(PronunciationAudioKey.isValid("zhuyin_b"))
        #expect(PronunciationAudioKey.isValid("tone_neutral"))
        #expect(PronunciationAudioKey.isValid("syllable_ba1"))
        #expect(!PronunciationAudioKey.isValid("Zhuyin-B"))
    }

    @Test("假的 provider 會記下播放項目")
    func mockRecordsPlayback() async {
        let mock = MockPronunciationProvider()
        await mock.play(.symbol("sym_b"))
        await mock.play(.word("爸爸"))
        #expect(mock.played == [.symbol("sym_b"), .word("爸爸")])
        mock.available = false
        #expect(!mock.canPlay(.symbol("sym_b")))
    }

    @Test("找不到預錄音檔時退回系統語音")
    func bundledFallsBackToSystemTTS() throws {
        let catalog = try RepoContent.course().catalog
        let speech = ZhuyinSpeechText(catalog: catalog)
        let system = SystemTTSProvider(speech: speech)
        let bundled = BundledAudioProvider(speech: speech, fallback: system, bundle: Bundle(for: BundleToken.self))
        #expect(!bundled.hasBundledAudio(for: .symbol("sym_b")))
        #expect(bundled.canPlay(.symbol("sym_b")) == system.canPlay(.symbol("sym_b")))
    }

    @Test("系統語音沒有對照文字時不能播")
    func systemTTSRequiresMappedText() throws {
        let catalog = try RepoContent.course().catalog
        let system = SystemTTSProvider(speech: ZhuyinSpeechText(catalog: catalog))
        #expect(!system.canPlay(.symbol("sym_missing")))
        if system.hasChineseVoice {
            #expect(system.canPlay(.symbol("sym_b")))
            #expect(system.canPlay(.word("爸爸")))
        }
    }
}

private final class BundleToken {}
