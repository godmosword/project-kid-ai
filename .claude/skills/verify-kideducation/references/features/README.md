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
| `game.classroom` | 一階畫面最外層容器 | 一階遊戲中與一階完成頁 |
| `merge.classroom` | 二階畫面最外層容器 | 二階遊戲中與二階完成頁 |
| `findcar.home` | 找車車畫面容器 | 一階作答中 |
| `findcar.prompt` | 題目文字 | 一階作答中 |
| `listen.play` | 再聽一次（題目區大喇叭） | 一階作答中；二階作答中也有，但輔助使用字級下不顯示（改用頂列的 `unit.replay`） |
| `option.<id>` | 車車卡，例如 `option.car_ambulance_anan` | 一階作答中 |
| `feedback` | 回饋文字（答對了！／再試一次／先點這台／碰！） | 作答之後。一階是獨立的旁白框；二階是**題目文字本身換成回饋**，所以同一個元素的 identifier 會從 `merge.prompt` 變成 `feedback` |
| `unit.replay` | 頂列再念一次 | 遊戲中與完成頁（兩階共用頂列） |
| `unit.next` | 下一個／完成 | 該題答對（或合體）後 |
| `game.toMerge` | 玩合體 | 一階第 1 題點車之前（喇叭旁），以及一階完成頁 |
| `merge.home` | 二階作答區容器 | 二階作答中（合體後仍在） |
| `merge.prompt` | 二階題目文字「聽一聽，把車車合起來」 | 二階作答中、**還沒有回饋時**；有回饋時這個 identifier 會換成 `feedback` |
| `merge.initial.<符號 id>`、`merge.final.<符號 id>` | 聲母車、韻母車（干擾車也用後者） | 二階合體之前 |
| `merge.result` | 合體後的車＋注音（部分題目另加詞） | 二階該題合體後 |
| `merge.playAgain`、`merge.toFindCar` | 再玩合體、玩找車車 | 二階完成頁 |
| `game.playAgain` | 完成頁再玩一次 | 一階完成頁 |
| `lesson.celebrate` | 完成慶祝頁 | 一局完成後（兩階共用） |
| `lesson.stars` | 完成頁星星列 | 一局完成後 |
| `unit.exit` | 頂列的 X（長按離開） | 遊戲中與完成頁 |

- 頂列的進度點沒有 identifier，只有無障礙標籤（例如「第 1 關，共 4 關」）；完成頁也還在頂列，不要拿它當「完成頁沒有點點」的反證。
- 冷啟動證明不要用 `-round` 或 `-openStage`。`Flow.launch(stage:round:)` 只能準備前置狀態。

## Full sweep

| 功能 | 進入點 | 怎麼證明 |
|---|---|---|
| [find-car](./find-car.md) | `cold-launch`：從主畫面打開 App → 找車車 | 可證明：`record --flow find-car-launch` |
| find-car | `wrong-then-right`：點錯再點對 | 可證明：`record --flow find-car-wrong-then-right` |
| find-car | `play-again`：完成頁按再玩一次 → 第 1 題 | 可證明：`record --flow find-car-play-again` |
| [progress](./progress.md) | 完成頁長按離開仍保留進度 | 可證明：`record --flow find-car-complete-hold-exit` |
| [merge-cars](./merge-cars.md) | `from-find-car`：冷啟動 → 玩合體 → 合起第一題 | 可證明：`record --flow merge-cars-from-find-car` |
| merge-cars | `wrong-then-right`：順序點反 → 點干擾車 → 點對 | 可證明：`record --flow merge-cars-wrong-then-right` |
| merge-cars、progress | `complete-hold-exit`：打完二階、完成頁長按離開 | 可證明：`record --flow merge-cars-complete-hold-exit` |
| [system-states](./system-states.md) | `dynamic-type`：輔助使用字級下打完整階 | 可證明：`sim text-size --size ax2` 後跑 `record --flow find-car-complete-hold-exit`／`merge-cars-complete-hold-exit`，錄完改回 `--size default` |
| system-states | `background-cover`：進背景遮罩 | needs-flow |
| [map](./map.md)、[zhuyin-map](./zhuyin-map.md)、[unit-flow](./unit-flow.md)、[listen-pick](./listen-pick.md)、[tone](./tone.md)、[spell-drag](./spell-drag.md)、[choice-question](./choice-question.md)、[drag](./drag.md)、[review-and-sticker](./review-and-sticker.md)、[observer-menu](./observer-menu.md) | 舊 L1–L4 入口 | verified-unreachable（入口已改成車車流程，畫面暫留） |

## Features

- [聽聲音找車車](./find-car.md)：冷啟動、聽題、點卡、完成頁。
- [兩台車車合體](./merge-cars.md)：聽音節、先點聲母車再點韻母車、合體、完成頁。
- [進度](./progress.md)：本機保存。
- [系統狀態](./system-states.md)：進背景遮罩、輔助使用字級。
- 舊地圖與 L1–L4 功能檔暫留，待之後清理 PR 刪除。
