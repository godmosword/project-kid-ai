import Foundation

struct ContentError: Error, CustomStringConvertible {
    let file: String
    let message: String
    var description: String { "\(file)：\(message)" }
}

/// 一個單元（拖曳引擎測試與之後的關卡畫面共用）。
struct UnitContent: Hashable, Sendable {
    let unit: Unit
}

/// 從資料夾載入注音課程 JSON：嚴格解碼，再檢查跨檔引用。
enum ContentLoader {
    static let expectedGlyphs = Array("ㄅㄆㄇㄈㄉㄊㄋㄌㄍㄎㄏㄐㄑㄒㄓㄔㄕㄖㄗㄘㄙㄧㄨㄩㄚㄛㄜㄝㄞㄟㄠㄡㄢㄣㄤㄥㄦ").map(String.init)

    /// App 內打包的內容（XcodeGen 以 folder reference 打包成 `zhuyin/`）。
    static func bundledCourse() throws -> ZhuyinCourse {
        guard let url = Bundle.main.url(forResource: "zhuyin", withExtension: nil) else {
            throw ContentError(file: "zhuyin", message: "App 內找不到內容資料夾")
        }
        return try loadCourse(directory: url)
    }

    /// App 內打包的車車小遊戲內容（`episodes/`）。
    static func bundledEpisodes(catalog: ZhuyinCatalog) throws -> EpisodeCatalog {
        guard let url = Bundle.main.url(forResource: "episodes", withExtension: nil) else {
            throw ContentError(file: "episodes", message: "App 內找不到內容資料夾")
        }
        return try loadEpisodes(directory: url, catalog: catalog)
    }

    static func loadCourse(directory: URL) throws -> ZhuyinCourse {
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        var catalog: ZhuyinCatalog?
        var levels: [ZhuyinLevel] = []
        let decoder = JSONDecoder()
        for file in files {
            let data = try Data(contentsOf: file)
            let kind = try decoder.decode(KindProbe.self, from: data).kind
            do {
                switch kind {
                case "zhuyin_symbols":
                    catalog = try decoder.decode(ZhuyinCatalog.self, from: data)
                case "zhuyin_level":
                    levels.append(try decoder.decode(ZhuyinLevel.self, from: data))
                default:
                    throw ContentError(file: file.lastPathComponent, message: "未知的 kind：\(kind)")
                }
            } catch let error as DecodingError {
                throw ContentError(file: file.lastPathComponent, message: describe(error))
            }
        }
        guard let catalog else { throw ContentError(file: directory.lastPathComponent, message: "缺少 symbols.json") }
        let course = ZhuyinCourse(catalog: catalog, levels: levels.sorted { $0.level < $1.level })
        try ZhuyinContractCheck.verify(course)
        return course
    }

    static func loadEpisodes(directory: URL, catalog: ZhuyinCatalog) throws -> EpisodeCatalog {
        let files = try FileManager.default.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
            .filter { $0.pathExtension == "json" }
            .sorted { $0.lastPathComponent < $1.lastPathComponent }
        var index: EpisodeIndex?
        var episodes: [Episode] = []
        let decoder = JSONDecoder()
        for file in files {
            let data = try Data(contentsOf: file)
            let kind = try decoder.decode(KindProbe.self, from: data).kind
            do {
                switch kind {
                case "episode_index":
                    index = try decoder.decode(EpisodeIndex.self, from: data)
                case "episode":
                    episodes.append(try decoder.decode(Episode.self, from: data))
                default:
                    throw ContentError(file: file.lastPathComponent, message: "未知的 kind：\(kind)")
                }
            } catch let error as DecodingError {
                throw ContentError(file: file.lastPathComponent, message: describe(error))
            }
        }
        guard let index else { throw ContentError(file: directory.lastPathComponent, message: "缺少 index.json") }
        let catalogEpisodes = EpisodeCatalog(index: index, episodes: episodes)
        try EpisodeContractCheck.verify(catalogEpisodes, catalog: catalog)
        return catalogEpisodes
    }

    private struct KindProbe: Decodable { let kind: String }

