# 觀察員選單

Debug 限定。兩指長按 3 秒開啟。目前注音課堂使用 `LessonView`（`LessonStore`），尚未掛載 `ObserverSupport`（只掛在 `UnitView` 上，而 `UnitView` 已經沒有任何畫面會建立它——課堂只重用它裡面的 `DragView`、`HoldToExitButton` 與 `ProgressDots`），因此整個 App 現在都觸發不了選單。

## Sub-features

- `two-finger-hold`：兩指長按開啟（verified-unreachable：入口沒有掛在現在的課堂上，不是只缺人手）。

## How to get to it (user POV)

- 目前沒有入口。要恢復的話，得先把 `observerSupport` 掛回課堂畫面（`LessonView`）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-25 確認：`app/` 裡沒有任何 `UnitView(` 的建構）。

## Gotchas

- Release build 沒有這個入口。
- 選單裡的「跳到」「重玩本單元」操作的是舊 `UnitStore` 的 beat，不是注音課堂的活動。
