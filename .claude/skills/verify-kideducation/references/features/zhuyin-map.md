# 注音地圖

地圖依程度分級解鎖：L1 預設開放，完成前一階的必修課後自動解鎖下一階。星星只鼓勵，不擋進度。

## Sub-features

- `unlock-l1`：第一次打開就能進 L1。
- `unlock-next`：完成 L1 必修課後 L2 可點。
- `level-stars`：關卡區顯示該級星星。

## How to get to it (user POV)

- 打開 App 看地圖。
- 完成一課後回課程列表，再長按離開回地圖。
- 完成頁長按 X 也會回地圖；此時這課已記為完成。

## Driving it with control-kideducation

- **完成後看進度。** `record --flow progress-persist`。
- **完成頁長按離開仍保留進度。** `record --flow celebrate-hold-exit`。

## Gotchas

- `-unlockAll` 只給驗證準備前置，不能當解鎖證明。
