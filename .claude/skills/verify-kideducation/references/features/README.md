# ㄅㄆㄇ冒險島驗證地圖

這個資料夾是驗證 App 使用者看得到的行為時的維護來源。操作 App 前先讀這份索引，再用對應的功能檔當作步驟。

文中的 `control-kideducation` 指 `.claude/skills/verify-kideducation/control-kideducation`，一律在 repo 根目錄執行。

## Baseline preconditions

- 專用模擬器 `KidEducation-Verify` 已開機，status bar 已覆寫（每日維護是 `KidEducation-Maintain`）。
- 已用 `control-kideducation build && control-kideducation install` 裝上**目前原始碼**的 Debug build。
- `control-kideducation doctor` 回傳 `"ok": true`。
- 每次冷啟動都直接進入 ep-6 一階「聽聲音找車車」。

## Driving conventions

- 流程測試用 `accessibilityIdentifier` 找元素：

| identifier | 元素 | 何時存在 |
|---|---|---|
| `findcar.home` | 找車車畫面容器 | 一階作答中 |
| `findcar.prompt` | 題目文字 | 一階作答中 |
| `listen.play` | 再聽一次（題目區大喇叭） | 一階作答中 |
| `option.<id>` | 車車卡，例如 `option.car_ambulance_anan` | 一階作答中 |
| `feedback` | 回饋旁白框（答對了！／再試一次） | 作答之後 |
| `unit.replay` | 頂列再念一次 | 遊戲中 |
| `unit.next` | 下一個／完成 | 該題答對後 |
| `game.playAgain` | 完成頁再玩一次 | 一局完成後 |
| `lesson.celebrate` | 完成慶祝頁 | 一局完成後 |
| `lesson.stars` | 完成頁星星列 | 一局完成後 |
| `unit.exit` | 頂列的 X（長按離開） | 遊戲中與完成頁 |
| `game.classroom` | 遊戲畫面容器 | 遊戲中 |

- 冷啟動證明不要用 `-round`。`Flow.launch(round:)` 只能準備前置狀態。

## Full sweep

| 功能 | 進入點 | 怎麼證明 |
|---|---|---|
| [find-car](./find-car.md) | `cold-launch`：從主畫面打開 App → 找車車 | 可證明：`record --flow find-car-launch` |
| find-car | `wrong-then-right`：點錯再點對 | 可證明：`record --flow find-car-wrong-then-right` |
| find-car | `play-again`：完成頁按再玩一次 → 第 1 題 | 可證明：`record --flow find-car-play-again` |
| [progress](./progress.md) | 完成頁長按離開仍保留進度 | 可證明：`record --flow find-car-complete-hold-exit` |
| [system-states](./system-states.md) | 進背景遮罩 | needs-flow |
| [map](./map.md)、[zhuyin-map](./zhuyin-map.md)、[unit-flow](./unit-flow.md)、[listen-pick](./listen-pick.md)、[tone](./tone.md)、[spell-drag](./spell-drag.md)、[choice-question](./choice-question.md)、[drag](./drag.md)、[review-and-sticker](./review-and-sticker.md)、[observer-menu](./observer-menu.md) | 舊 L1–L4 入口 | verified-unreachable（入口已改成車車流程，畫面暫留） |

## Features

- [聽聲音找車車](./find-car.md)：冷啟動、聽題、點卡、完成頁。
- [進度](./progress.md)：本機保存。
- [系統狀態](./system-states.md)：進背景遮罩。
- 舊地圖與 L1–L4 功能檔暫留，待之後清理 PR 刪除。
