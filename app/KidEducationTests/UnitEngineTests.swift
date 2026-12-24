import Testing
@testable import KidEducation

@Suite("單元流程")
struct UnitEngineTests {
    @Test("從頭走到尾，每一步都能前進，最後結束")
    func walksWholeUnit() throws {
        var e = UnitEngine(content: DragFixtures.choiceUnit())
        var spoken = e.start()
        var steps = 0
        while e.phase != .finished, steps < 20 {
            steps += 1
            if case .question = e.phase, let q = e.question {
                spoken += e.send(.select((q.correct ?? q.options.map(\.id)).first!))
            }
            spoken += e.send(.next)
        }
        #expect(e.phase == .finished)
        #expect(spoken.contains { $0.text == "我們來認符號" })
        #expect(spoken.contains { $0.text == "答對了" })
    }

    @Test("答錯一次會停用該選項，再答對可以前進")
    func wrongThenRight() {
        var e = UnitEngine(content: DragFixtures.choiceUnit())
        _ = e.start()
        _ = e.send(.next)
        let lines = e.send(.select("sym_p"))
        #expect(lines.map(\.text) == ["再試一次"])
        guard case .question(let q) = e.phase else {
            Issue.record("應該停在選擇題")
            return
        }
        #expect(q.disabled.contains("sym_p"))
        _ = e.send(.select("sym_b"))
        #expect(e.canProceed)
    }
}
