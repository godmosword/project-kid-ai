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
