# 注音發音實機聽測表（SystemTTS `zh-TW`）

建立日期：2026-12-25。對應程式與資料基準：`a03653a`（[content/zhuyin/symbols.json](../content/zhuyin/symbols.json)、[app/KidEducation/Speech/ZhuyinSpeechText.swift](../app/KidEducation/Speech/ZhuyinSpeechText.swift)、[app/KidEducation/Speech/SystemTTSProvider.swift](../app/KidEducation/Speech/SystemTTSProvider.swift)）。

## 測試目的與環境要求

模擬器截圖與錄影無法驗證實際發音，且 macOS／iOS 模擬器不一定安裝完整台灣國語語音。本表供 Michael 在**實機（iPhone／iPad，已安裝 `zh-TW` 系統語音、關閉靜音模式）**逐項人耳聽測勾選。聽測完成後，再於 PR4b 調整念不準的 `tts_text`（或決定哪些項目必須改走 `BundledAudioProvider` 預錄音檔）。

- **目前 `SystemTTSProvider` 參數：** `AVSpeechSynthesisVoice(language: "zh-TW")`、`rate = 0.4`、`pitchMultiplier = 1.0`、`postUtteranceDelay = 0.2`。
- **紀錄欄填法：**
  - 聽測結果填 `OK`（發音與聲調自然正確）或 `NG`（破音字念錯、聲調不對、生僻字不發音、語速過糊）。
  - `NG` 項目在「實機聽感／建議替換字」填寫實際聽到的讀音與建議改用的同音常用字。

## 聽測前已知高風險項目（請特別留意）

1. **聲調非一聲或多音字（台灣注音符號單念慣例多為第一聲，惟部分韻母無常用一聲字）：**
   - `ㄈ`（`佛`：二聲 `ㄈㄛˊ`）、`ㄉ`（`得`：二聲 `ㄉㄜˊ` 或多音 `ㄉㄟˇ`／`˙ㄉㄜ`）、`ㄊ`（`特`：四聲 `ㄊㄜˋ`）、`ㄋ`（`訥`：四聲 `ㄋㄜˋ`）、`ㄌ`（`勒`：四聲 `ㄌㄜˋ` 或 `ㄌㄟ`）、`ㄖ`（`日`：四聲 `ㄖˋ`）。
   - `ㄜ`（`鵝`：二聲 `ㄜˊ`）、`ㄟ`（`欸`：多音嘆詞）、`ㄠ`（`熬`：二聲 `ㄠˊ`）、`ㄤ`（`昂`：二聲 `ㄤˊ`）、`ㄦ`（`兒`：二聲 `ㄦˊ`）。
   - `ㄘ`（`雌`：審訂音 `ㄘ`，部分語音引擎可能念二聲 `ㄘˊ`）。
2. **生僻字風險：** `ㄥ` 目前設為 `鞥`（U+97A5），需確認 iOS `zh-TW` 語音能否正常發 `ㄥ`（一聲），或會跳過／念錯。
3. **單字輕聲風險：** `tone_5`（輕聲 `˙`）目前單念 `嗎`，部分 TTS 單字會念成第一聲 `ㄇㄚ`，需確認是否聽得出輕聲，或需改用雙字詞尾輔助。
4. **課堂回饋重疊觀察（程式碼靜態檢視發現，實機順便確認）：**
   - [LessonStore.swift](../app/KidEducation/UI/LessonStore.swift) 的 `playFeedback(success: true)` 會同時啟動 `Narrator`（「答對了」）與 `PronunciationProvider`（重播剛選對的選項），兩者各自持有 `AVSpeechSynthesizer`，實機需確認是否搶音或重疊。
   - 同處 `playOptionSound` 目前僅處理 `symbol`、`tone`、`word_`，尚未涵蓋 `compound`（L2 第 2 課「結合韻聽辨」答對後不會重播結合韻讀音）。
5. **例詞適齡與具象化（2026-12-25 已更新）：** `symbols.json` 原 16 個抽象或不適齡例詞（如 `cmp_ian` 原「香煙」→「燕子」、`tone_4` 原「罵人」→「帽子」、`sym_ou`「海鷗」、`sym_an`「安全帽」、`sym_en`「花盆」等）已先行具象化；`tts_text` 發音字則維持不變，待本表實機聽測後統一調整。

---

## 一、37 個注音符號（L1 符號認讀，共 10 課全覆蓋）

進入方式：地圖 → **符號認讀** → 第 1 至第 10 課認讀卡（點大卡片或右上喇叭可重聽）。

