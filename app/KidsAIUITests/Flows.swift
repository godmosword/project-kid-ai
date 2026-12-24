import XCTest

/// 地圖 → 點 L1 符號認讀 → 進入關卡外框。
final class FlowMapToUnit1: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        let island = Flow.element(app, "map.island.0")
        Flow.waitHittable(island)
        Frames.begin()
        Frames.tap(island)
        let preview = Flow.element(app, "level.preview")
        Frames.until("進入 L1 關卡外框") { preview.exists && !island.exists }
        Frames.end()
    }
}

/// 長按離開：從 L1 外框長按 X 回地圖。
final class FlowHoldToExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        let island = Flow.element(app, "map.island.0")
        Flow.waitHittable(island)
        Frames.tap(island)
        let preview = Flow.element(app, "level.preview")
        Flow.waitHittable(Flow.element(app, "unit.exit"))
        XCTAssertTrue(preview.exists)
        let exit = Flow.element(app, "unit.exit")
        Flow.waitHittable(exit)
        Frames.begin()
        Frames.press(exit, forDuration: 1.6)
        Frames.until("回到地圖") { Flow.hittable(island) }
        Frames.end()
    }
}

/// `control-kidsai snapshot`：把目前畫面的無障礙元素樹寫到握手資料夾（tree.txt）。
final class SnapshotTree: FlowTestCase {
    @MainActor
    func testSnapshot() {
        let arguments = (ProcessInfo.processInfo.environment["KIDSAI_LAUNCH"] ?? "").split(separator: " ").map(String.init)
        let app = XCUIApplication()
        app.launchArguments = arguments
        app.launch()
        Flow.waitHittable(Flow.element(app, arguments.isEmpty ? "map.island.0" : "unit.exit"))
        guard let directory = Handshake.directory else { return }
        try? app.debugDescription.write(to: directory.appendingPathComponent("tree.txt"), atomically: true, encoding: .utf8)
    }
}
