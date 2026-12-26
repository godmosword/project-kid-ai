# 聽聲音找車車

冷啟動 App 直接進入 ep-6〈安安救護車〉的一階。系統語音唸詞或「巴士的」加上開頭音的 `tts_text`，畫面放 2–3 張超大車車卡。點錯顯示「再試一次」、重唸題目，並讓正確的車輕晃；點對顯示「答對了！」並可前進。打完 4 題到完成頁，依答錯次數給星星。按「再玩一次」或長按 X 會從第 1 題重新開始，並自動唸題目。第 1 題點車之前，喇叭旁有「玩合體」可以直接進二階；完成頁也有，見 [merge-cars](./merge-cars.md)。完成頁一出現就寫入本機進度。

## Sub-features

- `cold-launch`：打開 App 就看到找車車，沒有地圖。
- `wrong-then-right`：點錯可重試，點對出現下一步。
- `play-again`：完成頁按「再玩一次」回到第 1 題。
- `complete-hold-exit`：完成頁長按 X 離開後回到找車車，進度已寫入。

## How to get to it (user POV)

- 從主畫面打開 App。

## Driving it with control-kideducation

- `record --flow find-car-launch`：冷啟動看到找車車。
- `record --flow find-car-wrong-then-right`：點錯再點對。
- `record --flow find-car-complete-hold-exit`：打完 4 題、完成頁長按離開。
- `record --flow find-car-play-again`：完成頁按「再玩一次」，回到第 1 題。

## Gotchas

- 啟動參數只能準備前置狀態。冷啟動證明不要用 `-round`。
- 模擬器可能沒有 zh-TW 語音；畫面證明不了發音。重新開始後會自動唸第一題，由單元測試 `GameRestartTests` 證明。
- 點點不再出現在旁白框與完成頁。
- 車車圖目前是 SwiftUI 素色車形色塊＋車牌字。
