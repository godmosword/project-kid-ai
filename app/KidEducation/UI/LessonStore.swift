import Foundation
import Observation

enum LessonPhase: Equatable {
    case card
    case pick
    case drag
    case celebrate
}

/// 一課的畫面狀態：認讀、聽選、聲調、拖曳，完成後進慶祝頁。
@MainActor
@Observable
final class LessonStore {
    let course: ZhuyinCourse
    let level: ZhuyinLevel
    let lesson: ZhuyinLesson
    private(set) var activityIndex = 0
    private(set) var phase: LessonPhase = .card
    private(set) var selected: String?
    private(set) var outcome: AnswerOutcome?
    private(set) var wrongAttempts = 0
    private(set) var feedback: String?
    private(set) var isPlaying = false
    private(set) var inputLocked = false
    private(set) var dragStore: UnitStore?
    private(set) var starsEarned = 0

    private let pronunciation: (any PronunciationProvider)?
    private let speaker: any LineSpeaker
    private var playToken = 0

    init(course: ZhuyinCourse, level: ZhuyinLevel, lesson: ZhuyinLesson,
         pronunciation: (any PronunciationProvider)?, speaker: any LineSpeaker,
         startActivity: Int = 0) {
        self.course = course
        self.level = level
        self.lesson = lesson
        self.pronunciation = pronunciation
        self.speaker = speaker
        self.activityIndex = min(max(0, startActivity), max(0, lesson.activities.count - 1))
    }

    var activity: ZhuyinActivity { lesson.activities[activityIndex] }
    var activityCount: Int { lesson.activities.count }
    var catalog: ZhuyinCatalog { course.catalog }

    var canAdvance: Bool {
        switch phase {
        case .card: true
        case .pick: outcome != nil
        case .drag: dragStore?.engine.canProceed == true
        case .celebrate: false
        }
    }

    func start() {
        enterCurrent(playAudio: true)
    }

    func replay() {
        playCurrentAudio()
    }

    func tapCard() {
        playCurrentAudio()
    }

    func select(_ id: String) {
        guard phase == .pick, outcome == nil, !inputLocked else { return }
        selected = id
        let answer = pickAnswer
        let correct = activityIsTone ? ZhuyinJudge.tone(selected: id, answer: answer) : ZhuyinJudge.pick(selected: id, answer: answer)
        if correct {
            outcome = .success(selected: id)
            feedback = "答對了！"
            playFeedback(success: true)
        } else {
            wrongAttempts += 1
            feedback = "再試一次"
            playFeedback(success: false)
        }
    }

    func advance() {
        guard canAdvance else { return }
        if phase == .drag, dragStore?.engine.canProceed == true {
            if case .drag(let state) = dragStore?.phase, state.outcome != .success {
                wrongAttempts += 1
            }
        }
        if activityIndex + 1 < lesson.activities.count {
            activityIndex += 1
            enterCurrent(playAudio: true)
        } else {
            finishLesson()
        }
    }

    func pause() {
        playToken += 1
        pronunciation?.stop()
        speaker.stop()
        isPlaying = false
        inputLocked = false
        dragStore?.pause()
    }

    func resume() {
        dragStore?.resume()
        if phase != .celebrate { playCurrentAudio() }
    }

    private var activityIsTone: Bool {
        if case .tonePick = activity { return true }
        return false
    }

    private var pickAnswer: String {
        switch activity {
        case .listenPick(_, _, _, let answer, _),
             .picturePick(_, _, let answer),
             .tonePick(_, _, _, let answer):
            return answer
        default:
            return ""
        }
    }

    private func enterCurrent(playAudio: Bool) {
        selected = nil
        outcome = nil
        feedback = nil
        dragStore = nil
        switch activity {
        case .symbolCard:
            phase = .card
        case .listenPick, .picturePick, .tonePick:
            phase = .pick
        case .spellDrag, .matchDrag, .groupDrag:
            phase = .drag
            if let content = ZhuyinDragAdapter.unitContent(for: activity) {
                let store = UnitStore(content: content, speaker: speaker)
                store.start()
                dragStore = store
            }
        }
        if playAudio { playCurrentAudio() }
    }

    private func finishLesson() {
        phase = .celebrate
        starsEarned = ProgressStars.award(wrongAttempts: wrongAttempts)
        feedback = "這一課完成了"
        playSpoken("這一課完成了，你真棒")
    }

    private func playCurrentAudio() {
        switch activity {
        case .symbolCard(_, let symbolID, _):
            playPronunciation(.symbol(symbolID), spokenFallback: catalog.symbol(id: symbolID)?.ttsText)
        case .listenPick(_, let audio, _, _, _), .tonePick(_, let audio, _, _):
            playPronunciation(ZhuyinJudge.pronunciationItem(for: audio), spokenFallback: audio.text)
        case .spellDrag(_, _, let audio, _, _, _, _):
            playPronunciation(ZhuyinJudge.pronunciationItem(for: audio), spokenFallback: audio.text)
        case .picturePick:
            playSpoken("選出正確的注音")
        case .matchDrag(_, let prompt, _, _, _), .groupDrag(_, let prompt, _, _, _):
            playSpoken(prompt)
        }
    }

    private func playFeedback(success: Bool) {
        playSpoken(success ? "答對了" : "再試一次")
        if success, let selected {
            Task { await playOptionSound(selected) }
        }
    }

    private func playOptionSound(_ id: String) async {
        if let symbol = catalog.symbol(id: id) {
            await pronunciation?.play(.symbol(symbol.id))
        } else if let tone = catalog.tone(id: id) {
            await pronunciation?.play(.tone(tone.tone))
        } else if id.hasPrefix("word_") {
            await pronunciation?.play(.word(id))
        }
    }

    private func playPronunciation(_ item: PronunciationItem?, spokenFallback: String?) {
        playToken += 1
        let token = playToken
        speaker.stop()
        pronunciation?.stop()
        isPlaying = true
        Task {
            if let item {
                await pronunciation?.play(item)
            } else if let spokenFallback {
                await speaker.speak([SpeechLine(text: spokenFallback, role: .pronunciation)], userInitiated: true) { _ in }
            }
            guard token == playToken else { return }
            isPlaying = false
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
