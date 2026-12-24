import Foundation

/// 誰在說（決定語速、音高）。
enum VoiceRole: Equatable, Sendable {
    case narrator
    case pronunciation
    case sound(key: String)
}

/// 一句要念的話。`highlight` 是念這句時要標出的選項 id。
struct SpeechLine: Equatable, Sendable {
    let text: String
    let role: VoiceRole
    var pauseAfter: Double = 0.4
    var highlight: String? = nil
    var pauseBefore: Double = 0
}

enum EngineEvent: Equatable, Sendable {
    case next
    case select(String)
    case dragSelect(String)
    case dragPlace(item: String, target: String)
    case dragReturn(String)
    case dragTapTarget(String)
    case dragCheck
    case dragDeselect
}

enum AnswerOutcome: Equatable, Sendable {
    case success(selected: String)
    case revealed(selected: String, correct: [String])
}

struct QuestionState: Equatable, Sendable {
    var index: Int = 0
    var attempts: Int = 0
    var disabled: Set<String> = []
    var outcome: AnswerOutcome?
}

/// 拖曳的目標：配對的空格、分組的組、排序的第幾格。
struct DragTarget: Equatable, Sendable {
    let id: String
    let label: TextItem?
    let image: String?
    /// 排序的第幾格（從 1 開始）；配對與分組是 nil。
    let position: Int?
    /// 一格只放一張（配對、排序）；分組可以放很多張。
    let holdsOne: Bool
}

enum DragOutcome: Equatable, Sendable {
    case success
    case revealed
}

struct DragState: Equatable, Sendable {
    /// 卡片 id → 目標 id；沒有的在卡片區。
    var placements: [String: String] = [:]
    var selected: String?
    /// 檢查後放對、固定住的卡：可以點來聽，不能移動。
    var fixed: Set<String> = []
    /// 上次檢查被退回卡片區的卡（短暫標示「再試一次」）。
    var returned: Set<String> = []
    var attempts = 0
    var outcome: DragOutcome?
}

enum Phase: Equatable, Sendable {
    case lines
    case question(QuestionState)
    case drag(DragState)
    case sticker
    case finished
}