    static func describe(_ error: DecodingError) -> String {
        switch error {
        case .dataCorrupted(let context), .keyNotFound(_, let context), .typeMismatch(_, let context), .valueNotFound(_, let context):
            let path = context.codingPath.map { $0.intValue.map(String.init) ?? $0.stringValue }.joined(separator: ".")
            return "\(path)：\(context.debugDescription)"
        @unknown default:
            return "\(error)"
        }
    }
}

enum ZhuyinContractCheck {
    static func verify(_ course: ZhuyinCourse) throws {
        let catalog = course.catalog
        func fail(_ message: String) -> ContentError { ContentError(file: "zhuyin", message: message) }
        guard catalog.symbols.map(\.symbol) == ContentLoader.expectedGlyphs else {
            throw fail("37 個注音符號不完整")
        }
        guard catalog.symbols.filter({ $0.group == .initial }).count == 21,
              catalog.symbols.filter({ $0.group == .medial }).count == 3,
              catalog.symbols.filter({ $0.group == .final }).count == 13 else {
            throw fail("聲介韻數量不符")
        }
        guard catalog.tones.map(\.tone) == [1, 2, 3, 4, 5] else { throw fail("聲調必須是 1–4 與輕聲") }
        guard catalog.symbols.allSatisfy({ !$0.ttsText.isEmpty }) else { throw fail("每個符號都要有 tts_text") }
        let symbolIDs = Set(catalog.symbols.map(\.id))
        for compound in catalog.compounds where !Set(compound.parts).isSubset(of: symbolIDs) {
            throw fail("結合韻 \(compound.id) 引用了不存在的符號")
        }
        guard course.levels.map(\.level) == [1, 2, 3, 4] else { throw fail("課程必須依序為 L1–L4") }
        let levelIDs = Dictionary(uniqueKeysWithValues: course.levels.map { ($0.levelID, $0.level) })
        for level in course.levels {
            for required in level.unlockRequires {
                guard let needed = levelIDs[required], needed < level.level else {
                    throw fail("\(level.levelID) 的解鎖前置不存在或等級不對")
                }
            }
            for lesson in level.lessons {
                for activity in lesson.activities {
                    try verify(activity, catalog: catalog, fail: fail)
                }
            }
        }
    }

    private static func verify(_ activity: ZhuyinActivity, catalog: ZhuyinCatalog, fail: (String) -> ContentError) throws {
        switch activity {
        case .symbolCard(_, let symbolID, _):
            guard catalog.symbol(id: symbolID) != nil else { throw fail("認讀卡找不到符號 \(symbolID)") }
        case .listenPick(_, let audio, let options, let answer, _):
            try verify(audio, catalog: catalog, fail: fail)
            guard options.contains(answer) else { throw fail("聽選答案不在選項裡") }
        case .picturePick(_, let options, let answer):
            guard options.contains(answer) else { throw fail("看圖選答案不在選項裡") }
        case .tonePick(_, let audio, let options, let answer):
            try verify(audio, catalog: catalog, fail: fail)
            guard options.contains(answer) else { throw fail("聲調答案不在選項裡") }
        case .spellDrag(_, _, let audio, let items, let order, _, let parts):
            try verify(audio, catalog: catalog, fail: fail)
            let itemIDs = Set(items.map(\.id))
            guard Set(order).isSubset(of: itemIDs), parts == order else { throw fail("拼讀正解不完整") }
            let groups = try parts.map { id -> ZhuyinGroup in
                guard let symbol = catalog.symbol(id: id) else { throw fail("拼讀找不到符號 \(id)") }
                return symbol.group
            }
            let expected = [ZhuyinGroup.initial, .medial, .final].filter { groups.contains($0) }
            guard groups == expected else { throw fail("拼讀順序必須是聲母→介音→韻母") }
        case .matchDrag(_, _, let items, let targets, let pairs):
            guard Set(pairs.keys) == Set(items.map(\.id)), Set(pairs.values).isSubset(of: Set(targets.map(\.id))) else {
                throw fail("配對不完整")
            }
        case .groupDrag(_, _, let items, let groups, let assignments):
            guard Set(assignments.keys) == Set(items.map(\.id)), Set(assignments.values).isSubset(of: Set(groups.map(\.id))) else {
                throw fail("分組不完整")
            }
        }
    }

