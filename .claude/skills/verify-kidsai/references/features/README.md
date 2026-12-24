# KidsAI 驗證地圖

這個資料夾是驗證注音學習 App 使用者看得到的行為時的維護來源。操作 App 前先讀這份索引，再用對應的功能檔當作步驟。

文中的 `control-kidsai` 指 `.claude/skills/verify-kidsai/control-kidsai`，一律在 repo 根目錄執行。

## Baseline preconditions

- 專用模擬器 `KidsAI-Verify` 已開機，status bar 已覆寫。
- 已用 `control-kidsai build && control-kidsai install` 裝上**目前原始碼**的 Debug build。
- `control-kidsai doctor` 回傳 `"ok": true`。
- 每次 `launch` 都從地圖開始；L2–L4 還沒開放（除非加 `--unlock-all`）。

## Driving conventions

- 流程測試用 `accessibilityIdentifier` 找元素：

| identifier | 元素 | 何時存在 |
|---|---|---|
| `map.island.<0-3>` | 地圖的 L1–L4 關卡區 | 地圖 |
| `level.preview` | 關卡外框 | 進入某一級之後 |
| `unit.exit` | 頂列的 X（長按離開） | 關卡外框 |

## Full sweep

| 功能 | 進入點 | 怎麼證明 |
|---|---|---|
| [map](./map.md) | `app-launch`：從主畫面打開 App → 地圖 | 可證明：`launch` |
| map | `tap-level`：點 L1 進關卡外框 | 可證明：`record --flow map-to-unit1` |
| map | `hold-to-exit`：長按 X 回地圖 | 可證明：`record --flow hold-to-exit` |
| [unit-flow](./unit-flow.md) | 真正的題目流程 | needs-flow（題目畫面留到後續 PR） |
| [choice-question](./choice-question.md) | 聽音選注音 | needs-flow |
| [drag](./drag.md) | 拖曳拼讀 | needs-flow |
| [review-and-sticker](./review-and-sticker.md) | 關卡完成頁 | needs-flow |
| [system-states](./system-states.md) | 進背景遮罩 | needs-flow |
| [observer-menu](./observer-menu.md) | 觀察員選單 | verified-unreachable（需要人手） |

舊的 sandbox、story、say-together 功能已移除。

## Features

- [地圖](./map.md)：打開 App、L1–L4、鎖。
- [單元共通流程](./unit-flow.md)：關卡外框與長按離開。
- [選擇題](./choice-question.md)：之後的聽音選注音。
- [拖曳](./drag.md)：之後的拼讀拖曳。
- [回顧與完成](./review-and-sticker.md)：之後的關卡完成頁。
- [系統狀態](./system-states.md)：進背景遮罩。
- [觀察員選單](./observer-menu.md)：Debug 限定工具。
