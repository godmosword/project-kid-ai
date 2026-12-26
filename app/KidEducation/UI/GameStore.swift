import Foundation
import Observation

enum GamePhase: Equatable {
    case play
    case celebrate
}

/// 一局「聽聲音找車車」：聽題、點卡、答錯可重試，打完進完成頁。
@MainActor
@Observable
final class GameStore {
    let episode: Episode
    let catalog: ZhuyinCatalog
    let stageID = "find_car"
    private(set) var roundIndex = 0
    private(set) var phase: GamePhase = .play
    private(set) var selected: String?
    private(set) var outcome: AnswerOutcome?
    private(set) var wrongAttempts = 0
    private(set) var feedback: String?
    private(set) var hintCharacterID: String?
    private(set) var isPlaying = false
    private(set) var inputLocked = false
    private(set) var starsEarned = 0

    private let pronunciation: (any PronunciationProvider)?
    private let speaker: any LineSpeaker
    private var playToken = 0

    init(episode: Episode, catalog: ZhuyinCatalog,
         pronunciation: (any PronunciationProvider)?, speaker: any LineSpeaker,
         startRound: Int = 0) {
        self.episode = episode
        self.catalog = catalog
        self.pronunciation = pronunciation
        self.speaker = speaker
        self.roundIndex = min(max(0, startRound), max(0, episode.findCar.rounds.count - 1))
    }

    var rounds: [FindCarRound] { episode.findCar.rounds }
    var roundCount: Int { rounds.count }
    var round: FindCarRound { rounds[roundIndex] }
    var progressID: String { "\(episode.episodeID).\(stageID)" }

    var canAdvance: Bool { phase == .play && outcome != nil }

    var promptText: String {
        switch round.prompt {
        case .word:
            return "聽一聽，找出\(episode.word(id: round.target)?.text ?? "車車")"
        case .initial:
            let glyph = catalog.symbol(id: episode.word(id: round.target)?.initial ?? "")?.symbol ?? ""
            return "聽一聽，\(round.spokenPrefix ?? "")\(glyph)"
        }
    }

    var spokenPrompt: String {
        switch round.prompt {
        case .word:
            return episode.word(id: round.target)?.ttsText ?? ""
        case .initial:
            let spoken = catalog.symbol(id: episode.word(id: round.target)?.initial ?? "")?.ttsText ?? ""
            return "\(round.spokenPrefix ?? "")\(spoken)"
        }
    }

    func start() {
        enterRound(playAudio: true)
    }

    func replay() {
        playPrompt()
    }

    func select(_ id: String) {
        guard phase == .play, outcome == nil, !inputLocked else { return }
        selected = id
        if id == episode.answerCharacterID(for: round) {
            outcome = .success(selected: id)
            hintCharacterID = nil
            feedback = "答對了！"
            playFeedback(success: true)
        } else {
            wrongAttempts += 1
            hintCharacterID = episode.answerCharacterID(for: round)
            feedback = "再試一次"
            playRetry()
        }
    }

    func advance() {
        guard canAdvance else { return }
        if roundIndex + 1 < rounds.count {
            roundIndex += 1
            enterRound(playAudio: true)
        } else {
            finish()
        }
    }

    func pause() {
        playToken += 1
        pronunciation?.stop()
        speaker.stop()
        isPlaying = false
        inputLocked = false
    }

    func resume() {
        if phase != .celebrate { playPrompt() }
    }

    private func enterRound(playAudio: Bool) {
        selected = nil
        outcome = nil
        feedback = nil
        hintCharacterID = nil
        phase = .play
        if playAudio { playPrompt() }
    }

    private func finish() {
        phase = .celebrate
        starsEarned = ProgressStars.award(wrongAttempts: wrongAttempts)
        feedback = "這一局完成了"
        playSpoken("這一局完成了，你真棒")
    }

    private func playPrompt() {
        playToken += 1
        let token = playToken
        speaker.stop()
        pronunciation?.stop()
        isPlaying = true
        inputLocked = true
        Task {
            switch round.prompt {
            case .word:
                if let word = episode.word(id: round.target) {
                    await pronunciation?.play(.word(word.audioKey))
                } else {
                    await speaker.speak([SpeechLine(text: spokenPrompt, role: .pronunciation)], userInitiated: true) { _ in }
                }
            case .initial:
                await speaker.speak([SpeechLine(text: spokenPrompt, role: .pronunciation)], userInitiated: true) { _ in }
            }
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }

    private func playFeedback(success: Bool) {
        playSpoken(success ? "答對了" : "再試一次")
    }

    private func playRetry() {
        playToken += 1
        let token = playToken
        pronunciation?.stop()
        speaker.stop()
        isPlaying = true
        inputLocked = true
        Task {
            await speaker.speak([SpeechLine(text: "再試一次", role: .narrator)], userInitiated: false) { _ in }
            guard token == playToken else { return }
            await speaker.speak([SpeechLine(text: spokenPrompt, role: .pronunciation)], userInitiated: true) { _ in }
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }

    private func playSpoken(_ text: String) {
        playToken += 1
        let token = playToken
        pronunciation?.stop()
        speaker.stop()
        isPlaying = true
        inputLocked = true
        Task {
            await speaker.speak([SpeechLine(text: text, role: .narrator)], userInitiated: false) { _ in }
            guard token == playToken else { return }
            isPlaying = false
            inputLocked = false
        }
    }
}
