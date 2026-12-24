# 單元共通流程

點進某一級會看到課程列表。點一課進入課堂：頂列有長按離開、進度點、再聽一次。

## Sub-features

- `lesson-list`：進入某一級後看得到課程名稱。
- `classroom`：認讀、聽選、聲調或拖曳。
- `hold-to-exit`：長按 X 回地圖。

## How to get to it (user POV)

- 地圖點「符號認讀」。

## Driving it with control-kideducation

- **進入關卡。** `record --flow map-to-unit1`。
- **長按離開。** `record --flow hold-to-exit`。

## Gotchas

- 長按未滿 1.5 秒會出現「按住不放」，不會離開。