### 1.1 聲母（21 個）

| 課次 | ID | 符號 | `tts_text` | 畫面例詞 | `audio_key` | 風險提示 | 結果 | 實機聽感／建議替換字 |
|---|---|---|---|---|---|---|---|---|
| L1-01 | `sym_b` | ㄅ | 玻 | 爸爸 | `zhuyin_b` | — | [ ] | |
| L1-01 | `sym_p` | ㄆ | 坡 | 婆婆 | `zhuyin_p` | — | [ ] | |
| L1-01 | `sym_m` | ㄇ | 摸 | 媽媽 | `zhuyin_m` | — | [ ] | |
| L1-01 | `sym_f` | ㄈ | 佛 | 衣服 | `zhuyin_f` | 二聲 `ㄈㄛˊ` | [ ] | |
| L1-02 | `sym_d` | ㄉ | 得 | 弟弟 | `zhuyin_d` | 多音（`ㄉㄜˊ`／`ㄉㄟˇ`） | [ ] | |
| L1-02 | `sym_t` | ㄊ | 特 | 兔子 | `zhuyin_t` | 四聲 `ㄊㄜˋ` | [ ] | |
| L1-02 | `sym_n` | ㄋ | 訥 | 牛奶 | `zhuyin_n` | 四聲 `ㄋㄜˋ` | [ ] | |
| L1-02 | `sym_l` | ㄌ | 勒 | 老師 | `zhuyin_l` | 多音（`ㄌㄜˋ`／`ㄌㄟ`） | [ ] | |
| L1-03 | `sym_g` | ㄍ | 哥 | 哥哥 | `zhuyin_g` | — | [ ] | |
| L1-03 | `sym_k` | ㄎ | 科 | 口罩 | `zhuyin_k` | — | [ ] | |
| L1-03 | `sym_h` | ㄏ | 喝 | 花朵 | `zhuyin_h` | 多音（`ㄏㄜ`／`ㄏㄜˋ`） | [ ] | |
| L1-04 | `sym_j` | ㄐ | 基 | 雞蛋 | `zhuyin_j` | — | [ ] | |
| L1-04 | `sym_q` | ㄑ | 欺 | 氣球 | `zhuyin_q` | — | [ ] | |
| L1-04 | `sym_x` | ㄒ | 希 | 西瓜 | `zhuyin_x` | — | [ ] | |
| L1-05 | `sym_zh` | ㄓ | 知 | 蜘蛛 | `zhuyin_zh` | — | [ ] | |
| L1-05 | `sym_ch` | ㄔ | 吃 | 吃飯 | `zhuyin_ch` | — | [ ] | |
| L1-05 | `sym_sh` | ㄕ | 詩 | 獅子 | `zhuyin_sh` | — | [ ] | |
| L1-05 | `sym_r` | ㄖ | 日 | 太陽 | `zhuyin_r` | 四聲 `ㄖˋ` | [ ] | |
| L1-06 | `sym_z` | ㄗ | 資 | 桌子 | `zhuyin_z` | — | [ ] | |
| L1-06 | `sym_c` | ㄘ | 雌 | 刺蝟 | `zhuyin_c` | 確認念 `ㄘ` 或 `ㄘˊ` | [ ] | |
| L1-06 | `sym_s` | ㄙ | 思 | 松鼠 | `zhuyin_s` | — | [ ] | |

### 1.2 介音（3 個）

| 課次 | ID | 符號 | `tts_text` | 畫面例詞 | `audio_key` | 風險提示 | 結果 | 實機聽感／建議替換字 |
|---|---|---|---|---|---|---|---|---|
| L1-07 | `sym_i` | ㄧ | 衣 | 衣服 | `zhuyin_i` | — | [ ] | |
| L1-07 | `sym_u` | ㄨ | 烏 | 烏龜 | `zhuyin_u` | — | [ ] | |
| L1-07 | `sym_iu` | ㄩ | 迂 | 下雨 | `zhuyin_iu` | — | [ ] | |

### 1.3 韻母（13 個）

