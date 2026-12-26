# 關卡完成與進度

完成一課會看到點點雙手高舉歡呼圖、「太棒了」、星星與「這一課完成了」。看到完成頁時進度已寫入。按「回地圖」回到課程列表；長按 X 回到地圖。

## Sub-features

- `finish`：點點歡呼圖、完成頁標題與星星。
- `back-to-list`：回到該級課程列表。
- `celebrate-hold-exit`：完成頁長按 X 回地圖，進度仍保留。

## How to get to it (user POV)

- 做完一課的最後一個活動，按「完成」。

## Driving it with control-kideducation

- `record --flow progress-persist`。
- `record --flow celebrate-hold-exit`。

## Gotchas

- 舊的貼紙頁與家長卡已移除。
