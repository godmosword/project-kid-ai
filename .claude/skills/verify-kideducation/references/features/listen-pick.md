# 聽音選注音

> PR-1 起入口已改成「聽聲音找車車」。本檔描述的舊聽選不再是打開 App 後的路徑。

進入聽選活動後，可點大喇叭再聽一次，再用大按鈕選出聽到的符號或詞彙。作答後下方點點旁白框顯示回饋：答對顯示「答對了！」，答錯顯示「再試一次」並可重選，不會扣分懲罰。

## Sub-features

- `listen-replay`：大喇叭重播。
- `listen-options`：大按鈕選項。
- `listen-retry`：答錯可重試。

## How to get to it (user POV)

- L1 課程先看認讀卡，再進入聽選（L1 第一課是 4 張認讀卡＋1 題聽選）。
- 驗證時由 UI 測試的 `Flow.launch(unit: 0, lesson: 0, beat: 4)`（送出 `-openUnit 0 -openLesson 0 -beat 4`）準備到聽選畫面。

## Driving it with control-kideducation

- `record --flow listen-pick`：點喇叭、點正確符號，出現下一步。

## Gotchas

- 啟動參數只準備前置，證明仍靠真實點擊。
- `control-kideducation launch` 沒有 `--lesson`，`--beat` 目前沒有作用：`launch --unit 0 --beat 4` 只會停在該級課程列表（2026-12-25 實測），到不了聽選畫面。
