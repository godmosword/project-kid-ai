import Foundation
import Observation

/// 一局「兩台車車合體」：聽音節，先點聲母車、再點韻母車。
@MainActor
@Observable
final class MergeStore {
    let episode: Episode
    let catalog: ZhuyinCatalog
    let stageID = "merge_cars"
    let rounds: [MergeRound]
    private(set) var roundIndex = 0
    private(set) var phase: GamePhase = .play
    private(set) var initialSelected = false
    private(set) var isMerged = false
    /// 只計點到干擾車的次數；順序點反只提示，不扣星。
    private(set) var wrongAttempts = 0
    private(set) var feedback: String?
    private(set) var isPlaying = false
    private(set) var starsEarned = 0
    /// 每台車輕晃的次數；數字變了畫面就晃一次。
    private(set) var wobbles: [String: Int] = [:]

    private let pronunciation: (any PronunciationProvider)?
    private let speaker: any LineSpeaker
    private var playToken = 0
    private var started = false
    private var closed = false

    /// 這一集沒有二階內容時回傳 nil。
    init?(episode: Episode, catalog: ZhuyinCatalog,
          pronunciation: (any PronunciationProvider)?, speaker: any LineSpeaker,
          startRound: Int = 0) {
        guard let rounds = episode.mergeCars?.rounds, !rounds.isEmpty else { return nil }
        self.episode = episode
        self.catalog = catalog
        self.rounds = rounds
        self.pronunciation = pronunciation
        self.speaker = speaker
        roundIndex = min(max(0, startRound), rounds.count - 1)
    }

    var roundCount: Int { rounds.count }
    var round: MergeRound { rounds[roundIndex] }
    var progressID: String { "\(episode.episodeID).\(stageID)" }
    var syllable: EpisodeSyllable? { episode.syllable(id: round.syllable) }
    var word: EpisodeWord? { round.word.flatMap { episode.word(id: $0) } }
    var promptText: String { "聽一聽，把車車合起來" }

    /// 右邊的車由上到下。正解的位置每題輪流換，不能每次都點同一個位置。
    var finals: [String] {
        roundIndex.isMultiple(of: 2) ? [round.finalCar] + round.distractors : round.distractors + [round.finalCar]
    }

    var canAdvance: Bool { phase == .play && isMerged }
    /// 語音還在唸時先不收韻母車，免得孩子沒聽完就猜。聲母車不是作答，隨時可以選。
    var finalsLocked: Bool { isPlaying }

    func glyph(of car: String) -> String {
        catalog.symbol(id: car)?.symbol ?? catalog.compound(id: car)?.text ?? ""
    }

    /// 給 VoiceOver 唸的字，不直接唸注音字形。
    func spokenName(of car: String) -> String {
        catalog.symbol(id: car)?.ttsText ?? catalog.compound(id: car)?.ttsText ?? ""
    }

    func start() {
        guard !started, !closed else { return }
        started = true
        enterRound()
    }

    func replay() {
        if phase == .play { playSyllable() }
    }

    func selectInitial() {
        guard phase == .play, !isMerged, !initialSelected else { return }
        initialSelected = true
        feedback = nil
    }

    func selectFinal(_ car: String) {
        guard phase == .play, !isMerged, !finalsLocked, finals.contains(car) else { return }
        guard initialSelected else {
            feedback = "先點這台"
            wobbles[round.initialCar, default: 0] += 1
            say("先點這台")
            return
        }
        if car == round.finalCar {
            isMerged = true
            feedback = "碰！"
            playSyllable()
        } else {
            wrongAttempts += 1
            feedback = "再試一次"
            wobbles[car, default: 0] += 1
            say("再試一次", thenSyllable: true)
        }
    }

    func advance() {
        guard canAdvance else { return }
        if roundIndex + 1 < rounds.count {
            roundIndex += 1
            enterRound()
        } else {
            phase = .celebrate
            starsEarned = ProgressStars.award(wrongAttempts: wrongAttempts)
            say("這一局完成了，你真棒")
        }
    }

    /// 換到別的局：停語音一次，之後這局不再碰共用的語音。舊畫面可能比新畫面晚消失。
    func close() {
        pause()
        closed = true
    }

    func pause() {
        guard !closed else { return }
        playToken += 1
        pronunciation?.stop()
        speaker.stop()
        isPlaying = false
    }

    func resume() {
        if !closed, phase != .celebrate { playSyllable() }
    }

    private func enterRound() {
        initialSelected = false
        isMerged = false
        feedback = nil
        wobbles = [:]
        playSyllable()
    }

    private func playSyllable() {
        perform { [weak self] _ in await self?.speakSyllable() }
    }

    private func say(_ text: String, thenSyllable: Bool = false) {
        perform { [weak self] token in
            await self?.speaker.speak([SpeechLine(text: text, role: .narrator)], userInitiated: false) { _ in }
            guard thenSyllable, token == self?.playToken else { return }
            await self?.speakSyllable()
        }
    }

    private func speakSyllable() async {
        guard let syllable else { return }
        await pronunciation?.play(.syllable(syllable.audioKey))
    }

    /// 先停掉前一段再開始；被後來的聲音或暫停取代時，不再改狀態。
    private func perform(_ work: @escaping @MainActor (Int) async -> Void) {
        guard !closed else { return }
        playToken += 1
        let token = playToken
        speaker.stop()
        pronunciation?.stop()
        isPlaying = true
        Task {
            guard token == playToken else { return }
            await work(token)
            guard token == playToken else { return }
            isPlaying = false
        }
    }
}
