import Testing
@testable import KidEducation

@MainActor
final class FakeSpeaker: LineSpeaker {
    private(set) var batches: [[SpeechLine]] = []
    var holdsEachLine = false
    private var gate: CheckedContinuation<Void, Never>?
    private var generation = 0

    func speak(_ lines: [SpeechLine], userInitiated: Bool, progress: @escaping (SpeechProgress) -> Void) async {
        stop()
        let mine = generation
        batches.append(lines)
        for index in lines.indices {
            guard mine == generation else { return }
            progress(.line(index))
            if holdsEachLine { await withCheckedContinuation { gate = $0 } }
        }
    }

    func finishLine() {
        let pending = gate
        gate = nil
        pending?.resume()
    }

    func stop() {
        generation += 1
        finishLine()
    }
}

@MainActor
@Suite("畫面狀態：鎖、提示、連點、進背景")
struct UnitStoreTests {
    private let speaker = FakeSpeaker()

    private func store(at beatID: String, hintDelay: Duration = .seconds(60), cooldown: Duration = .seconds(60),
                       deselect: Duration = .seconds(3)) throws -> UnitStore {
        let content = beatID.hasPrefix("u2_") || beatID.hasPrefix("u3_") || beatID.hasPrefix("u4_")
            ? (beatID.hasPrefix("u2_") ? DragFixtures.matchUnit() : beatID.hasPrefix("u3_") ? DragFixtures.groupUnit() : DragFixtures.orderUnit())
            : DragFixtures.choiceUnit()
        let store = UnitStore(content: content, speaker: speaker, hintDelay: hintDelay, nextCooldown: cooldown,
                              deselectDelay: deselect)
        let index = try #require(content.unit.beats.firstIndex { $0.id == beatID })
        store.startBeat = index
        store.start()
        return store
    }

    @Test("作答後鎖住輸入，回饋念完才解開")
    func locksUntilFeedbackFinishes() async throws {
        speaker.holdsEachLine = true
        let store = try store(at: "choice_b")
        store.send(.select("sym_b"))
        #expect(store.inputLocked)
        speaker.finishLine()
        try await Task.sleep(for: .milliseconds(50))
        speaker.finishLine()
        try await Task.sleep(for: .milliseconds(80))
        #expect(!store.inputLocked)
    }

    @Test("拖曳放對後可以前進")
    func dragUnlocksNext() throws {
        let store = try store(at: "u2_gate2_blanks")
        store.send(.dragPlace(item: "cup_star", target: "blank_what"))
        store.send(.dragPlace(item: "place_table", target: "blank_where"))
        store.send(.dragCheck)
        #expect(store.engine.canProceed)
    }
}
