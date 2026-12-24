import Foundation

// 拖曳與選擇題的關卡模型。舊的沙盒、故事、跟讀、儀式型別已移除。

struct Attempts: Hashable, Sendable {
    let max: Int

    init(max: Int = 2) { self.max = max }

    init(_ c: StrictContainer) throws {
        max = try c.required("max_attempts")
        guard (1...3).contains(max) else { throw c.fail("max_attempts 必須是 1–3") }
        guard try c.required("after_max") as String == "reveal_and_continue" else { throw c.fail("after_max 只能是 reveal_and_continue") }
    }
}

enum ChoiceScoring: Hashable, Sendable {
    case graded(correct: [String])
    case open
}

struct ChoiceBeat: Hashable, Sendable {
    static let keys: Set<String> = ["prompt", "hint", "stage", "options", "scoring", "correct_option_ids", "feedback", "max_attempts", "after_max"]
    let prompt: TextItem
    let hint: TextItem?
    let stage: Stage?
    let options: [Option]
    let scoring: ChoiceScoring
    let feedback: Feedback
    let attempts: Attempts

    init(prompt: TextItem, hint: TextItem? = nil, stage: Stage? = nil, options: [Option], scoring: ChoiceScoring,
         feedback: Feedback, attempts: Attempts = Attempts()) {
        self.prompt = prompt
        self.hint = hint
        self.stage = stage
        self.options = options
        self.scoring = scoring
        self.feedback = feedback
        self.attempts = attempts
    }

    init(_ c: StrictContainer) throws {
        prompt = try c.required("prompt")
        hint = try c.optional("hint")
        stage = try c.optional("stage")
        options = try c.required("options")
        attempts = try Attempts(c)
        switch try c.required("scoring") as String {
        case "graded":
            scoring = .graded(correct: try c.required("correct_option_ids"))
            feedback = try Feedback.graded(c)
        case "open":
            try c.forbid(["correct_option_ids"])
            guard attempts.max == 1 else { throw c.fail("沒有標準答案的關只能選一次") }
            scoring = .open
            feedback = try Feedback.open(c)
        default:
            throw c.fail("未知的 scoring")
        }
    }
}

enum DragMode: Hashable, Sendable {
    case match(targets: [Option], pairs: [String: String])
    case order(correct: [String], alternatives: [[String]])
    case group(groups: [Option], assignments: [String: String])
}

struct DragBeat: Hashable, Sendable {
    static let keys: Set<String> = ["prompt", "hint", "mode", "items", "targets", "pairs", "correct_order", "alt_orders",
                                    "groups", "assignments", "feedback", "max_attempts", "after_max"]
    let prompt: TextItem
    let hint: TextItem?
    let items: [Option]
    let mode: DragMode
    let feedback: Feedback
    let attempts: Attempts

    init(prompt: TextItem, hint: TextItem? = nil, items: [Option], mode: DragMode, feedback: Feedback, attempts: Attempts = Attempts()) {
        self.prompt = prompt
        self.hint = hint
        self.items = items
        self.mode = mode
        self.feedback = feedback
        self.attempts = attempts
    }

    init(_ c: StrictContainer) throws {
        prompt = try c.required("prompt")
        hint = try c.optional("hint")
        items = try c.required("items")
        feedback = try Feedback.graded(c)
        attempts = try Attempts(c)
        switch try c.required("mode") as String {
        case "match":
            try c.forbid(["correct_order", "alt_orders", "groups", "assignments"])
            mode = .match(targets: try c.required("targets"), pairs: try c.required("pairs"))
        case "order":
            try c.forbid(["targets", "pairs", "groups", "assignments"])
            mode = .order(correct: try c.required("correct_order"), alternatives: try c.optional("alt_orders") ?? [])
        case "group":
            try c.forbid(["targets", "pairs", "correct_order", "alt_orders"])
            mode = .group(groups: try c.required("groups"), assignments: try c.required("assignments"))
        default:
            throw c.fail("未知的 drag mode")
        }
    }
}

struct ReviewQuestion: Hashable, Sendable {
    let id: String
    let prompt: TextItem
    let options: [Option]
    let correct: [String]
    let feedback: Feedback
    let attempts: Attempts

    init(id: String, prompt: TextItem, options: [Option], correct: [String], feedback: Feedback, attempts: Attempts = Attempts()) {
        self.id = id
        self.prompt = prompt
        self.options = options
        self.correct = correct
        self.feedback = feedback
        self.attempts = attempts
    }
}

struct Sticker: Hashable, Sendable {
    let id: String
    let label: TextItem
    let image: String
    let a11yLabel: String

    init(id: String, label: TextItem, image: String, a11yLabel: String) {
        self.id = id
        self.label = label
        self.image = image
        self.a11yLabel = a11yLabel
    }
}

enum BeatKind: Hashable, Sendable {
    case intro(lines: [TextItem])
    case choice(ChoiceBeat)
    case drag(DragBeat)
    case review(questions: [ReviewQuestion])
    case sticker(Sticker, lines: [TextItem])
}

struct Beat: Hashable, Sendable {
    let id: String
    let estSeconds: Int
    let transition: TransitionHint
    let kind: BeatKind

    init(id: String, estSeconds: Int = 30, transition: TransitionHint = .none, kind: BeatKind) {
        self.id = id
        self.estSeconds = estSeconds
        self.transition = transition
        self.kind = kind
    }
}

struct Unit: Hashable, Sendable {
    let id: String
    let title: TextItem
    let beats: [Beat]

    init(id: String, title: TextItem, beats: [Beat]) {
        self.id = id
        self.title = title
        self.beats = beats
    }
}
