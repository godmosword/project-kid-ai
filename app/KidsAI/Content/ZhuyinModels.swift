import Foundation

enum ZhuyinGroup: String, Codable, Sendable {
    case initial, medial, final
}

struct ZhuyinSymbol: Codable, Hashable, Sendable {
    let id: String
    let symbol: String
    let group: ZhuyinGroup
    let audioKey: String
    let ttsText: String
    let exampleWord: String

    enum CodingKeys: String, CodingKey {
        case id, symbol, group
        case audioKey = "audio_key"
        case ttsText = "tts_text"
        case exampleWord = "example_word"
    }
}

struct ZhuyinTone: Codable, Hashable, Sendable {
    let id: String
    let tone: Int
    let mark: String
    let audioKey: String
    let ttsText: String
    let exampleWord: String

    enum CodingKeys: String, CodingKey {
        case id, tone, mark
        case audioKey = "audio_key"
        case ttsText = "tts_text"
        case exampleWord = "example_word"
    }
}

struct ZhuyinCompound: Codable, Hashable, Sendable {
    let id: String
    let text: String
    let parts: [String]
    let audioKey: String
    let ttsText: String
    let exampleWord: String

    enum CodingKeys: String, CodingKey {
        case id, text, parts
        case audioKey = "audio_key"
        case ttsText = "tts_text"
        case exampleWord = "example_word"
    }
}

struct ZhuyinCatalog: Codable, Hashable, Sendable {
    let kind: String
    let schemaVersion: String
    let symbols: [ZhuyinSymbol]
    let tones: [ZhuyinTone]
    let compounds: [ZhuyinCompound]

    enum CodingKeys: String, CodingKey {
        case kind
        case schemaVersion = "schema_version"
        case symbols, tones, compounds
    }

    func symbol(id: String) -> ZhuyinSymbol? { symbols.first { $0.id == id } }
    func symbol(glyph: String) -> ZhuyinSymbol? { symbols.first { $0.symbol == glyph } }
    func tone(id: String) -> ZhuyinTone? { tones.first { $0.id == id } }
    func compound(id: String) -> ZhuyinCompound? { compounds.first { $0.id == id } }
}

struct ZhuyinAudioRef: Codable, Hashable, Sendable {
    let kind: String
    let id: String
    let text: String?
}

struct ZhuyinDragItem: Codable, Hashable, Sendable {
    let id: String
    let label: String
}

enum ZhuyinActivity: Hashable, Sendable {
    case symbolCard(id: String, symbolID: String, prompt: String?)
    case listenPick(id: String, audio: ZhuyinAudioRef, options: [String], answer: String, labels: [String: String]?)
    case picturePick(id: String, options: [String], answer: String)
    case tonePick(id: String, audio: ZhuyinAudioRef, options: [String], answer: String)
    case spellDrag(id: String, prompt: String, audio: ZhuyinAudioRef, items: [ZhuyinDragItem], order: [String], tone: Int, parts: [String])
    case matchDrag(id: String, prompt: String, items: [ZhuyinDragItem], targets: [ZhuyinDragItem], pairs: [String: String])
    case groupDrag(id: String, prompt: String, items: [ZhuyinDragItem], groups: [ZhuyinDragItem], assignments: [String: String])

    var id: String {
        switch self {
        case .symbolCard(let id, _, _),
             .listenPick(let id, _, _, _, _),
             .picturePick(let id, _, _),
             .tonePick(let id, _, _, _),
             .spellDrag(let id, _, _, _, _, _, _),
             .matchDrag(let id, _, _, _, _),
             .groupDrag(let id, _, _, _, _):
            return id
        }
    }
}

