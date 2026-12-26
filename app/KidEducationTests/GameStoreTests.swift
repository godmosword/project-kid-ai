import Foundation
import Testing
@testable import KidEducation

@MainActor
final class ImmediateSpeaker: LineSpeaker {
    func speak(_ lines: [SpeechLine], userInitiated: Bool, progress: @escaping (SpeechProgress) -> Void) async {
        lines.indices.forEach { progress(.line($0)) }
    }

    func stop() {}
}

@MainActor
@Suite("聽聲音找車車狀態")
struct GameStoreTests {
    private func makeStore(startRound: Int = 0) throws -> GameStore {
        let course = try RepoContent.course()
        let episode = try #require(try RepoContent.episodes().episode(id: "ep_06"))
        return GameStore(
            episode: episode,
            catalog: course.catalog,
            pronunciation: MockPronunciationProvider(),
            speaker: ImmediateSpeaker(),
            startRound: startRound
        )
    }

    private func waitUntilUnlocked(_ store: GameStore) async throws {
        for _ in 0..<40 where store.inputLocked {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(!store.inputLocked)
    }

    @Test("答錯可重試，答對才能前進")
    func wrongThenRight() async throws {
        let store = try makeStore()
        store.start()
        try await waitUntilUnlocked(store)
        let answer = try #require(store.episode.answerCharacterID(for: store.round))
        let wrong = try #require(store.round.options.first { $0 != answer })
        store.select(wrong)
        #expect(store.outcome == nil)
        #expect(store.wrongAttempts == 1)
        #expect(store.feedback == "再試一次")
        #expect(store.hintCharacterID == answer)
        #expect(!store.canAdvance)
        try await waitUntilUnlocked(store)
        store.select(answer)
        #expect(store.outcome != nil)
        #expect(store.feedback == "答對了！")
        #expect(store.canAdvance)
        #expect(store.starsEarned == 0)
    }

    @Test("四題都答對後進入完成頁並給 3 顆星")
    func completesWithThreeStars() async throws {
        let store = try makeStore()
        store.start()
        for _ in 0..<store.roundCount {
            try await waitUntilUnlocked(store)
            let answer = try #require(store.episode.answerCharacterID(for: store.round))
            store.select(answer)
            store.advance()
        }
        #expect(store.phase == .celebrate)
        #expect(store.starsEarned == 3)
        #expect(store.wrongAttempts == 0)
    }

    @Test("玩合體只在第 1 題還沒點過車時出現")
    func untouchedOnlyBeforeFirstTap() async throws {
        let store = try makeStore()
        store.start()
        #expect(store.isUntouched)
        try await waitUntilUnlocked(store)
        let answer = try #require(store.episode.answerCharacterID(for: store.round))
        store.select(try #require(store.round.options.first { $0 != answer }))
        #expect(!store.isUntouched)
        try await waitUntilUnlocked(store)
        store.select(answer)
        store.advance()
        #expect(store.roundIndex == 1)
        #expect(!store.isUntouched)
        #expect(try !makeStore(startRound: 1).isUntouched)
    }

    @Test("錯過仍完成至少 1 顆星")
    func starsDropAfterMisses() async throws {
        let store = try makeStore()
        store.start()
        try await waitUntilUnlocked(store)
        let answer = try #require(store.episode.answerCharacterID(for: store.round))
        let wrong = try #require(store.round.options.first { $0 != answer })
        store.select(wrong)
        try await waitUntilUnlocked(store)
        store.select(wrong)
        try await waitUntilUnlocked(store)
        store.select(wrong)
        try await waitUntilUnlocked(store)
        store.select(answer)
        store.advance()
        for _ in 1..<store.roundCount {
            try await waitUntilUnlocked(store)
            store.select(try #require(store.episode.answerCharacterID(for: store.round)))
            store.advance()
        }
        #expect(store.phase == .celebrate)
        #expect(store.wrongAttempts == 3)
        #expect(store.starsEarned == 1)
    }
}

/// 把念詞、停止照順序記下來，用來確認新的一局沒有被舊的一局切斷。
@MainActor
final class RecordingPronunciation: PronunciationProvider {
    enum Event: Equatable {
        case play(PronunciationItem)
        case stop
    }

    var events: [Event] = []
    var plays: [Event] { events.filter { $0 != .stop } }

    func play(_ item: PronunciationItem) async { events.append(.play(item)) }
    func stop() { events.append(.stop) }
    func canPlay(_ item: PronunciationItem) -> Bool { true }
}

@MainActor
@Suite("換新的一局會自動念第一題")
struct GameRestartTests {
    private func check(finishFirst: Bool, _ restart: (AppModel) -> Void) async throws {
        let suite = "progress.restart.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let pronunciation = RecordingPronunciation()
        let model = AppModel(progress: ProgressStore(defaults: defaults, key: "progress.v1"),
                             speaker: ImmediateSpeaker(), pronunciation: pronunciation)
        let old = try #require(model.gameStore)
        old.start()
        try await settle(old)
        if finishFirst {
            for _ in 0..<old.roundCount {
                old.select(try #require(old.episode.answerCharacterID(for: old.round)))
                old.advance()
                try await settle(old)
            }
            #expect(old.phase == .celebrate)
        }
        pronunciation.events = []

        restart(model)

        let new = try #require(model.gameStore)
        #expect(new !== old)
        #expect(new.roundIndex == 0)
        #expect(new.phase == .play)
        try await settle(new)
        let word = try #require(new.episode.word(id: new.round.target))
        #expect(pronunciation.plays == [.play(.word(word.audioKey))])
        #expect(pronunciation.events.last == .play(.word(word.audioKey)))
    }

    private func settle(_ store: GameStore) async throws {
        for _ in 0..<100 where store.inputLocked {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(!store.inputLocked)
    }

    @Test("完成頁按再玩一次")
    func playAgain() async throws {
        try await check(finishFirst: true) { $0.finishGame() }
    }

    @Test("完成頁長按 X")
    func holdExitFromCelebrate() async throws {
        try await check(finishFirst: true) { $0.exitGame() }
    }

    @Test("玩到一半長按 X")
    func holdExitMidGame() async throws {
        try await check(finishFirst: false) { $0.exitGame() }
    }
}

@MainActor
@Suite("完成頁出現就寫入車車進度")
struct GameProgressTests {
    private func makeModel() -> (AppModel, ProgressStore, UserDefaults, String) {
        let suite = "progress.game.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        return (AppModel(progress: progress), progress, defaults, suite)
    }

    private func finishGame(_ model: AppModel) throws {
        let store = try #require(model.gameStore)
        store.start()
        for _ in 0..<store.roundCount {
            store.pause()
            store.select(try #require(store.episode.answerCharacterID(for: store.round)))
            store.advance()
        }
        #expect(store.phase == .celebrate)
    }

    @Test("看到完成頁就記為完成，不必按離開按鈕")
    func celebratePersistsWithoutLeaving() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        try finishGame(model)
        #expect(!progress.isCompleted("ep_06.find_car"))
        model.persistCelebrationIfNeeded()
        #expect(progress.isCompleted("ep_06.find_car"))
        #expect(progress.stars(for: "ep_06.find_car") == 3)
        #expect(progress.item("ep_06.find_car").attempts == 1)
    }

    @Test("完成頁長按離開後進度仍在，也不重複累加 attempts")
    func holdExitKeepsProgressOnce() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        try finishGame(model)
        model.persistCelebrationIfNeeded()
        model.exitGame()
        #expect(progress.isCompleted("ep_06.find_car"))
        #expect(progress.item("ep_06.find_car").attempts == 1)
        #expect(model.gameStore?.phase == .play)
    }

    @Test("還沒到完成頁就離開，這局不算完成")
    func leavingBeforeCelebrateDoesNotComplete() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        model.gameStore?.start()
        model.exitGame()
        #expect(!progress.isCompleted("ep_06.find_car"))
    }
}
