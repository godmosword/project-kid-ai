# 注音地圖

地圖依程度分級解鎖：L1 預設開放，完成前一階的必修課後自動解鎖下一階。星星只鼓勵，不擋進度。

## Sub-features

- `unlock-l1`：第一次打開就能進 L1。
- `unlock-next`：完成 L1 必修課後 L2 可點。
- `level-stars`：關卡區顯示該級星星與完成堂數（例如 `1/10`）。

## How to get to it (user POV)

- 打開 App 看地圖。
- 完成一課後回課程列表，再長按離開回地圖。
- 完成頁長按 X 也會回地圖；此時這課已記為完成。

## Driving it with control-kideducation

- **完成後看進度。** `record --flow progress-persist`。
- **完成頁長按離開仍保留進度。** `record --flow celebrate-hold-exit`。
- **看四島都開放的樣子。** `launch --unlock-all` 再 `screenshot`（只是前置準備，不能當解鎖的證明）。

## Gotchas

- `-unlockAll` 只給驗證準備前置，不能當解鎖證明。
- 關卡的星星是**必修課的平均**（`ProgressStore.stars(for:)` 四捨五入），不是加總。L1 有 10 課，只完成 1 課拿 3 顆星時，地圖上仍顯示 0 顆星、堂數 `1/10`（2026-12-25 實測）。
- 鎖住的關卡只畫鎖與名稱，不顯示星星列。
