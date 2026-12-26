# 選擇題

> PR-1 起入口已改成車車流程。本檔描述的舊選擇題活動孩子走不到（verified-unreachable）：`RootView` 不再建立 `LessonView`。程式暫留，待之後清理 PR 刪除。現在的點錯重試回饋走 [find-car](./find-car.md)、[merge-cars](./merge-cars.md)。

聽音選注音與聲調聽辨都用大按鈕作答。答對出現「答對了！」，答錯出現「再試一次」並可重選。

## Sub-features

- `listen-pick`：聽音選注音。
- `tone-pick`：聲調聽辨。
- `picture-pick`：看圖選注音。schema（`content/schema/zhuyin_level.schema.json`）與程式（`ZhuyinModels`、`ListenPickView`）都還支援 `picture_pick`，但 `content/zhuyin/` 目前沒有任何一課用它，孩子走不到（2026-12-25 確認）。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：進入含聽選或聲調的課程）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow listen-pick`、`tone-pick` 都已不存在。

## Gotchas

- 不要用舊的 AI 單元選擇題流程代替。
- 答對後選項會鎖住（`store.outcome != nil`），只有「下一個／完成」可按。一階找車車沿用同一條規則（`FindCarView` 的 `.disabled(store.outcome != nil)`）。