    private static func verify(_ audio: ZhuyinAudioRef, catalog: ZhuyinCatalog, fail: (String) -> ContentError) throws {
        switch audio.kind {
        case "symbol":
            guard catalog.symbol(id: audio.id) != nil else { throw fail("找不到符號 \(audio.id)") }
        case "tone":
            guard catalog.tone(id: audio.id) != nil else { throw fail("找不到聲調 \(audio.id)") }
        case "compound":
            guard catalog.compound(id: audio.id) != nil else { throw fail("找不到結合韻 \(audio.id)") }
        case "syllable", "word":
            break
        default:
            throw fail("未知的發音種類 \(audio.kind)")
        }
    }
}

enum EpisodeContractCheck {
    static func verify(_ catalogEpisodes: EpisodeCatalog, catalog: ZhuyinCatalog) throws {
        func fail(_ message: String) -> ContentError { ContentError(file: "episodes", message: message) }
        let listed = catalogEpisodes.index.episodes
        guard Set(listed).count == listed.count else { throw fail("index 的 episode id 重複") }
        let loadedIDs = catalogEpisodes.episodes.map(\.episodeID)
        guard Set(loadedIDs).count == loadedIDs.count else { throw fail("episode_id 重複") }
        guard Set(listed) == Set(loadedIDs) else { throw fail("index 與 episode 檔不一致") }
        let symbolIDs = Set(catalog.symbols.map(\.id))
        for episode in catalogEpisodes.episodes {
            try verify(episode, symbolIDs: symbolIDs, fail: fail)
            try verifySyllables(episode, catalog: catalog, fail: fail)
            try verifyMergeCars(episode, catalog: catalog, fail: fail)
        }
    }

    private static func verify(_ episode: Episode, symbolIDs: Set<String>, fail: (String) -> ContentError) throws {
        let characterIDs = episode.characters.map(\.id)
        guard Set(characterIDs).count == characterIDs.count else { throw fail("\(episode.episodeID) 的角色 id 重複") }
        let wordIDs = episode.words.map(\.id)
        guard Set(wordIDs).count == wordIDs.count else { throw fail("\(episode.episodeID) 的詞 id 重複") }
        let words = Dictionary(uniqueKeysWithValues: episode.words.map { ($0.id, $0) })
        let characters = Dictionary(uniqueKeysWithValues: episode.characters.map { ($0.id, $0) })
        for character in episode.characters {
            guard words[character.vehicleWord] != nil else {
                throw fail("\(character.id) 的 vehicle_word 不存在")
            }
        }
        for word in episode.words {
            guard symbolIDs.contains(word.initial) else { throw fail("\(word.id) 的開頭音不存在") }
            guard !word.ttsText.isEmpty else { throw fail("\(word.id) 缺少 tts_text") }
            if word.ttsText == word.zhuyin || catalogGlyphs.contains(word.ttsText) {
                throw fail("\(word.id) 的 tts_text 不得只是注音字形")
            }
            guard word.audioKey.hasPrefix("word_") else { throw fail("\(word.id) 的 audio_key 必須是 word_ 開頭") }
        }
        let roundIDs = episode.findCar.rounds.map(\.id)
        guard Set(roundIDs).count == roundIDs.count else { throw fail("\(episode.episodeID) 的題目 id 重複") }
        for round in episode.findCar.rounds {
            guard let word = words[round.target] else { throw fail("\(round.id) 的 target 不存在") }
            guard (2...3).contains(round.options.count) else { throw fail("\(round.id) 的選項必須是 2–3 個") }
            guard Set(round.options).count == round.options.count else { throw fail("\(round.id) 的選項重複") }
            for option in round.options where characters[option] == nil {
                throw fail("\(round.id) 引用了不存在的車：\(option)")
            }
            guard let answer = episode.answerCharacterID(for: round), round.options.contains(answer) else {
                throw fail("\(round.id) 的正解車不在選項裡")
            }
            if round.prompt == .initial {
                for option in round.options where option != answer {
                    guard let other = characters[option], let otherWord = words[other.vehicleWord] else { continue }
                    if otherWord.initial == word.initial {
                        throw fail("\(round.id) 的干擾車開頭音和正解相同")
                    }
                }
            }
        }
    }

