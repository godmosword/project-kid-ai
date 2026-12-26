import Foundation
import Testing
@testable import KidEducation

enum RepoContent {
    static let directory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("content/zhuyin")

    static let episodesDirectory = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .appendingPathComponent("content/episodes")

    static func course() throws -> ZhuyinCourse { try ContentLoader.loadCourse(directory: directory) }

    static func episodes() throws -> EpisodeCatalog {
        try ContentLoader.loadEpisodes(directory: episodesDirectory, catalog: try course().catalog)
    }
}

@Suite("注音課程資料")
struct ZhuyinContentTests {
    @Test("37 個注音符號完整：21 聲母、3 介音、13 韻母")
    func thirtySevenSymbols() throws {
        let catalog = try RepoContent.course().catalog
        #expect(catalog.symbols.count == 37)
        #expect(catalog.symbols.map(\.symbol) == ContentLoader.expectedGlyphs)
        #expect(catalog.symbols.filter { $0.group == .initial }.count == 21)
        #expect(catalog.symbols.filter { $0.group == .medial }.count == 3)
        #expect(catalog.symbols.filter { $0.group == .final }.count == 13)
        #expect(catalog.tones.map(\.tone) == [1, 2, 3, 4, 5])
        #expect(catalog.symbols.allSatisfy { !$0.ttsText.isEmpty && PronunciationAudioKey.isValid($0.audioKey) })
    }

    @Test("課程 JSON 能嚴格載入，等級依序為 L1 到 L4")
    func loadsLevelsInOrder() throws {
        let course = try RepoContent.course()
        #expect(course.levels.map(\.level) == [1, 2, 3, 4])
        #expect(course.levels.map(\.levelID) == ["lvl1_symbols", "lvl2_tones", "lvl3_spelling", "lvl4_mixed"])
        #expect(course.levels[0].unlockRequires.isEmpty)
        #expect(course.levels[1].unlockRequires == ["lvl1_symbols"])
        #expect(course.levels[2].unlockRequires == ["lvl2_tones"])
        #expect(course.levels[3].unlockRequires == ["lvl3_spelling"])
        let l1Symbols = Set(course.levels[0].lessons.flatMap(\.activities).compactMap { activity -> String? in
            if case .symbolCard(_, let id, _) = activity { return id }
            return nil
        })
        #expect(l1Symbols == Set(course.catalog.symbols.map(\.id)))
    }

    @Test("App 內打包的內容和 repo 一致")
    func bundledMatchesRepo() throws {
        #expect(try ContentLoader.bundledCourse() == RepoContent.course())
    }

    @Test("缺少符號或引用不存在的 id 會失敗")
    func rejectsBrokenCourse() throws {
        let course = try RepoContent.course()
        var symbols = course.catalog.symbols
        symbols.removeLast()
        let broken = ZhuyinCourse(
            catalog: ZhuyinCatalog(kind: "zhuyin_symbols", schemaVersion: "1.0.0", symbols: symbols, tones: course.catalog.tones, compounds: course.catalog.compounds),
            levels: course.levels
        )
        #expect(throws: ContentError.self) { try ZhuyinContractCheck.verify(broken) }
    }

    @Test("未知題型與未知欄位的活動會解碼失敗")
    func rejectsUnknownActivity() {
        let json = #"{"type":"dance","id":"act_x"}"#
        #expect(throws: (any Error).self) { try JSONDecoder().decode(ZhuyinActivity.self, from: Data(json.utf8)) }
    }
}
