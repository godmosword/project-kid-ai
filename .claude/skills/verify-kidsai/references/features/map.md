# 地圖

打開 App 會看到地圖：四個關卡區（符號認讀、聲調結合、拼讀練習、聽音闖關）。L1 可點，L2–L4 有鎖、變淡、點不了。下方旁白框寫著「我們來學注音吧」。

## Sub-features

- `map-levels`：四個關卡區依序排列，第一個可點，其他有鎖。
- `map-question`：旁白框顯示「我們來學注音吧」。
- `map-unlock-all`：Debug 啟動參數 `-unlockAll` 讓四級都可點。

## How to get to it (user POV)

- 從主畫面點 App 圖示打開 App（`app-launch`）。
- 在關卡外框長按左上 X 1.5 秒回到地圖。

## Driving it with control-kidsai

Preconditions:

- baseline（README）；`doctor` 通過。

- **打開 App（app-launch）。** 從主畫面打開。看得到：四個關卡區，「符號認讀」可點，其他三個有鎖。
- **點 L1（tap-level）。** 真實點擊 `map.island.0`。`record --flow map-to-unit1`。看得到：進入關卡外框，列出課程名稱。
- **長按離開（hold-to-exit）。** `record --flow hold-to-exit`。看得到：回到地圖。

## Gotchas

- 模擬器沒有 zh-TW 語音時沒有聲音，但字一定在畫面上。
- 這一階段點進關卡只看到課程列表，還沒有真正的認讀或聽選畫面。
