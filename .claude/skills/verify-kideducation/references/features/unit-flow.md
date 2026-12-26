# 單元共通流程

> PR-1 起入口已改成車車流程。本檔描述的舊 L1–L4 課程列表與課堂孩子走不到（verified-unreachable）：`RootView` 不再建立 `LessonView`。程式暫留，待之後清理 PR 刪除。目前的頂列（長按離開、進度點、再念一次）由兩階車車遊戲共用，見 [find-car](./find-car.md)、[merge-cars](./merge-cars.md)。

點進某一級會看到課程列表與底部吉祥物「點點」旁白框（「選一課開始玩」）。點一課進入課堂：頂列有長按離開、進度點、再聽一次，認讀卡下方有點點旁白框（「點卡片聽一聽」）。

## Sub-features

- `lesson-list`：進入某一級後看得到課程名稱。
- `classroom`：認讀、聽選、聲調或拖曳。
- `hold-to-exit`：長按 X 回地圖。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：地圖點「符號認讀」）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow map-to-unit1`、`hold-to-exit` 都已不存在；長按離開改由 `find-car-complete-hold-exit`／`merge-cars-complete-hold-exit` 證明。

## Gotchas

- 長按未滿 1.5 秒會出現「按住不放」，不會離開。
