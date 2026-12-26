# 關卡完成與進度

> PR-1 起入口已改成車車流程。本檔描述的舊注音課完成頁孩子走不到（verified-unreachable）：`RootView` 不再建立 `LessonView`，也沒有地圖與課程列表可回。程式暫留，待之後清理 PR 刪除。現在的完成頁與進度寫入走 [progress](./progress.md)。

完成一課會看到點點雙手高舉歡呼圖、「太棒了」、星星與「這一課完成了」。看到完成頁時進度已寫入。按「回地圖」回到課程列表；長按 X 回到地圖。

## Sub-features

- `finish`：點點歡呼圖、完成頁標題與星星。
- `back-to-list`：回到該級課程列表。
- `celebrate-hold-exit`：完成頁長按 X 回地圖，進度仍保留。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：做完一課的最後一個活動，按「完成」）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow progress-persist`、`celebrate-hold-exit` 都已不存在；現在的完成頁用 `find-car-complete-hold-exit`／`merge-cars-complete-hold-exit` 證明。

## Gotchas

- 舊的貼紙頁與家長卡已移除。
- 現在的完成頁不再用點點歡呼圖，改成本集車車暫代圖（或二階合起來的車），見 [progress](./progress.md) 與 `references/design-map.md`。
