# ㄅㄆㄇ冒險島驗證地圖

這個資料夾是驗證注音學習 App 使用者看得到的行為時的維護來源。操作 App 前先讀這份索引，再用對應的功能檔當作步驟。

文中的 `control-kideducation` 指 `.claude/skills/verify-kideducation/control-kideducation`，一律在 repo 根目錄執行。

## Baseline preconditions

- 專用模擬器 `KidEducation-Verify` 已開機，status bar 已覆寫（每日維護是 `KidEducation-Maintain`）。
- 已用 `control-kideducation build && control-kideducation install` 裝上**目前原始碼**的 Debug build。
- `control-kideducation doctor` 回傳 `"ok": true`。
- 每次 `launch` 都從地圖開始；L2–L4 還沒開放（除非加 `--unlock-all`）。

## Driving conventions

- 流程測試用 `accessibilityIdentifier` 找元素：

| identifier | 元素 | 何時存在 |
|---|---|---|
| `map.home` | 地圖首頁容器 | 地圖 |
| `map.island.<0-3>` | 地圖的 L1–L4 關卡區 | 地圖 |
| `level.lessons` | 某一級的課程列表 | 進入某一級之後 |
| `lesson.<n>` | 課程列表的第 n 課 | 課程列表 |
| `lesson.classroom` | 課堂畫面容器 | 課堂中 |
| `symbol.card` | L1 認讀卡 | 認讀活動 |
| `listen.play` | 再聽一次（題目區大喇叭） | 聽選／聲調 |
| `option.<id>` | 聽選或聲調選項 | 聽選／聲調 |
| `feedback` | 回饋旁白框（答對了！／再試一次／排好了！） | 作答或檢查之後 |
| `drag.card.<id>` | 拖曳卡 | 拼讀／配對／分組 |
| `drag.target.<id>` | 拖曳目標格 | 拼讀／配對／分組 |
| `drag.tray` | 拖曳畫面下方的卡片區 | 拼讀／配對／分組 |
| `unit.replay` | 頂列再念一次 | 課堂中 |
| `unit.next` | 下一個／完成 | 該活動可前進時 |
| `unit.backToMap` | 完成頁回地圖（回到課程列表） | 一課完成後 |
| `lesson.celebrate` | 完成慶祝頁 | 一課完成後 |
| `lesson.stars` | 完成頁星星列 | 一課完成後 |
| `unit.exit` | 頂列的 X（長按離開） | 課程列表與課堂 |

- 排序（拼讀）的目標格 id 是 `_order_slot_<第幾格>`（1 起算，`UnitEngine+Drag.orderSlotPrefix`），例如 `drag.target._order_slot_1`；配對與分組的目標格用內容自己的 id。
- 要直接進某一課的某個活動，只有 UI 測試的 `Flow.launch(unit:lesson:beat:)` 做得到；`control-kideducation launch` 沒有 `--lesson`，`--beat` 目前沒有作用（見 SKILL.md 的 Launch）。

## Full sweep

| 功能 | 進入點 | 怎麼證明 |
|---|---|---|
| [map](./map.md) | `app-launch`：從主畫面打開 App → 地圖 | 可證明：`launch` |
| map | `tap-level`：點 L1 進課程與認讀卡 | 可證明：`record --flow map-to-unit1` |
| map | `hold-to-exit`：長按 X 回地圖 | 可證明：`record --flow hold-to-exit` |
| [listen-pick](./listen-pick.md) | 聽音選注音 | 可證明：`record --flow listen-pick` |
| [tone](./tone.md) | 聲調聽辨 | 可證明：`record --flow tone-pick` |
| [spell-drag](./spell-drag.md) | 拖曳拼讀 | 可證明：`record --flow drag-order` |
| [progress](./progress.md) | 完成一課後進度留在列表 | 可證明：`record --flow progress-persist`、`record --flow celebrate-hold-exit` |
| [unit-flow](./unit-flow.md) | 課堂共通流程 | 可證明：`map-to-unit1`、`hold-to-exit` |
| [choice-question](./choice-question.md) | 聽音選注音 | 可證明：`listen-pick` |
| [drag](./drag.md) | 拖曳拼讀 | 可證明：`drag-order`（配對、分組 needs-flow） |
| [review-and-sticker](./review-and-sticker.md) | 完成慶祝頁 | 可證明：`progress-persist`、`celebrate-hold-exit` |
| [system-states](./system-states.md) | 進背景遮罩 | needs-flow |
| [observer-menu](./observer-menu.md) | 觀察員選單 | verified-unreachable（注音課堂沒有掛載入口） |
| [zhuyin-map](./zhuyin-map.md) | 地圖星星與解鎖 | 可證明：`progress-persist`、`celebrate-hold-exit` |

舊的 sandbox、story、say-together 功能已移除。

## Features

- [地圖](./map.md)：打開 App、L1–L4、鎖與星星。
- [注音地圖](./zhuyin-map.md)：分級解鎖與完成進度。
- [單元共通流程](./unit-flow.md)：課程列表、課堂與長按離開。
- [聽音選注音](./listen-pick.md)：聽音選符號或詞彙。
- [聲調](./tone.md)：四聲與輕聲。
- [拖曳拼讀](./spell-drag.md)：二拼／三拼。
- [選擇題](./choice-question.md)：聽選畫面。
- [拖曳](./drag.md)：三模式拖曳。
- [回顧與完成](./review-and-sticker.md)：完成慶祝頁。
- [進度](./progress.md)：本機保存。
- [系統狀態](./system-states.md)：進背景遮罩。
- [觀察員選單](./observer-menu.md)：Debug 限定工具。
