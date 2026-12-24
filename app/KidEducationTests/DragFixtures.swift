import Foundation
@testable import KidEducation

/// 拖曳引擎測試用的合成單元，不依賴舊的 AI 課程 JSON。
enum DragFixtures {
    static let feedback = Feedback.graded("排好了", "再排一次", "答案在這裡")

    static func option(_ id: String, _ label: String, sound: String? = nil, script: String? = nil) -> Option {
        Option(id: id, label: label, sound: sound, soundScript: script, a11yLabel: script == nil ? nil : label)
    }

    static func matchUnit() -> UnitContent {
        let drag = DragBeat(
            prompt: TextItem(id: "p_match", zhHant: "把杯子放好"),
            items: [option("cup_star", "杯子"), option("place_table", "桌子")],
            mode: .match(
                targets: [option("blank_what", "什麼"), option("blank_where", "哪裡")],
                pairs: ["cup_star": "blank_what", "place_table": "blank_where"]
            ),
            feedback: Feedback.graded("說清楚了！杯子放桌上。", "再排一次", "杯子放桌上")
        )
        return UnitContent(unit: Unit(id: "drag_match", title: TextItem(id: "t", zhHant: "配對"), beats: [
            Beat(id: "u2_gate2_blanks", kind: .drag(drag)),
        ]))
    }

    static func groupUnit() -> UnitContent {
        let drag = DragBeat(
            prompt: TextItem(id: "p_group", zhHant: "分成兩組"),
            items: [
                option("fish", "魚", sound: "sfx_u3_fish", script: "魚在水裡游。"),
                option("square_moon", "方月亮", sound: "sfx_u3_moon", script: "月亮是方的。"),
                option("hot_ice", "熱冰", sound: "sfx_u3_ice", script: "冰是熱的。"),
                option("bright_sun", "太陽", sound: "sfx_u3_sun", script: "太陽很亮。"),
            ],
            mode: .group(
                groups: [option("keep", "留下"), option("fix", "要改正")],
                assignments: ["fish": "keep", "square_moon": "fix", "hot_ice": "fix", "bright_sun": "keep"]
            ),
            feedback: Feedback.graded("分好了", "再聽一次，說得通嗎？", "答案在這裡")
        )
        return UnitContent(unit: Unit(id: "drag_group", title: TextItem(id: "t", zhHant: "分組"), beats: [
            Beat(id: "u3_gate2_sort", kind: .drag(drag)),
        ]))
    }

    static func orderUnit() -> UnitContent {
        let drag = DragBeat(
            prompt: TextItem(id: "p_order", zhHant: "排出順序"),
            items: [option("go_out", "出門玩"), option("rain", "下雨了"), option("umbrella", "撐傘")],
            mode: .order(correct: ["go_out", "rain", "umbrella"], alternatives: [["rain", "umbrella", "go_out"]]),
            feedback: feedback
        )
        return UnitContent(unit: Unit(id: "drag_order", title: TextItem(id: "t", zhHant: "排序"), beats: [
            Beat(id: "u4_gate2_order", kind: .drag(drag)),
        ]))
    }

    static func choiceUnit() -> UnitContent {
        let choice = ChoiceBeat(
            prompt: TextItem(id: "p_choice", zhHant: "哪一個是ㄅ"),
            hint: TextItem(id: "h_choice", zhHant: "再聽一次"),
            options: [Option(id: "sym_b", label: "ㄅ"), Option(id: "sym_p", label: "ㄆ")],
            scoring: .graded(correct: ["sym_b"]),
            feedback: Feedback.graded("答對了", "再試一次", "這是ㄅ")
        )
        return UnitContent(unit: Unit(id: "choice_demo", title: TextItem(id: "t", zhHant: "選擇"), beats: [
            Beat(id: "intro", kind: .intro(lines: [TextItem(id: "i1", zhHant: "我們來認符號")])),
            Beat(id: "choice_b", kind: .choice(choice)),
            Beat(id: "done", kind: .sticker(Sticker(id: "stk", label: TextItem(id: "sl", zhHant: "完成"), image: "img_done", a11yLabel: "完成貼紙"),
                                           lines: [TextItem(id: "s1", zhHant: "這一關完成了")])),
        ]))
    }
}
