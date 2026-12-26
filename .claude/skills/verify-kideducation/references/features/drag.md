# 拖曳

> PR-1 起入口已改成車車流程。本檔描述的舊 L3／L4 拖曳活動孩子走不到（verified-unreachable）：`RootView` 不再建立 `LessonView`。程式暫留，待之後清理 PR 刪除。

沿用既有三模式拖曳：排序（拼讀）、配對、分組。注音卡以大字顯示，沒有例字圖時仍是大方塊。

## Sub-features

- `spell-drag`：二拼／三拼排序。
- `match-drag`、`group-drag`：配對與分組。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：L3／L4 課程中的拖曳活動——分組在 L3「三拼練習」的最後一個活動，配對在 L4「綜合闖關」的最後一個活動）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow drag-order` 已不存在，配對與分組也沒有流程；引擎規則仍由單元測試覆蓋（`app/KidEducationTests/DragEngineTests.swift`）。

## Gotchas

- 舊單元的拖曳流程已移除。
- 點卡片再點格子和直接拖曳走同一套引擎事件；點卡片區空白處＝把選起的卡放回來。
