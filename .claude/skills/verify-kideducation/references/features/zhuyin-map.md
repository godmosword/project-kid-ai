# 注音地圖

> PR-1 起入口已改成車車流程。本檔描述的舊 L1–L4 畫面孩子走不到（verified-unreachable）：`RootView` 只建立 `MergeCarsView` 或 `GameView`，不再建立 `MapView`。程式暫留，待之後清理 PR 刪除。

地圖依程度分級解鎖：L1 預設開放，完成前一階的必修課後自動解鎖下一階。星星只鼓勵，不擋進度。

## Sub-features

- `unlock-l1`：第一次打開就能進 L1。
- `unlock-next`：完成 L1 必修課後 L2 可點。
- `level-stars`：關卡區顯示該級星星與完成堂數（例如 `1/10`）。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：打開 App 看地圖、完成一課後回課程列表再長按離開回地圖、完成頁長按 X 回地圖）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow progress-persist`、`celebrate-hold-exit`、`launch --unlock-all` 都不再到得了地圖；現在的進度證明改走 [progress](./progress.md) 的 `find-car-complete-hold-exit`／`merge-cars-complete-hold-exit`。

## Gotchas

- `-unlockAll` 只給驗證準備前置，不能當解鎖證明；入口改掉後它也不再改變畫面。
- 關卡的星星是**必修課的平均**（`ProgressStore.stars(for:)` 四捨五入），不是加總。L1 有 10 課，只完成 1 課拿 3 顆星時，地圖上仍顯示 0 顆星、堂數 `1/10`（2026-12-25 實測）。
- 鎖住的關卡只畫鎖與名稱，不顯示星星列。
