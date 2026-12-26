# 拖曳拼讀

> PR-1 起入口已改成車車流程。本檔描述的舊 L3 拼讀活動孩子走不到（verified-unreachable）：`RootView` 不再建立 `LessonView`，也沒有地圖可以進 L3。程式暫留，待之後清理 PR 刪除。

L3 把聲母、介音、韻母拖進（或點選再放進）拼讀槽。格子放滿且順序正確時，下方點點旁白框顯示「排好了！」並可再聽一次音節。干擾卡可以留在卡片區。

## Sub-features

- `spell-order`：二拼／三拼排序。
- `spell-tap-to-place`：點卡再點格子。
- `group-drag`：分成聲母、介音、韻母。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：地圖進入「拼讀練習」）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow drag-order` 已不存在；引擎規則仍由單元測試覆蓋（`app/KidEducationTests/DragEngineTests.swift`）。

## Gotchas

- 點選放置與拖曳走同一套引擎事件。
