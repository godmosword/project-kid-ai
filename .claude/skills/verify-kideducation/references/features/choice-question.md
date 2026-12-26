# 選擇題

聽音選注音與聲調聽辨都用大按鈕作答。答對出現「答對了！」，答錯出現「再試一次」並可重選。

## Sub-features

- `listen-pick`：聽音選注音。
- `tone-pick`：聲調聽辨。
- `picture-pick`：看圖選注音。schema（`content/schema/zhuyin_level.schema.json`）與程式（`ZhuyinModels`、`ListenPickView`）都還支援 `picture_pick`，但 `content/zhuyin/` 目前沒有任何一課用它，孩子走不到（2026-12-25 確認）。

## How to get to it (user POV)

- 進入含聽選或聲調的課程。

## Driving it with control-kideducation

- `record --flow listen-pick`
- `record --flow tone-pick`

## Gotchas

- 不要用舊的 AI 單元選擇題流程代替。
- 答對後選項會鎖住（`store.outcome != nil`），只有「下一個／完成」可按。