| 課次 | ID | 符號 | `tts_text` | 畫面例詞 | `audio_key` | 風險提示 | 結果 | 實機聽感／建議替換字 |
|---|---|---|---|---|---|---|---|---|
| L1-08 | `sym_a` | ㄚ | 阿 | 阿姨 | `zhuyin_a` | 確認念 `ㄚ` 或 `ㄚˇ` | [ ] | |
| L1-08 | `sym_o` | ㄛ | 喔 | 公雞 | `zhuyin_o` | 確認念 `ㄛ` 或 `ㄨㄛ` | [ ] | |
| L1-08 | `sym_e` | ㄜ | 鵝 | 白鵝 | `zhuyin_e` | 二聲 `ㄜˊ` | [ ] | |
| L1-08 | `sym_eh` | ㄝ | 耶 | 椰子 | `zhuyin_eh` | 帶介音 `ㄧㄝ`（二聲 `ㄧㄝˊ`） | [ ] | |
| L1-09 | `sym_ai` | ㄞ | 哀 | 愛心 | `zhuyin_ai` | — | [ ] | |
| L1-09 | `sym_ei` | ㄟ | 欸 | 杯子 | `zhuyin_ei` | 多音嘆詞 | [ ] | |
| L1-09 | `sym_ao` | ㄠ | 熬 | 蛋糕 | `zhuyin_ao` | 二聲 `ㄠˊ` | [ ] | |
| L1-09 | `sym_ou` | ㄡ | 歐 | 海鷗 | `zhuyin_ou` | — | [ ] | |
| L1-10 | `sym_an` | ㄢ | 安 | 安全帽 | `zhuyin_an` | — | [ ] | |
| L1-10 | `sym_en` | ㄣ | 恩 | 花盆 | `zhuyin_en` | — | [ ] | |
| L1-10 | `sym_ang` | ㄤ | 昂 | 骯髒 | `zhuyin_ang` | 二聲 `ㄤˊ` | [ ] | |
| L1-10 | `sym_eng` | ㄥ | 鞥 | 蜜蜂 | `zhuyin_eng` | 生僻字，確認是否發音 | [ ] | |
| L1-10 | `sym_er` | ㄦ | 兒 | 耳朵 | `zhuyin_er` | 二聲 `ㄦˊ` | [ ] | |

---

## 二、5 個聲調（L2 第 1 課「四聲與輕聲」全覆蓋）

進入方式：地圖（Debug 可加 `-unlockAll`）→ **聲調結合** → **四聲與輕聲**。

| 課次 | ID | 調號顯示 | `tts_text` | 資料例詞 | `audio_key` | 風險提示 | 結果 | 實機聽感／建議替換字 |
|---|---|---|---|---|---|---|---|---|
| L2-01 | `tone_1` | `ˉ`（資料 `""`） | 媽 | 媽媽 | `tone_1` | — | [ ] | |
| L2-01 | `tone_2` | `ˊ` | 麻 | 麻雀 | `tone_2` | — | [ ] | |
| L2-01 | `tone_3` | `ˇ` | 馬 | 馬車 | `tone_3` | — | [ ] | |
| L2-01 | `tone_4` | `ˋ` | 罵 | 帽子 | `tone_4` | — | [ ] | |
| L2-01 | `tone_5` | `˙` | 嗎 | 尾巴 | `tone_neutral` | 單字「嗎」可能念一聲 `ㄇㄚ` | [ ] | |

---

## 三、21 個結合韻（`symbols.json` 定義 21 個；目前 L2 第 2 課出題前 6 個）

進入方式：前 6 個在 **聲調結合 → 結合韻聽辨**（題目音與干擾選項含 `cmp_in`、`cmp_iang`）；其餘尚未排入課堂題目，但已在目錄中定義。

