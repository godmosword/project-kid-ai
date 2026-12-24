import Foundation

/// 互動題型的對錯判定：聽選、聲調、拼讀組合。畫面與測試共用。
enum ZhuyinJudge {
    static func pick(selected: String, answer: String) -> Bool {
        selected == answer
    }

    static func tone(selected: String, answer: String) -> Bool {
        selected == answer
    }

    /// 拼讀：格子由左到右的符號必須剛好等於正解。干擾卡留在卡片區不算錯。
    static func spell(placedOrder: [String], correct: [String]) -> Bool {
        placedOrder == correct
    }

    static func pronunciationItem(for audio: ZhuyinAudioRef) -> PronunciationItem? {
        switch audio.kind {
        case "symbol": .symbol(audio.id)
        case "tone":
            if let tone = Int(audio.id.replacingOccurrences(of: "tone_", with: "")) {
                .tone(tone)
            } else {
                nil
            }
        case "compound": .compound(audio.id)
        case "syllable": .syllable(audio.id)
        case "word": .word(audio.id)
        default: nil
        }
    }

    static func pronunciationItem(symbolID: String) -> PronunciationItem {
        .symbol(symbolID)
    }
}

/// 把注音拖曳活動轉成既有 DragBeat，沿用 DragCard／DragViews／UnitEngine+Drag。
enum ZhuyinDragAdapter {
    static let feedback = Feedback.graded("排好了！", "再試一次", "看看這樣排")

    static func dragBeat(for activity: ZhuyinActivity) -> DragBeat? {
        switch activity {
        case .spellDrag(let id, let prompt, _, let items, let order, _, _):
            return DragBeat(
                prompt: TextItem(id: "\(id)_prompt", zhHant: prompt),
                hint: TextItem(id: "\(id)_hint", zhHant: "依序放進格子"),
                items: items.map { Option(id: $0.id, label: $0.label) },
                mode: .order(correct: order, alternatives: []),
                feedback: feedback,
                attempts: Attempts(max: 3)
            )
        case .matchDrag(let id, let prompt, let items, let targets, let pairs):
            return DragBeat(
                prompt: TextItem(id: "\(id)_prompt", zhHant: prompt),
                hint: TextItem(id: "\(id)_hint", zhHant: "把一樣的放在一起"),
                items: items.map { Option(id: $0.id, label: $0.label) },
                mode: .match(
                    targets: targets.map { Option(id: $0.id, label: $0.label) },
                    pairs: pairs
                ),
                feedback: Feedback.graded("配好了！", "再試一次", "看看這樣配"),
                attempts: Attempts(max: 3)
            )
        case .groupDrag(let id, let prompt, let items, let groups, let assignments):
            return DragBeat(
                prompt: TextItem(id: "\(id)_prompt", zhHant: prompt),
                hint: TextItem(id: "\(id)_hint", zhHant: "放到同一類"),
                items: items.map { Option(id: $0.id, label: $0.label) },
                mode: .group(
                    groups: groups.map { Option(id: $0.id, label: $0.label) },
                    assignments: assignments
                ),
                feedback: Feedback.graded("分好了！", "再試一次", "看看這樣分"),
                attempts: Attempts(max: 3)
            )
        default:
            return nil
        }
    }

    static func unitContent(for activity: ZhuyinActivity) -> UnitContent? {
        guard let drag = dragBeat(for: activity) else { return nil }
        return UnitContent(unit: Unit(
            id: activity.id,
            title: TextItem(id: "\(activity.id)_title", zhHant: "拼讀"),
            beats: [Beat(id: activity.id, kind: .drag(drag))]
        ))
    }
}

/// 畫面上要顯示的選項文字：符號用注音字形，詞彙用課程標籤。
enum ZhuyinLabel {
    static func option(_ id: String, catalog: ZhuyinCatalog, labels: [String: String]? = nil) -> String {
        if let custom = labels?[id] { return custom }
        if let symbol = catalog.symbol(id: id) { return symbol.symbol }
        if let tone = catalog.tone(id: id) { return toneGlyph(tone) }
        if let compound = catalog.compound(id: id) { return compound.text }
        if let word = ZhuyinSpeechText.wordText[id] { return word }
        if let syllable = ZhuyinSpeechText.syllableText[id] { return syllable }
        return id
    }

    static func toneGlyph(_ tone: ZhuyinTone) -> String {
        switch tone.tone {
        case 1: "ˉ"
        case 2: "ˊ"
        case 3: "ˇ"
        case 4: "ˋ"
        default: "˙"
        }
    }

    static func toneName(_ tone: Int) -> String {
        switch tone {
        case 1: "一聲"
        case 2: "二聲"
        case 3: "三聲"
        case 4: "四聲"
        default: "輕聲"
        }
    }
}
