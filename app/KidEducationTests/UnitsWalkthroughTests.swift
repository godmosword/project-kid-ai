import Testing
@testable import KidEducation

@Suite("課程從頭走到尾")
struct UnitsWalkthroughTests {
    @Test("L1 每一課都有認讀卡，37 個符號都出現")
    func level1CoversAllSymbols() throws {
        let course = try RepoContent.course()
        let cards = course.levels[0].lessons.flatMap(\.activities).compactMap { activity -> String? in
            if case .symbolCard(_, let id, _) = activity { return id }
            return nil
        }
        #expect(Set(cards) == Set(course.catalog.symbols.map(\.id)))
        #expect(course.levels[0].lessons.allSatisfy { $0.required })
    }

    @Test("L2 有四聲與輕聲，L3 有二拼與三拼，L4 有詞彙與綜合題")
    func laterLevelsHaveExpectedActivities() throws {
        let course = try RepoContent.course()
        let l2 = course.levels[1].lessons.flatMap(\.activities)
        #expect(l2.contains { if case .tonePick = $0 { true } else { false } })
        let l3 = course.levels[2].lessons.flatMap(\.activities)
        let spells = l3.compactMap { activity -> Int? in
            if case .spellDrag(_, _, _, _, let order, _, _) = activity { return order.count }
            return nil
        }
        #expect(spells.contains(2) && spells.contains(3))
        let l4 = course.levels[3].lessons.flatMap(\.activities)
        #expect(l4.contains { if case .listenPick(_, let audio, _, _, _) = $0 { audio.kind == "word" } else { false } })
        #expect(l4.contains { if case .matchDrag = $0 { true } else { false } })
    }

    @Test("選擇題單元可以從頭走到完成頁")
    func choiceUnitWalkthrough() {
        var e = UnitEngine(content: DragFixtures.choiceUnit())
        _ = e.start()
        var steps = 0
        while e.phase != .finished, steps < 20 {
            steps += 1
            if case .question = e.phase, let q = e.question {
                _ = e.send(.select(q.correct?.first ?? q.options[0].id))
            }
            _ = e.send(.next)
        }
        #expect(e.phase == .finished)
    }
}