| 課堂出現 | ID | 結合韻 | `tts_text` | 資料例詞 | `audio_key` | 風險提示 | 結果 | 實機聽感／建議替換字 |
|---|---|---|---|---|---|---|---|---|
| L2-02 題 1 | `cmp_ia` | ㄧㄚ | 鴨 | 鴨子 | `zhuyin_ia` | — | [ ] | |
| L2-02 題 2 | `cmp_io` | ㄧㄛ | 唷 | 哎喲 | `zhuyin_io` | — | [ ] | |
| L2-02 題 3 | `cmp_ie` | ㄧㄝ | 耶 | 爺爺 | `zhuyin_ie` | 確認念 `ㄧㄝ` 或 `ㄧㄝˊ`（與 `sym_eh` 同字） | [ ] | |
| L2-02 題 4 | `cmp_iao` | ㄧㄠ | 腰 | 腰帶 | `zhuyin_iao` | — | [ ] | |
| L2-02 題 5 | `cmp_iou` | ㄧㄡ | 優 | 柚子 | `zhuyin_iou` | — | [ ] | |
| L2-02 題 6 | `cmp_ian` | ㄧㄢ | 煙 | 燕子 | `zhuyin_ian` | — | [ ] | |
| L2-02 選項 | `cmp_in` | ㄧㄣ | 因 | 腳印 | `zhuyin_in` | 未當題目主音 | [ ] | |
| L2-02 選項 | `cmp_iang` | ㄧㄤ | 央 | 綿羊 | `zhuyin_iang` | 未當題目主音 | [ ] | |
| 尚未出題 | `cmp_ing` | ㄧㄥ | 英 | 櫻桃 | `zhuyin_ing` | — | [ ] | |
| 尚未出題 | `cmp_ua` | ㄨㄚ | 蛙 | 青蛙 | `zhuyin_ua` | — | [ ] | |
| 尚未出題 | `cmp_uo` | ㄨㄛ | 窩 | 鳥窩 | `zhuyin_uo` | — | [ ] | |
| 尚未出題 | `cmp_uai` | ㄨㄞ | 歪 | 歪斜 | `zhuyin_uai` | — | [ ] | |
| 尚未出題 | `cmp_uei` | ㄨㄟ | 威 | 圍巾 | `zhuyin_uei` | — | [ ] | |
| 尚未出題 | `cmp_uan` | ㄨㄢ | 彎 | 彎腰 | `zhuyin_uan` | — | [ ] | |
| 尚未出題 | `cmp_uen` | ㄨㄣ | 溫 | 保溫杯 | `zhuyin_uen` | — | [ ] | |
| 尚未出題 | `cmp_uang` | ㄨㄤ | 汪 | 汪汪 | `zhuyin_uang` | — | [ ] | |
| 尚未出題 | `cmp_ueng` | ㄨㄥ | 翁 | 老翁 | `zhuyin_ueng` | — | [ ] | |
| 尚未出題 | `cmp_iue` | ㄩㄝ | 約 | 月亮 | `zhuyin_iue` | — | [ ] | |
| 尚未出題 | `cmp_iuan` | ㄩㄢ | 冤 | 花園 | `zhuyin_iuan` | — | [ ] | |
| 尚未出題 | `cmp_iun` | ㄩㄣ | 暈 | 頭暈 | `zhuyin_iun` | 多音（`ㄩㄣ`／`ㄩㄣˋ`） | [ ] | |
| 尚未出題 | `cmp_iong` | ㄩㄥ | 雍 | 游泳 | `zhuyin_iong` | — | [ ] | |

---

## 四、課程音節與詞彙（`ZhuyinSpeechText.swift`）

### 4.1 拼讀音節（L3 拼讀練習、L4 綜合闖關）

| 課次 | ID | 對應拼法 | `ZhuyinSpeechText` 念字 | `audio_key` | 結果 | 實機聽感／備註 |
|---|---|---|---|---|---|---|
| L3-01、L4-02 | `syllable_ba1` | ㄅㄚ（一聲） | 八 | `syllable_ba1` | [ ] | |
| L3-01 | `syllable_ma1` | ㄇㄚ（一聲） | 媽 | `syllable_ma1` | [ ] | |
| L3-01 | `syllable_di4` | ㄉㄧˋ（四聲） | 弟 | `syllable_di4` | [ ] | |
| L3-02 | `syllable_guo1` | ㄍㄨㄛ（一聲） | 鍋 | `syllable_guo1` | [ ] | |
| L3-02 | `syllable_hua1` | ㄏㄨㄚ（一聲） | 花 | `syllable_hua1` | [ ] | |

### 4.2 聽音詞彙（L4 第 1 課「聽音選詞」）

| 課次 | ID | 畫面選項文字 | `ZhuyinSpeechText` 念字 | `audio_key` | 結果 | 實機聽感／備註 |
|---|---|---|---|---|---|---|
| L4-01 題 1 | `word_ba4ba5` | 爸爸 | 爸爸 | `word_ba4ba5` | [ ] | 確認第二字輕聲自然度 |
| L4-01 題 2 | `word_ma1ma5` | 媽媽 | 媽媽 | `word_ma1ma5` | [ ] | 確認第二字輕聲自然度 |
| L4-01 選項 | `word_ge1ge5` | 哥哥 | 哥哥 | `word_ge1ge5` | [ ] | |
| L4-01 選項 | `word_yi2yi5` | 阿姨 | 阿姨 | `word_yi2yi5` | [ ] | ID 為 `yi2yi5`，實際文字為「阿姨」 |
