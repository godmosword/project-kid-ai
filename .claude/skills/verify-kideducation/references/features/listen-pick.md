# 聽音選注音

進入聽選活動後，可點大喇叭再聽一次，再用大按鈕選出聽到的符號或詞彙。作答後下方點點旁白框顯示回饋：答對顯示「答對了！」，答錯顯示「再試一次」並可重選，不會扣分懲罰。

## Sub-features

- `listen-replay`：大喇叭重播。
- `listen-options`：大按鈕選項。
- `listen-retry`：答錯可重試。

## How to get to it (user POV)

- L1 課程先看認讀卡，再進入聽選。
- 驗證可用 `-openUnit 0 -openLesson 0 -beat 4` 準備到聽選畫面。

## Driving it with control-kideducation

- `record --flow listen-pick`：點喇叭、點正確符號，出現下一步。

## Gotchas

- 啟動參數只準備前置，證明仍靠真實點擊。