extension ZhuyinActivity: Codable {
    enum CodingKeys: String, CodingKey {
        case type, id, prompt, audio, options, answer
        case symbolID = "symbol_id"
        case optionLabels = "option_labels"
        case dragMode = "drag_mode"
        case items
        case correctOrder = "correct_order"
        case tone, parts, targets, pairs, groups, assignments
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let type = try c.decode(String.self, forKey: .type)
        let id = try c.decode(String.self, forKey: .id)
        switch type {
        case "symbol_card":
            self = .symbolCard(id: id, symbolID: try c.decode(String.self, forKey: .symbolID), prompt: try c.decodeIfPresent(String.self, forKey: .prompt))
        case "listen_pick":
            self = .listenPick(
                id: id,
                audio: try c.decode(ZhuyinAudioRef.self, forKey: .audio),
                options: try c.decode([String].self, forKey: .options),
                answer: try c.decode(String.self, forKey: .answer),
                labels: try c.decodeIfPresent([String: String].self, forKey: .optionLabels)
            )
        case "picture_pick":
            self = .picturePick(id: id, options: try c.decode([String].self, forKey: .options), answer: try c.decode(String.self, forKey: .answer))
        case "tone_pick":
            self = .tonePick(
                id: id,
                audio: try c.decode(ZhuyinAudioRef.self, forKey: .audio),
                options: try c.decode([String].self, forKey: .options),
                answer: try c.decode(String.self, forKey: .answer)
            )
        case "spell_drag":
            self = .spellDrag(
                id: id,
                prompt: try c.decode(String.self, forKey: .prompt),
                audio: try c.decode(ZhuyinAudioRef.self, forKey: .audio),
                items: try c.decode([ZhuyinDragItem].self, forKey: .items),
                order: try c.decode([String].self, forKey: .correctOrder),
                tone: try c.decode(Int.self, forKey: .tone),
                parts: try c.decode([String].self, forKey: .parts)
            )
        case "match_drag":
            self = .matchDrag(
                id: id,
                prompt: try c.decode(String.self, forKey: .prompt),
                items: try c.decode([ZhuyinDragItem].self, forKey: .items),
                targets: try c.decode([ZhuyinDragItem].self, forKey: .targets),
                pairs: try c.decode([String: String].self, forKey: .pairs)
            )
        case "group_drag":
            self = .groupDrag(
                id: id,
                prompt: try c.decode(String.self, forKey: .prompt),
                items: try c.decode([ZhuyinDragItem].self, forKey: .items),
                groups: try c.decode([ZhuyinDragItem].self, forKey: .groups),
                assignments: try c.decode([String: String].self, forKey: .assignments)
            )
        default:
            throw DecodingError.dataCorruptedError(forKey: .type, in: c, debugDescription: "未知的題型：\(type)")
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        switch self {
        case .symbolCard(_, let symbolID, let prompt):
            try c.encode("symbol_card", forKey: .type)
            try c.encode(symbolID, forKey: .symbolID)
            try c.encodeIfPresent(prompt, forKey: .prompt)
        case .listenPick(_, let audio, let options, let answer, let labels):
            try c.encode("listen_pick", forKey: .type)
            try c.encode(audio, forKey: .audio)
            try c.encode(options, forKey: .options)
            try c.encode(answer, forKey: .answer)
            try c.encodeIfPresent(labels, forKey: .optionLabels)
        case .picturePick(_, let options, let answer):
            try c.encode("picture_pick", forKey: .type)
            try c.encode(options, forKey: .options)
            try c.encode(answer, forKey: .answer)
        case .tonePick(_, let audio, let options, let answer):
            try c.encode("tone_pick", forKey: .type)
            try c.encode(audio, forKey: .audio)
            try c.encode(options, forKey: .options)
            try c.encode(answer, forKey: .answer)
        case .spellDrag(_, let prompt, let audio, let items, let order, let tone, let parts):
            try c.encode("spell_drag", forKey: .type)
            try c.encode(prompt, forKey: .prompt)
            try c.encode(audio, forKey: .audio)
            try c.encode("order", forKey: .dragMode)
            try c.encode(items, forKey: .items)
            try c.encode(order, forKey: .correctOrder)
            try c.encode(tone, forKey: .tone)
            try c.encode(parts, forKey: .parts)
        case .matchDrag(_, let prompt, let items, let targets, let pairs):
            try c.encode("match_drag", forKey: .type)
            try c.encode(prompt, forKey: .prompt)
            try c.encode("match", forKey: .dragMode)
            try c.encode(items, forKey: .items)
            try c.encode(targets, forKey: .targets)
            try c.encode(pairs, forKey: .pairs)
        case .groupDrag(_, let prompt, let items, let groups, let assignments):
            try c.encode("group_drag", forKey: .type)
            try c.encode(prompt, forKey: .prompt)
            try c.encode("group", forKey: .dragMode)
            try c.encode(items, forKey: .items)
            try c.encode(groups, forKey: .groups)
            try c.encode(assignments, forKey: .assignments)
        }
    }
}

struct ZhuyinLesson: Codable, Hashable, Sendable {
    let id: String
    let title: String
    let required: Bool
    let activities: [ZhuyinActivity]
}

struct ZhuyinLevel: Codable, Hashable, Sendable {
    let kind: String
    let schemaVersion: String
    let level: Int
    let levelID: String
    let title: String
    let unlockRequires: [String]
    let lessons: [ZhuyinLesson]

    enum CodingKeys: String, CodingKey {
        case kind, level, title, lessons
        case schemaVersion = "schema_version"
        case levelID = "level_id"
        case unlockRequires = "unlock_requires"
    }
}

struct ZhuyinCourse: Hashable, Sendable {
    let catalog: ZhuyinCatalog
    let levels: [ZhuyinLevel]
}
