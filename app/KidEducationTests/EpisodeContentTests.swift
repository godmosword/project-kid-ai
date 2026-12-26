import Foundation
import Testing
@testable import KidEducation

@Suite("車車小遊戲內容")
struct EpisodeContentTests {
    @Test("repo 裡的 ep-6 能嚴格載入，一階有 4 題")
    func loadsFindCarEpisode() throws {
        let catalog = try RepoContent.episodes()
        #expect(catalog.index.episodes == ["ep_06"])
        let episode = try #require(catalog.episode(id: "ep_06"))
        #expect(episode.title == "安安救護車")
        #expect(episode.sourceSlug == "ep-6")
        #expect(episode.findCar.rounds.count == 4)
        #expect(episode.characters.count == 5)
        for round in episode.findCar.rounds {
            #expect((2...3).contains(round.options.count))
            let answer = try #require(episode.answerCharacterID(for: round))
            #expect(round.options.contains(answer))
        }
    }

    @Test("App 內打包的 episodes 和 repo 一致")
    func bundledMatchesRepo() throws {
        let course = try ContentLoader.bundledCourse()
        #expect(try ContentLoader.bundledEpisodes(catalog: course.catalog) == RepoContent.episodes())
    }

    @Test("開頭音題的干擾車不得和正解同一個開頭音")
    func rejectsSharedInitialDistractor() throws {
        var episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let round = episode.findCar.rounds[3]
        #expect(round.prompt == .initial)
        #expect(episode.answerCharacterID(for: round) == "car_tricycle")
        #expect(!round.options.contains("car_racer_red"))
    }

    @Test("二階有 4 題，第 1 題沒有干擾車，之後各一台")
    func loadsMergeStage() throws {
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        let rounds = try #require(episode.mergeCars?.rounds)
        #expect(rounds.map(\.distractors.count) == [0, 1, 1, 1])
        #expect(rounds.map { episode.syllable(id: $0.syllable)?.zhuyin } == ["ㄅㄚ", "ㄔㄜ", "ㄏㄨㄚ", "ㄉㄥ"])
    }

    @Test("二階內容不合規則就載入失敗", arguments: [
        (#""syllable": "syl_ba""#, #""syllable": "syl_missing""#),
        (#""initial_car": "sym_b""#, #""initial_car": "sym_o""#),
        (#""initial_car": "sym_b""#, #""initial_car": "sym_p""#),
        (#""final_car": "cmp_ua""#, #""final_car": "sym_p""#),
        (#""zhuyin": "ㄅㄚ","#, #""zhuyin": "ㄅㄜ","#),
        (#""tts_text": "巴","#, #""tts_text": "ㄅㄚ","#),
        (#""id": "m2""#, #""id": "m1""#),
        (#""distractors": ["sym_e"]"#, #""distractors": []"#),
        (#""distractors": ["sym_e"]"#, #""distractors": ["cmp_ua"]"#),
        (#""distractors": ["sym_e"]"#, #""distractors": ["sym_missing"]"#),
        (#""distractors": ["sym_e"]"#, #""distractors": ["sym_p"]"#),
    ])
    func rejectsBadMerge(original: String, replacement: String) throws {
        let catalog = try RepoContent.course().catalog
        #expect(throws: ContentError.self) {
            try Self.load(catalog: catalog) { $0.replacingOccurrences(of: original, with: replacement) }
        }
    }

    @Test("沒有二階的單集仍能載入")
    func loadsWithoutMerge() throws {
        let catalog = try RepoContent.course().catalog
        let episodes = try Self.load(catalog: catalog) { json in
            var root = try #require(try JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
            var stages = try #require(root["stages"] as? [String: Any])
            stages["merge_cars"] = nil
            root["stages"] = stages
            root["syllables"] = nil
            return String(decoding: try JSONSerialization.data(withJSONObject: root), as: UTF8.self)
        }
        #expect(episodes.episodes.first?.mergeCars == nil)
    }

    /// 把 repo 的 ep-6 改過之後，放進暫存資料夾載入。改了卻沒有變化就算測試寫錯。
    private static func load(catalog: ZhuyinCatalog, change: (String) throws -> String) throws -> EpisodeCatalog {
        let source = RepoContent.episodesDirectory
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("ep-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.copyItem(at: source.appendingPathComponent("index.json"),
                                         to: directory.appendingPathComponent("index.json"))
        let json = try String(contentsOf: source.appendingPathComponent("ep-06.json"), encoding: .utf8)
        let changed = try change(json)
        try #require(changed != json)
        try Data(changed.utf8).write(to: directory.appendingPathComponent("ep-06.json"))
        return try ContentLoader.loadEpisodes(directory: directory, catalog: catalog)
    }

    @Test("未知欄位會解碼失敗")
    func rejectsUnknownField() {
        let json = """
        {"kind":"episode_index","schema_version":"1.0.0","episodes":["ep_06"],"extra":true}
        """
        #expect(throws: (any Error).self) {
            try JSONDecoder().decode(EpisodeIndex.self, from: Data(json.utf8))
        }
    }
}
