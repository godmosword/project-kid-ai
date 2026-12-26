# content

`content/` 底下的 JSON 是課程內容的唯一真實版本（single source of truth）。App 與 `pipeline/` 都以這裡為準，不在別處另存一份。

- `schema/` — JSON Schema（`common`、`zhuyin_symbols`、`zhuyin_level`、`episode`、`episode_index`）
- `zhuyin/` — 37 符號定義表與 L1–L4 課程
- `episodes/` — 車車小遊戲單集內容（目前只有 ep-6：一階 `find_car`、二階 `merge_cars`）

## 驗證

```
python3 -m venv pipeline/.venv
pipeline/.venv/bin/pip install -r pipeline/requirements.txt
pipeline/.venv/bin/python pipeline/validate_content.py
pipeline/.venv/bin/python pipeline/validate_content.py --fixtures
```

改了 schema 或驗證規則，要跑 `pipeline/.venv/bin/python pipeline/fixtures/make_fixtures.py` 重新產生正反例，再跑 `--fixtures`。

## 課程結構

- `symbols.json`：21 聲母、3 介音、13 韻母、四聲與輕聲、結合韻。`tts_text` 是系統語音原型要念的字；`audio_key` 是之後預錄音檔的檔名（不含副檔名）。
- `level_1_symbols.json`～`level_4_mixed.json`：分級課程。L1 一開始開放；其後等級的 `unlock_requires` 指向前一級 `level_id`。

## 規則代號

| 代號 | 意思 |
|---|---|
| R-JSON | 不是合法 JSON |
| R-DUP-KEY | 同一物件裡有重複的鍵 |
| R-KIND | `kind` 不是 `zhuyin_symbols` 或 `zhuyin_level` |
| R-CLOSED | 出現沒有定義的欄位 |
| R-REQUIRED | 缺少必填欄位 |
| R-LEN、R-COUNT、R-ENUM、R-PATTERN、R-TYPE、R-RANGE、R-SHAPE | schema 值域或結構不符 |
| R-NFC | 字串沒有做 NFC 正規化 |
| R-STRING-LEAK | 字串含網址、網域、data URI、email、電話，或文字裡有半形 `:`、`@` |
| R-BANNED-WORD | 含禁用詞 |
| R-DUP-ID | id 重複 |
| R-SYMBOLS | 37 符號不完整或聲介韻數量不符 |
| R-TONES | 聲調不是 1–4 與輕聲 |
| R-AUDIO-KEY | 音檔 key 格式不對 |
| R-TTS | 缺少系統語音要念的文字 |
| R-REF | 引用了不存在的符號、聲調、結合韻或答案 |
| R-SPELL | 拼讀拆解或順序不合法 |
| R-UNLOCK | 解鎖前置不存在或等級不對 |
| R-LEVEL-ORDER | 不是剛好 L1–L4 且順序正確 |
| R-EP-REF | 車車小遊戲引用了不存在的角色、詞、符號或集數 |
| R-EP-OPTIONS | 一階選項不是 2–3 個，或正解車不在選項裡 |
| R-EP-INITIAL | 開頭音題的干擾車和正解開頭音相同 |
| R-EP-TTS | 詞或音節的 `tts_text` 缺少，或只是注音字形 |
| R-EP-SPELL | 音節的 `parts` 和 `zhuyin` 不一致，或二階兩台車合起來不等於音節 |
| R-EP-MERGE | 二階車的種類不對（左聲母、右韻母），或干擾車數量不對、和正解相同（第 1 題 0 台，之後每題 1 台） |
| R-EP-IMAGE | 圖 key 不是 `car_*` 或 `prop_*` |
