# 拖曳

沿用既有三模式拖曳：排序（拼讀）、配對、分組。注音卡以大字顯示，沒有例字圖時仍是大方塊。

## Sub-features

- `spell-drag`：二拼／三拼排序。
- `match-drag`、`group-drag`：配對與分組。

## How to get to it (user POV)

- L3／L4 課程中的拖曳活動：分組在 L3「三拼練習」的最後一個活動，配對在 L4「綜合闖關」的最後一個活動。

## Driving it with control-kideducation

- `record --flow drag-order`。引擎規則由單元測試覆蓋（`app/KidEducationTests/DragEngineTests.swift`）。
- 配對與分組：needs-flow。`Flows.swift` 只有 `drag-order`，而 `launch` 沒有 `--lesson`，所以自動化目前進不到這兩個畫面（2026-12-25 確認）。

## Gotchas

- 舊單元的拖曳流程已移除。
- 點卡片再點格子和直接拖曳走同一套引擎事件；點卡片區空白處＝把選起的卡放回來。
