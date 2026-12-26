import XCTest

/// 冷啟動直接進入 ep-6 一階聽聲音找車車。
final class FlowFindCarLaunch: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        let home = Flow.element(app, "findcar.home")
        Flow.waitHittable(Flow.element(app, "listen.play"))
        Frames.begin()
        Frames.until("進入聽聲音找車車") { home.exists && Flow.element(app, "option.car_ambulance_anan").exists }
        Frames.end()
    }
}

/// 點錯有溫和回饋，再點對可以前進。
final class FlowFindCarWrongThenRight: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        let play = Flow.element(app, "listen.play")
        Flow.waitHittable(play)
        Frames.begin()
        Frames.tap(Flow.element(app, "option.car_bus_blue"), until: "看到再試一次") {
            Flow.element(app, "feedback").exists
        }
        Frames.tap(Flow.element(app, "option.car_ambulance_anan"), until: "看到下一步") {
            Flow.element(app, "unit.next").exists
        }
        Frames.end()
    }
}

/// 打完一局到完成頁，長按 X 離開後仍可再進入，進度已在完成頁寫入。
final class FlowFindCarCompleteHoldExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "listen.play"))
        Frames.begin()
        playRound(app, answer: "car_ambulance_anan")
        playRound(app, answer: "car_bus_blue")
        playRound(app, answer: "car_excavator_dongdong")
        playRound(app, answer: "car_tricycle")
        let celebrate = Flow.element(app, "lesson.celebrate")
        Frames.until("看到完成頁") { celebrate.exists && Flow.element(app, "game.playAgain").exists }
        Frames.press(Flow.element(app, "unit.exit"), forDuration: 1.6)
        Frames.until("長按離開後回到找車車") {
            Flow.element(app, "findcar.home").exists && Flow.element(app, "option.car_ambulance_anan").exists
        }
        Frames.end()
    }
}

/// 打完一局按「再玩一次」，回到第 1 題。
final class FlowFindCarPlayAgain: FlowTestCase {
    @MainActor
    func testFlow() {
        // 從最後一題開始準備前置狀態；要證明的是「完成 → 再玩一次 → 第 1 題」。
        let app = Flow.launch(round: 3)
        Flow.waitHittable(Flow.element(app, "listen.play"))
        Frames.begin()
        playRound(app, answer: "car_tricycle")
        Frames.tap(Flow.element(app, "game.playAgain"), until: "回到第 1 題") {
            // 第 1 題只有救護車和巴士兩張卡
            Flow.element(app, "option.car_ambulance_anan").exists && !Flow.element(app, "option.car_tricycle").exists
        }
        Frames.end()
    }
}

@MainActor
private func playRound(_ app: XCUIApplication, answer: String) {
    let option = Flow.element(app, "option.\(answer)")
    Frames.tap(option, until: "答對後可以前進") { Flow.element(app, "unit.next").exists }
    Frames.tap(Flow.element(app, "unit.next"))
}

/// `control-kideducation snapshot`：把目前畫面的無障礙元素樹寫到握手資料夾（tree.txt）。
final class SnapshotTree: FlowTestCase {
    @MainActor
    func testSnapshot() {
        let arguments = (ProcessInfo.processInfo.environment["KIDEDUCATION_LAUNCH"] ?? "").split(separator: " ").map(String.init)
        let app = XCUIApplication()
        app.launchArguments = arguments.isEmpty ? ["-resetProgress"] : arguments
        app.launch()
        Flow.waitHittable(Flow.element(app, "unit.exit"))
        guard let directory = Handshake.directory else { return }
        try? app.debugDescription.write(to: directory.appendingPathComponent("tree.txt"), atomically: true, encoding: .utf8)
    }
}
