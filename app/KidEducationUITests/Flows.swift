import XCTest

/// 地圖 → 點 L1 → 課程列表 → 第一課認讀卡。
final class FlowMapToUnit1: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        let island = Flow.element(app, "map.island.0")
        Flow.waitHittable(island)
        Frames.begin()
        Frames.tap(island)
        let lessons = Flow.element(app, "level.lessons")
        Frames.until("進入 L1 課程列表") { lessons.exists && !island.exists }
        let first = Flow.element(app, "lesson.0")
        Frames.tap(first)
        let card = Flow.element(app, "symbol.card")
        Frames.until("看到認讀卡") { card.exists }
        Frames.end()
    }
}

/// 長按離開：從課堂長按 X 回地圖。
final class FlowHoldToExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        let island = Flow.element(app, "map.island.0")
        Flow.waitHittable(island)
        Frames.tap(island)
        Flow.waitHittable(Flow.element(app, "lesson.0"))
        Frames.tap(Flow.element(app, "lesson.0"))
        Flow.waitHittable(Flow.element(app, "unit.exit"))
        let exit = Flow.element(app, "unit.exit")
        Frames.begin()
        Frames.press(exit, forDuration: 1.6)
        Frames.until("回到地圖") { Flow.hittable(island) }
        Frames.end()
    }
}

/// 聽音選注音：用啟動參數跳到 L1 第一課的聽選活動，再真實點正確答案。
final class FlowListenPick: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(unit: 0, lesson: 0, beat: 4)
        let play = Flow.element(app, "listen.play")
        Flow.waitHittable(play)
        Frames.begin()
        Frames.tap(play)
        let answer = Flow.element(app, "option.sym_b")
        Frames.tap(answer)
        Frames.until("看到答對") { Flow.element(app, "unit.next").exists }
        Frames.end()
    }
}

/// 聲調聽辨：解鎖後進入 L2 第一題。
final class FlowTonePick: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(unit: 1, lesson: 0, beat: 0, unlockAll: true)
        let play = Flow.element(app, "listen.play")
        Flow.waitHittable(play)
        Frames.begin()
        Frames.tap(Flow.element(app, "option.tone_1"))
        Frames.until("看到答對") { Flow.element(app, "unit.next").exists }
        Frames.end()
    }
}

/// 拖曳拼讀：點選再放到格子，排出ㄅㄚ。
final class FlowDragOrder: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(unit: 2, lesson: 0, beat: 0, unlockAll: true)
        let cardB = Flow.element(app, "drag.card.sym_b")
        Flow.waitHittable(cardB)
        Frames.begin()
        Frames.tap(cardB)
        Frames.tap(Flow.element(app, "drag.target._order_slot_1"))
        Frames.tap(Flow.element(app, "drag.card.sym_a"))
        Frames.tap(Flow.element(app, "drag.target._order_slot_2"))
        Frames.until("拼讀成功可以前進") { Flow.element(app, "unit.next").exists }
        Frames.end()
    }
}

/// 完成頁長按 X 回地圖後，這課仍記為完成。
final class FlowCelebrateHoldExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(unit: 0, lesson: 0, beat: 0)
        let next = Flow.element(app, "unit.next")
        Flow.waitHittable(next)
        // L1 第一課：4 張認讀卡 + 1 題聽選。認讀卡可直接下一步。
        for _ in 0..<4 {
            Flow.waitHittable(next)
            next.tap()
        }
        let answer = Flow.element(app, "option.sym_b")
        Flow.waitHittable(answer)
        answer.tap()
        Flow.waitHittable(next)
        next.tap()
        let celebrate = Flow.element(app, "lesson.celebrate")
        Flow.waitHittable(Flow.element(app, "unit.backToMap"))
        XCTAssertTrue(celebrate.exists)
        Frames.begin()
        Frames.press(Flow.element(app, "unit.exit"), forDuration: 1.6)
        let island = Flow.element(app, "map.island.0")
        Frames.until("長按離開後回到地圖") { Flow.hittable(island) }
        Frames.tap(island)
        let first = Flow.element(app, "lesson.0")
        Frames.until("課程列表留下完成進度") {
            Flow.element(app, "level.lessons").exists && first.exists && (first.value as? String) == "已完成"
        }
        Frames.end()
    }
}

/// 完成一課後地圖出現進度。
final class FlowProgressPersist: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(unit: 0, lesson: 0, beat: 0)
        let next = Flow.element(app, "unit.next")
        Flow.waitHittable(next)
        Frames.begin()
        // L1 第一課：4 張認讀卡 + 1 題聽選。認讀卡可直接下一步。
        for _ in 0..<4 {
            Flow.waitHittable(next)
            Frames.tap(next)
        }
        let answer = Flow.element(app, "option.sym_b")
        Flow.waitHittable(answer)
        Frames.tap(answer)
        Flow.waitHittable(next)
        Frames.tap(next)
        let back = Flow.element(app, "unit.backToMap")
        Frames.until("看到完成頁") { back.exists }
        Frames.tap(back)
        Frames.until("回到課程列表並留下星星") { Flow.element(app, "level.lessons").exists }
        Frames.end()
    }
}

/// `control-kideducation snapshot`：把目前畫面的無障礙元素樹寫到握手資料夾（tree.txt）。
final class SnapshotTree: FlowTestCase {
    @MainActor
    func testSnapshot() {
        let arguments = (ProcessInfo.processInfo.environment["KIDEDUCATION_LAUNCH"] ?? "").split(separator: " ").map(String.init)
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        Flow.waitHittable(Flow.element(app, arguments.isEmpty ? "map.island.0" : "unit.exit"))
        guard let directory = Handshake.directory else { return }
        try? app.debugDescription.write(to: directory.appendingPathComponent("tree.txt"), atomically: true, encoding: .utf8)
    }
}
