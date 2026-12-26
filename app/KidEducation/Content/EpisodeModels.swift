import Foundation

enum FindCarPrompt: String, Codable, Hashable, Sendable {
    case word
    case initial
}

struct EpisodeCharacter: Hashable, Sendable {
    let id: String
    let name: String
    let vehicleWord: String
    let image: String
}

struct EpisodeWord: Hashable, Sendable {
    let id: String
    let text: String
    let zhuyin: String
    let initial: String
    let ttsText: String
    let audioKey: String
    let image: String
}

struct FindCarRound: Hashable, Sendable {
    let id: String
    let prompt: FindCarPrompt
    let target: String
    let spokenPrefix: String?
    let options: [String]
}

struct FindCarStage: Hashable, Sendable {
    let rounds: [FindCarRound]
}

/// 拼好的音節。系統語音唸 `ttsText`，不唸注音字形。
struct EpisodeSyllable: Hashable, Sendable {
    let id: String
    let zhuyin: String
    let parts: [String]
    let tone: Int
    let ttsText: String
    let audioKey: String
}

/// 二階一題：左邊一台聲母車，右邊正解韻母車，第 2 題起多一台干擾車。
struct MergeRound: Hashable, Sendable {
    let id: String
    let syllable: String
    let word: String?
    let initialCar: String
    let finalCar: String
    let distractors: [String]
}

struct MergeStage: Hashable, Sendable {
    let rounds: [MergeRound]
}

struct Episode: Hashable, Sendable {
    let kind: String
    let schemaVersion: String
    let episodeID: String
    let sourceSlug: String
    let title: String
    let coverImage: String
    let characters: [EpisodeCharacter]
    let words: [EpisodeWord]
    let syllables: [EpisodeSyllable]
    let findCar: FindCarStage
    let mergeCars: MergeStage?

    func character(id: String) -> EpisodeCharacter? { characters.first { $0.id == id } }
    func word(id: String) -> EpisodeWord? { words.first { $0.id == id } }
    func syllable(id: String) -> EpisodeSyllable? { syllables.first { $0.id == id } }

    /// 一階正解：目標詞對應的那台車。
    func answerCharacterID(for round: FindCarRound) -> String? {
        characters.first { $0.vehicleWord == round.target }?.id
    }

    var imageKeys: Set<String> {
        Set(characters.map(\.image) + words.map(\.image) + [coverImage])
    }

    var wordSpeech: [String: String] {
        Dictionary(words.map { ($0.audioKey, $0.ttsText) }, uniquingKeysWith: { first, _ in first })
    }

    var syllableSpeech: [String: String] {
        Dictionary(syllables.map { ($0.audioKey, $0.ttsText) }, uniquingKeysWith: { first, _ in first })
    }
}

struct EpisodeIndex: Hashable, Sendable {
    let kind: String
    let schemaVersion: String
    let episodes: [String]
}

struct EpisodeCatalog: Hashable, Sendable {
    let index: EpisodeIndex
    let episodes: [Episode]

    func episode(id: String) -> Episode? { episodes.first { $0.episodeID == id } }

    var imageKeys: Set<String> {
        episodes.reduce(into: Set<String>()) { $0.formUnion($1.imageKeys) }
    }

    var wordSpeech: [String: String] {
        episodes.reduce(into: [String: String]()) { result, episode in
            for (key, text) in episode.wordSpeech { result[key] = text }
        }
    }

    var syllableSpeech: [String: String] {
        episodes.reduce(into: [String: String]()) { result, episode in
            for (key, text) in episode.syllableSpeech { result[key] = text }
        }
    }
}

extension EpisodeCharacter: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "name", "vehicle_word", "image"])
        id = try c.required("id")
        name = try c.required("name")
        vehicleWord = try c.required("vehicle_word")
        image = try c.required("image")
    }
}

extension EpisodeWord: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "text", "zhuyin", "initial", "tts_text", "audio_key", "image"])
        id = try c.required("id")
        text = try c.required("text")
        zhuyin = try c.required("zhuyin")
        initial = try c.required("initial")
        ttsText = try c.required("tts_text")
        audioKey = try c.required("audio_key")
        image = try c.required("image")
    }
}

extension FindCarRound: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "prompt", "target", "spoken_prefix", "options"])
        id = try c.required("id")
        prompt = try c.required("prompt")
        target = try c.required("target")
        spokenPrefix = try c.optional("spoken_prefix")
        options = try c.required("options")
        if prompt == .initial, spokenPrefix == nil {
            throw c.fail("開頭音題目要有 spoken_prefix")
        }
        if prompt == .word, spokenPrefix != nil {
            throw c.fail("唸詞題目不得出現 spoken_prefix")
        }
    }
}

extension FindCarStage: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["rounds"])
        rounds = try c.required("rounds")
    }
}

extension EpisodeSyllable: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "zhuyin", "parts", "tone", "tts_text", "audio_key"])
        id = try c.required("id")
        zhuyin = try c.required("zhuyin")
        parts = try c.required("parts")
        tone = try c.required("tone")
        ttsText = try c.required("tts_text")
        audioKey = try c.required("audio_key")
    }
}

extension MergeRound: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["id", "syllable", "word", "initial_car", "final_car", "distractors"])
        id = try c.required("id")
        syllable = try c.required("syllable")
        word = try c.optional("word")
        initialCar = try c.required("initial_car")
        finalCar = try c.required("final_car")
        distractors = try c.optional("distractors") ?? []
    }
}

extension MergeStage: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["rounds"])
        rounds = try c.required("rounds")
    }
}

private struct EpisodeStages: Decodable {
    let findCar: FindCarStage
    let mergeCars: MergeStage?

    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["find_car", "merge_cars", "tone_road"])
        findCar = try c.required("find_car")
        mergeCars = try c.optional("merge_cars")
    }
}

extension Episode: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict([
            "kind", "schema_version", "episode_id", "source_slug", "title", "cover_image",
            "characters", "words", "syllables", "stages",
        ])
        kind = try c.required("kind")
        schemaVersion = try c.required("schema_version")
        episodeID = try c.required("episode_id")
        sourceSlug = try c.required("source_slug")
        title = try c.required("title")
        coverImage = try c.required("cover_image")
        characters = try c.required("characters")
        words = try c.required("words")
        syllables = try c.optional("syllables") ?? []
        let stages: EpisodeStages = try c.required("stages")
        findCar = stages.findCar
        mergeCars = stages.mergeCars
        guard kind == "episode" else {
            throw c.fail("kind 必須是 episode")
        }
    }
}

extension EpisodeIndex: Decodable {
    init(from decoder: Decoder) throws {
        let c = try decoder.strict(["kind", "schema_version", "episodes"])
        kind = try c.required("kind")
        schemaVersion = try c.required("schema_version")
        episodes = try c.required("episodes")
        guard kind == "episode_index" else {
            throw c.fail("kind 必須是 episode_index")
        }
    }
}
