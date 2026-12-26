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

/// 冷啟動後從一階第 1 題按「玩合體」，合起第一題。
final class FlowMergeCarsFromFindCar: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch()
        Flow.waitHittable(Flow.element(app, "game.toMerge"))
        Frames.begin()
        Frames.tap(Flow.element(app, "game.toMerge"), until: "進入兩台車車合體") {
            Flow.element(app, "merge.initial.sym_b").exists
        }
        MergeFlow.merge(app, initial: "sym_b", final: "sym_a")
        Frames.end()
    }
}

/// 從第 2 題開始：先點韻母車只提示順序；點干擾車「再試一次」；再點對就合體。
final class FlowMergeCarsWrongThenRight: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(stage: "merge_cars", round: 1)
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_ch"))
        Frames.begin()
        Frames.tap(Flow.element(app, "merge.final.sym_e"), until: "看到先點這台") {
            MergeFlow.feedback(app, is: "先點這台")
        }
        Frames.tap(Flow.element(app, "merge.initial.sym_ch"), until: "聲母車已選") {
            Flow.element(app, "merge.initial.sym_ch").isSelected
        }
        Frames.tap(Flow.element(app, "merge.final.sym_a"), until: "看到再試一次") {
            MergeFlow.feedback(app, is: "再試一次")
        }
        Frames.tap(Flow.element(app, "merge.final.sym_e"), until: "合體") { Flow.element(app, "merge.result").exists }
        Frames.end()
    }
}

/// 打完二階 4 題到完成頁，長按 X 回到找車車。
final class FlowMergeCarsCompleteHoldExit: FlowTestCase {
    @MainActor
    func testFlow() {
        let app = Flow.launch(stage: "merge_cars")
        Flow.waitHittable(Flow.element(app, "merge.initial.sym_b"))
        Frames.begin()
        for (initial, final) in [("sym_b", "sym_a"), ("sym_ch", "sym_e"), ("sym_h", "cmp_ua"), ("sym_d", "sym_eng")] {
            MergeFlow.merge(app, initial: initial, final: final)
            Frames.tap(Flow.element(app, "unit.next"))
        }
        Frames.until("看到二階完成頁") {
            Flow.element(app, "lesson.celebrate").exists && Flow.element(app, "merge.playAgain").exists
        }
        Frames.press(Flow.element(app, "unit.exit"), forDuration: 1.6)
        Frames.until("長按離開後回到找車車") { Flow.element(app, "findcar.home").exists }
        Frames.end()
    }
}

@MainActor
private enum MergeFlow {
    /// 還沒有回饋時元素不存在，直接讀 label 會讓測試失敗。
    static func feedback(_ app: XCUIApplication, is text: String) -> Bool {
        let element = Flow.element(app, "feedback")
        return element.exists && element.label == text
    }

    static func merge(_ app: XCUIApplication, initial: String, final: String) {
        let head = Flow.element(app, "merge.initial.\(initial)")
        Frames.tap(head, until: "聲母車已選") { head.isSelected }
        Frames.tap(Flow.element(app, "merge.final.\(final)"), until: "合體") { Flow.element(app, "merge.result").exists }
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
