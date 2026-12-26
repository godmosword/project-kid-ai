# 系統狀態

進背景時會用中性圖示遮住畫面（`KidEducationApp` 的 `PrivacyCover`：米色底＋`character.book.closed.fill` 圖示，沒有任何文字或孩子的內容）。整個 App 的字級上限是 `accessibility2`（`KidEducationApp` 的 `.dynamicTypeSize(...DynamicTypeSize.accessibility2)`）。減少動態效果、VoiceOver 仍需後續驗證。

## Sub-features

- `background-cover`：進背景出現遮罩。
- `dynamic-type`：輔助使用字級下整階走得完。

## How to get to it (user POV)

- 打開 App 後切到背景（`background-cover`）。
- 在「設定 → 輔助使用 → 顯示與文字大小」把字級調到最大，再玩一局（`dynamic-type`）。

## Driving it with control-kideducation

- `background-cover`：needs-flow。`control-kideducation` 沒有把 App 切到背景的命令，`Flows.swift` 也還沒有背景流程，所以目前自動化到不了這個畫面（2026-12-26 確認）。
- `dynamic-type`：可證明。`control-kideducation sim text-size --size ax2`（accessibility-large）之後跑 `record --flow find-car-complete-hold-exit` 與 `merge-cars-complete-hold-exit`，錄完一定要 `sim text-size --size default` 改回來（doctor 的 text-size 會擋）。

## Gotchas

- 遮罩不再使用舊角色圖。
- 回到前景時找車車會自動重念目前這一題（`GameStore.resume`），完成慶祝頁不重念。
- 最大字級（ax2）下兩階 4 題都走得完（2026-12-26 實測：兩支 `complete-hold-exit` 流程都通過），但**一階的卡片會超出一頁**：第 1 題（2 張卡）的內容高度從 533 pt 變成 637 pt，可視區只有 611 pt，捲軸從「1 頁」變「2 頁」。卡片都還點得到，但孩子要捲動才看得完；3 張卡的第 2–4 題只會更高。
- 二階在輔助使用字級下會改排版：題目區的大喇叭（`listen.play`）整個不顯示，車卡高度從 `Theme.optionCard` 降到 96 pt、內距縮小（`MergeCarsView` 的 `typeSize.isAccessibilitySize` 分支）。要重聽只剩頂列的 `unit.replay`。
- `snapshot` 沒有 `--round`／`--stage`，量不到一階第 2 題之後與二階的版面；要用 `record --flow` 的縮時影片或改用 375×667 的模擬器實看。