    private static func verifySyllables(_ episode: Episode, catalog: ZhuyinCatalog, fail: (String) -> ContentError) throws {
        guard Set(episode.syllables.map(\.id)).count == episode.syllables.count else {
            throw fail("\(episode.episodeID) 的音節 id 重複")
        }
        for syllable in episode.syllables {
            let glyphs = try syllable.parts.map { part -> String in
                guard let symbol = catalog.symbol(id: part) else { throw fail("\(syllable.id) 的符號不存在：\(part)") }
                return symbol.symbol
            }
            guard glyphs.joined() == syllable.zhuyin else { throw fail("\(syllable.id) 的拼法和注音不一致") }
            guard !syllable.ttsText.isEmpty, !syllable.ttsText.allSatisfy({ catalogGlyphs.contains(String($0)) }) else {
                throw fail("\(syllable.id) 的 tts_text 不得只是注音字形")
            }
            guard syllable.audioKey.hasPrefix("syllable_") else { throw fail("\(syllable.id) 的 audio_key 必須是 syllable_ 開頭") }
        }
    }

    /// 二階：第 1 題當教學、沒有干擾車；之後每題剛好一台干擾韻母車。
    private static func verifyMergeCars(_ episode: Episode, catalog: ZhuyinCatalog, fail: (String) -> ContentError) throws {
        guard let stage = episode.mergeCars else { return }
        guard (4...6).contains(stage.rounds.count) else { throw fail("\(episode.episodeID) 的二階必須是 4–6 題") }
        guard Set(stage.rounds.map(\.id)).count == stage.rounds.count else { throw fail("\(episode.episodeID) 的二階題目 id 重複") }
        /// 韻母車拆成符號 id；不是介音、韻母或結合韻就回傳 nil。
        func finalParts(_ car: String) -> [String]? {
            if let compound = catalog.compound(id: car) { return compound.parts }
            guard let symbol = catalog.symbol(id: car), symbol.group != .initial else { return nil }
            return [car]
        }
        for (index, round) in stage.rounds.enumerated() {
            guard let syllable = episode.syllable(id: round.syllable) else { throw fail("\(round.id) 的音節不存在") }
            if let word = round.word, episode.word(id: word) == nil { throw fail("\(round.id) 的詞不存在") }
            guard catalog.symbol(id: round.initialCar)?.group == .initial else { throw fail("\(round.id) 左邊的車必須是聲母") }
            guard let parts = finalParts(round.finalCar), round.distractors.allSatisfy({ finalParts($0) != nil }) else {
                throw fail("\(round.id) 右邊的車必須是介音、韻母或結合韻")
            }
            guard [round.initialCar] + parts == syllable.parts else { throw fail("\(round.id) 兩台車合起來和音節不一致") }
            guard round.distractors.count == (index == 0 ? 0 : 1) else { throw fail("\(round.id) 的干擾車數量不對") }
            guard !round.distractors.contains(round.finalCar) else { throw fail("\(round.id) 的干擾車和正解相同") }
        }
    }

    private static let catalogGlyphs = Set(ContentLoader.expectedGlyphs)
}

/// 拖曳：每張卡都有答案、答案指向存在的目標；每個順序都剛好是所有卡各一次。
enum ContractCheck {
    static func verify(_ drag: DragBeat, beatID: String) throws {
        func fail(_ message: String) -> ContentError { ContentError(file: beatID, message: message) }
        let items = Set(drag.items.map(\.id))
        switch drag.mode {
        case .match(let targets, let pairs):
            guard Set(pairs.keys) == items, Set(pairs.values).isSubset(of: targets.map(\.id)) else { throw fail("\(beatID) 的配對不完整") }
        case .group(let groups, let assignments):
            guard Set(assignments.keys) == items, Set(assignments.values).isSubset(of: groups.map(\.id)) else { throw fail("\(beatID) 的分組不完整") }
        case .order(let correct, let alternatives):
            // 注音拼讀可以有留在卡片區的干擾卡：正解必須是卡片的子集，且每張正解卡只出現一次。
            for order in [correct] + alternatives {
                guard order.count >= 2, Set(order).count == order.count, Set(order).isSubset(of: items) else {
                    throw fail("\(beatID) 的順序必須是現有卡片、而且不重複")
                }
            }
            guard Set(([correct] + alternatives).map { $0.joined(separator: "|") }).count == alternatives.count + 1 else {
                throw fail("\(beatID) 重複列出同一個順序")
            }
        }
    }
}
