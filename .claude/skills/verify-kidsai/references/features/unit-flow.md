# 單元共通流程

目前點進 L1 會看到關卡外框：頂列有長按離開，中間列出該級課程名稱。真正的題目畫面留到後續 PR。

## Sub-features

- `level-preview`：進入某一級後看得到課程列表。
- `hold-to-exit`：長按 X 回地圖。

## How to get to it (user POV)

- 地圖點「符號認讀」。

## Driving it with control-kidsai

- **進入關卡。** `record --flow map-to-unit1`。
- **長按離開。** `record --flow hold-to-exit`。

## Gotchas

- 題目、下一步、重念還沒接到注音課程，標 needs-flow。
