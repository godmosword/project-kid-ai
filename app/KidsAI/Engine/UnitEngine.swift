import Foundation

/// 單元的狀態機：純值，輸入事件 → 新狀態＋要念的話。不碰畫面與語音，可完整單元測試。
/// 拖曳規則在 `UnitEngine+Drag.swift`。
struct UnitEngine: Sendable {
    let content: UnitContent
    private(set) var beatIndex = 0
    private(set) var phase: Phase = .lines
    private(set) var choices: [String: String] = [:]

    init(content: UnitContent) {
        self.content = content
    }

    var beat: Beat { content.unit.beats[beatIndex] }

    static func unsupported(_ content: UnitContent) -> [String] { [] }

    mutating func start() -> [SpeechLine] {
        beatIndex = 0
        choices = [:]
        return enterBeat()
    }

    var canProceed: Bool {
        switch phase {
        case .lines, .sticker: true
        case .question(let q): q.outcome != nil
        case .drag(let d): d.outcome != nil
        case .finished: false
        }
    }

    mutating func send(_ event: EngineEvent) -> [SpeechLine] {
        switch (phase, event) {
        case (_, .next) where canProceed: return advance()
        case (.question(var q), .select(let id)): return answer(&q, id)
        case (.drag(let d), _):
            guard let (next, lines) = dragStep(d, event) else { return [] }
            phase = .drag(next)
            return lines
        default: return []
        }
    }

    private mutating func advance() -> [SpeechLine] {
        switch phase {
        case .question(let q) where q.index + 1 < questionCount:
            phase = .question(QuestionState(index: q.index + 1))
            return questionPrompt()
        case .sticker:
            phase = .finished
            return []
        default:
            break
        }
        guard beatIndex + 1 < content.unit.beats.count else {
            phase = .finished
            return []
        }
        beatIndex += 1
        return enterBeat()
    }

    private mutating func enterBeat() -> [SpeechLine] {
        switch beat.kind {
        case .intro(let lines):
            phase = .lines
            return say(lines)
        case .choice, .review:
            phase = .question(QuestionState())
            return questionPrompt()
        case .drag:
            phase = .drag(DragState())
            return dragPrompt()
        case .sticker(_, let lines):
            phase = .sticker
            return say(lines)
        }
    }

    struct Question {
        let prompt: TextItem
        let options: [Option]
        let correct: [String]?
        let feedback: Feedback
        let maxAttempts: Int
        let hint: TextItem?
        let stage: Stage?
    }

    var question: Question? {
        guard case .question(let q) = phase else { return nil }
        switch beat.kind {
        case .choice(let c):
            let correct: [String]? = if case .graded(let ids) = c.scoring { ids } else { nil }
            return Question(prompt: c.prompt, options: c.options, correct: correct, feedback: c.feedback,
                            maxAttempts: c.attempts.max, hint: c.hint, stage: c.stage)
        case .review(let questions):
            let r = questions[q.index]
            return Question(prompt: r.prompt, options: r.options, correct: r.correct, feedback: r.feedback,
                            maxAttempts: r.attempts.max, hint: nil, stage: nil)
        default:
            return nil
        }
    }

    private var questionCount: Int {
        if case .review(let questions) = beat.kind { return questions.count }
        return 1
    }

    func questionPrompt() -> [SpeechLine] {
        guard let question else { return [] }
        return say([question.prompt]) + soundLines(question.options)
    }

    func soundLines(_ options: [Option]) -> [SpeechLine] {
        options.compactMap { option in
            option.soundScript.map { SpeechLine(text: $0, role: .sound(key: option.sound ?? ""), pauseAfter: 0.6, highlight: option.id) }
        }
    }

    private mutating func answer(_ q: inout QuestionState, _ id: String) -> [SpeechLine] {
        guard let question, q.outcome == nil, !q.disabled.contains(id), question.options.contains(where: { $0.id == id }) else { return [] }
        defer { phase = .question(q) }
        choices[beat.id] = id
        guard let correct = question.correct else {
            q.outcome = .revealed(selected: id, correct: [])
            return say([question.feedback.reveal].compactMap { $0 })
        }
        if correct.contains(id) {
            q.outcome = .success(selected: id)
            return say([question.feedback.success].compactMap { $0 })
        }
        q.attempts += 1
        if q.attempts >= question.maxAttempts {
            q.outcome = .revealed(selected: id, correct: correct)
            return say([question.feedback.reveal].compactMap { $0 })
        }
        q.disabled.insert(id)
        let replay = questionPrompt().filter { $0.highlight != nil }
        return say([question.feedback.notYet].compactMap { $0 }) + replay
    }

    func replayLines() -> [SpeechLine] {
        switch phase {
        case .question: return questionPrompt()
        case .drag: return dragPrompt()
        case .lines:
            if case .intro(let lines) = beat.kind { return say(lines) }
            return []
        case .sticker:
            if case .sticker(_, let lines) = beat.kind { return say(lines) }
            return []
        case .finished:
            return []
        }
    }

    mutating func jump(to index: Int) -> [SpeechLine] {
        guard content.unit.beats.indices.contains(index) else { return [] }
        beatIndex = index
        choices = [:]
        return enterBeat()
    }

    var attemptsUsed: Int {
        switch phase {
        case .question(let q): q.attempts
        case .drag(let d): d.attempts
        default: 0
        }
    }

    func say(_ items: [TextItem], role: VoiceRole = .narrator) -> [SpeechLine] {
        items.filter { $0.audience == .child }.map { SpeechLine(text: $0.zhHant, role: role) }
    }

    func labelLines(_ labels: [(id: String, text: TextItem)]) -> [SpeechLine] {
        labels.filter { $0.text.audience == .child }.map { SpeechLine(text: $0.text.zhHant, role: .narrator, pauseAfter: 0.3, highlight: $0.id) }
    }
}
