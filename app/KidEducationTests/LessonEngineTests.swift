import Testing
@testable import KidEducation

@Suite("互動題型判定")
struct LessonEngineTests {
    @Test("聽選：選到答案才算對")
    func listenPickJudgement() {
        #expect(ZhuyinJudge.pick(selected: "sym_b", answer: "sym_b"))
        #expect(!ZhuyinJudge.pick(selected: "sym_p", answer: "sym_b"))
    }

    @Test("聲調：選到該聲才算對")
    func toneJudgement() {
        #expect(ZhuyinJudge.tone(selected: "tone_3", answer: "tone_3"))
        #expect(!ZhuyinJudge.tone(selected: "tone_1", answer: "tone_3"))
    }

    @Test("拼讀：依序排出正解才算對，干擾卡不影響")
    func spellJudgement() {
        #expect(ZhuyinJudge.spell(placedOrder: ["sym_b", "sym_a"], correct: ["sym_b", "sym_a"]))
        #expect(!ZhuyinJudge.spell(placedOrder: ["sym_a", "sym_b"], correct: ["sym_b", "sym_a"]))
        #expect(!ZhuyinJudge.spell(placedOrder: ["sym_b"], correct: ["sym_b", "sym_a"]))
    }

    @Test("發音參照能對到符號、聲調與詞彙")
    func pronunciationMapping() {
        #expect(ZhuyinJudge.pronunciationItem(for: ZhuyinAudioRef(kind: "symbol", id: "sym_b", text: nil)) == .symbol("sym_b"))
        #expect(ZhuyinJudge.pronunciationItem(for: ZhuyinAudioRef(kind: "tone", id: "tone_4", text: nil)) == .tone(4))
        #expect(ZhuyinJudge.pronunciationItem(for: ZhuyinAudioRef(kind: "word", id: "word_ba4ba5", text: "爸爸")) == .word("word_ba4ba5"))
    }

    @Test("二拼含干擾卡時，格子放滿正解就算完成")
    func spellDragAllowsDistractors() throws {
        let course = try RepoContent.course()
        let activity = try #require(course.levels[2].lessons[0].activities.first { activity in
            if case .spellDrag = activity { return true }
            return false
        })
        let beat = try #require(ZhuyinDragAdapter.dragBeat(for: activity))
        try ContractCheck.verify(beat, beatID: activity.id)
        var engine = UnitEngine(content: try #require(ZhuyinDragAdapter.unitContent(for: activity)))
        _ = engine.start()
        guard case .spellDrag(_, _, _, _, let order, _, _) = activity else {
            Issue.record("應該是拼讀題")
            return
        }
        for (index, item) in order.enumerated() {
            _ = engine.send(.dragPlace(item: item, target: UnitEngine.orderSlotPrefix + "\(index + 1)"))
        }
        #expect(engine.dragReadyToCheck({
            if case .drag(let state) = engine.phase { return state }
            return DragState()
        }()))
        _ = engine.send(.dragCheck)
        guard case .drag(let state) = engine.phase else {
            Issue.record("應該停在拖曳")
            return
        }
        #expect(state.outcome == .success)
        #expect(engine.canProceed)
    }

    @Test("課程標籤：符號顯示注音，詞彙顯示國字")
    func labels() throws {
        let catalog = try RepoContent.course().catalog
        #expect(ZhuyinLabel.option("sym_b", catalog: catalog) == "ㄅ")
        #expect(ZhuyinLabel.option("word_ba4ba5", catalog: catalog, labels: ["word_ba4ba5": "爸爸"]) == "爸爸")
        #expect(ZhuyinLabel.toneName(5) == "輕聲")
    }
}
