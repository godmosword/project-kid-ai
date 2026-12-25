# 觀察員選單

Debug 限定。兩指長按 3 秒開啟。目前注音課堂使用 `LessonView`（`LessonStore`），尚未掛載 `ObserverSupport`（僅保留在舊 `UnitView` 上），因此注音課堂無法觸發選單。

## Sub-features

- `two-finger-hold`：兩指長按開啟（verified-unreachable，需要人手）。

## How to get to it (user POV)

- 在單元畫面兩指長按。

## Driving it with control-kideducation

- verified-unreachable。

## Gotchas

- Release build 沒有這個入口。
