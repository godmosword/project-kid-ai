# 注音版接續開發計畫

日期：2026-12-25。規劃基準：`main` 的 `a03653a`。  
狀態：**2026-12-25 核准開工**。依「一個 PR 只做一件事」拆為 PR1–PR6 分支與草稿 PR 推進；涉及規格衝突或外部素材授權的節點，等 Michael 定案後才動手。本檔不授權實機試玩、TestFlight 或 App Store 送審。

## Goal

在注音轉型計畫（PR #1–#5）全數合併的基礎上，補齊路線圖文件、用更名後的 `KidEducation` 重錄並發布模擬器證據、對齊送審與隱私文件、完成 37 符號與聲調的實機人耳聽測、建立注音版設計稿對照，並解決每日自動維護因睡眠／逾時而 blocked 的問題。

## 現況（規劃依據）

- **轉型計畫已完成：** 清場、發音層與 L1–L4 課程資料（[#29](https://github.com/godmosword/project-kid-education/pull/29)）、互動課堂與本機 `UserDefaults` 進度保存（[#30](https://github.com/godmosword/project-kid-education/pull/30)）、全面更名為 `KidEducation`／「ㄅㄆㄇ冒險島」（[#31](https://github.com/godmosword/project-kid-education/pull/31)）皆已合併進 `main`。
- **測試與內容現況（`a03653a`）：** App 單元測試 51 項（11 suites）、`verify-kideducation` 工具測試 106 項、`content/zhuyin/` 5 個內容檔與 validator `--fixtures` 皆通過。
- **驗證債：** [#31](https://github.com/godmosword/project-kid-education/pull/31) 更名後僅重跑 `map-to-unit1`，其餘 UI 流程尚未在新名稱與新 Bundle ID（`com.godmosword.kideducation`）下重錄；[#29](https://github.com/godmosword/project-kid-education/pull/29)–[#31](https://github.com/godmosword/project-kid-education/pull/31) 的證據皆未發布至公開證據 repo。目前 `godmosword/project-kid-education-evidence` 已建立且本機 `gh` 具寫入權限。
- **送審與基準線文件落後：** [docs/release/app-store-submission.md](release/app-store-submission.md) 仍停在轉型前的 AI 教學描述與舊 CryptoKit 敘述；[docs/release/verification-baseline.md](release/verification-baseline.md) 仍記錄轉型前 23 條舊流程結果。
- **發音現況：** 目前以裝置端 `SystemTTSProvider`（`zh-TW`）搭配 `content/zhuyin/symbols.json` 的 `tts_text` 與 `ZhuyinSpeechText.swift` 發音，尚未經實機人耳聽測定稿；`BundledAudioProvider` 僅有骨架，尚無預錄音檔。
- **設計稿缺口：** [design-map.md](../.claude/skills/verify-kideducation/references/design-map.md) 列出的 7 個注音版畫面皆尚無設計稿，目前僅以 `design/tokens/kideducation.tokens.json` 與 Feature Map 為準。
- **每日維護維運：** 本機 LaunchAgent 已更新為 `com.godmosword.kideducation.maintain-verify`，但過去排程常於凌晨執行時因電腦睡眠或 90 分鐘逾時而 blocked。

## Scope

- **PR1（L1，本檔）：** 新增 `docs/continuation-plan.md`，並修正 `docs/release/` 內指向轉型清場已刪除檔案的失效連結。
- **PR2（L1–L2）：** 在專用模擬器 `KidEducation-Verify` 重錄全部 UI 流程與啟動畫面證據、完成逐格審查後 `evidence publish` 到 `godmosword/project-kid-education-evidence`，同步更新 Feature Map（若有 drift）與 [docs/release/verification-baseline.md](release/verification-baseline.md)。不改 App 程式碼。
- **PR3（L2）：** 對齊 [docs/release/app-store-submission.md](release/app-store-submission.md) 與 [docs/release/privacy-policy.md](release/privacy-policy.md) 至注音版現況（移除過時的 CryptoKit 敘述、更新 Review Notes 與 `PrivacyInfo.xcprivacy` 的 `UserDefaults`／`CA92.1` 說明，並依 Michael 定案處理年齡帶）。
- **PR4（L1–L2）：** 第一步先依 `content/zhuyin/symbols.json` 與 `app/KidEducation/Speech/ZhuyinSpeechText.swift` 產出 37 符號＋聲調＋結合韻＋課程音節／詞彙的實機聽測表（放 `docs/`）；待 Michael 實機人耳勾選後，再針對念不準的項目調整 `tts_text` 並跑內容驗證。
- **PR5（L1）：** 依 Michael 決定的製作方式，在 `design/` 補齊 [design-map.md](../.claude/skills/verify-kideducation/references/design-map.md) 所列 7 個畫面的注音版 mid-fi 參考稿（不打包進 App），並更新 `design-map.md` 對照。
- **PR6（L2）：** 依 `pmset -g log` 查清凌晨睡眠與逾時原因，修正每日維護 harness（`.claude/skills/verify-kideducation/lib/kideducation_maintain.py`、`maintain/run-daily.sh`），補齊 `tests/test_maintain.py` 與 `SKILL.md` 說明。

## Out of scope

- 新增第三方套件、分析／廣告／崩潰 SDK、任何網路請求。
- 語音辨識、麥克風或錄音權限（`NSMicrophoneUsageDescription`／`NSSpeechRecognitionUsageDescription`）。
- 收集或傳出任何兒童個人資料。
- 在預錄音檔音源與授權未定案前，將音檔打包進 App。
- 在注音版設計稿核准前，依新設計稿改動 `app/KidEducation/UI/` 畫面。
- 簽署實機 archive、TestFlight 上傳或正式送審 App Store（屬 L3，需另案核准）。

## 待 Michael 決定（未決前不自行裁定）

1. **Kids Category 年齡帶與產品定位衝突（擋 PR3）：** `AGENTS.md`、`README.md` 與 `docs/release/privacy-policy.md` 皆寫「給 3–8 歲孩子」，但 `docs/release/app-store-submission.md` 寫勾選 Kids Category **6–8**（商店描述寫 5 歲可共玩）。Apple 審查跨年齡帶時可能要求勾選最小年齡帶（5 歲以下）或調整文案定位，需決定採哪一種口徑。
2. **預錄音檔來源與授權（PR4 聽測之後）：** 若系統語音部分符號聽測不理想、或決定改用 `BundledAudioProvider`，需決定音源（自行錄製、委託配音或教育部／公開授權音檔）與商用條款。
3. **注音版 7 張設計稿由誰製作（擋 PR5）：** 由 agent 依 `kideducation.tokens.json` 與 `design/style-tile/` 先產 HTML mid-fi 供核准，或交由設計師／美術另行繪製。
4. **關卡解鎖規則是否定案：** 目前 `ProgressStore` 採轉型計畫第 3.2 節初值（L1 預設開放，完成前一級全部 `required: true` 必修課後依序解鎖下一級；答錯 0 次 3 星、1–2 次 2 星、3 次以上 1 星），確認是否維持或調整。

## Task DAG 與 PR 拆分

```mermaid
flowchart LR
  pr1[PR1_路線圖與失效連結修復] --> pr2[PR2_重錄6條流程與發布證據]
  pr1 --> pr3[PR3_送審與隱私文件對齊]
  pr1 --> pr4a[PR4a_產出實機聽測表]
  pr4a --> pr4b[PR4b_依聽測結果調整tts_text]
  pr1 --> pr5[PR5_7畫面mid_fi與design_map]
  pr1 --> pr6[PR6_每日維護睡眠與逾時修復]
  pr5 --> ui_align[後續另案：對照核准設計稿調整UI]
```

| PR | 級別 | 負責 | 先決條件 | 交付內容與檔案 | 驗收方式 |
|---|---|---|---|---|---|
| PR1 | L1 | Agent | 本計畫核准 | 新增 `docs/continuation-plan.md`；修 `docs/release/app-store-submission.md`、`docs/release/verification-baseline.md` 失效連結 | 全 repo Markdown 相對連結檢查 0 缺檔 |
| PR2 | L1–L2 | Agent | `KidEducation-Verify` 可用、`gh` 已登入 | 跑 `map/app-launch` 與 `FLOWS` 6 條流程（`map-to-unit1`、`hold-to-exit`、`listen-pick`、`tone-pick`、`drag-order`、`progress-persist`），逐格審查後 `evidence publish`；更新 `docs/release/verification-baseline.md`（若有 drift 同步改 `references/features/*.md`） | `doctor` 通過、6 條流程全數 `passed: true`、`evidence review --ok`、`evidence publish` 成功、無兒童或個人資料 |
| PR3 | L2 | Agent（待決策 1） | Michael 定案年齡帶口徑 | 更新 `docs/release/app-store-submission.md`、`docs/release/privacy-policy.md` | 對照 `app/project.yml`、`PrivacyInfo.xcprivacy` 與實際程式碼（無 CryptoKit、有 `CA92.1`），無過時舊版敘述 |
| PR4a | L1 | Agent | 無 | 新增 `docs/zhuyin-tts-listening-sheet.md`（涵蓋 37 符號、5 聲調、22 結合韻及課程音節／詞彙對照） | 與 `content/zhuyin/symbols.json` 及 `ZhuyinSpeechText.swift` 筆數與內容 100% 一致 |
| PR4b | L2 | Michael 聽測 → Agent 修改 | PR4a 完成且 Michael 實機勾選 | 調整 `content/zhuyin/symbols.json` 或 `ZhuyinSpeechText.swift` 不準確讀音 | `pipeline/validate_content.py`（含 `--fixtures`）與 `KidEducationTests` 全過，實機複聽確認 |
| PR5 | L1 | 待決策 3 | Michael 決定製作方式 | `design/` 下 7 個畫面的注音版 mid-fi 與 `.claude/skills/verify-kideducation/references/design-map.md` 更新 | 7 個畫面皆有對應參考稿且不進 App bundle |
| PR6 | L2 | Agent（待方案確認） | `pmset -g log` 根因確認與方案拍板 | 更新 `lib/kideducation_maintain.py`、`maintain/run-daily.sh`、`tests/test_maintain.py`、`SKILL.md` | `python3 -m unittest discover .claude/skills/verify-kideducation/tests` 全過，並用 `--dry-run`／`--no-push` 驗證 |

## Risks / rollback

- **模擬器 UI 測試收尾卡住或行程上限（PR2）：** Xcode 27 偶爾在測試結束後卡住收尾；`control-kideducation` 會在 `done` 旗標出現 30 秒後停掉卡住的 `xcodebuild` 並重開專用模擬器。若遇 Mac 行程上限中斷，分批執行並於收尾跑 `cleanup`。
- **證據誤含非 App 畫面（PR2）：** 發布前強制跑 `evidence frames` 並逐張人工／視覺檢查，通過才跑 `evidence review --ok`；萬一推錯，停下來詢問 Michael，不自行改寫公開證據歷史。
- **未決事項被寫成定案（PR3／PR5）：** 決策 1–4 在 Michael 拍板前一律保持待決標記，各分支獨立從 `origin/main` 切出草稿 PR，回退時直接關閉該草稿 PR 即可，不影響其他節點。

---

## 美術路線圖（2026-12-25 啟動）

PR1–PR6（[#32](https://github.com/godmosword/project-kid-education/pull/32)–[#37](https://github.com/godmosword/project-kid-education/pull/37)）合併後，美術分五階段逐案推進（每階段獨立開草稿 PR，經 Michael 核准後才往下一階段走）：

1. **美術第一階段（規格、來源與盤點重建，不生新圖、不改 App）**：
   - 美術規格書：[docs/art/art-spec.md](art/art-spec.md)（沿用方向 A 扁平圓角、吉祥物只留「點點」、圖內嚴禁任何注音與國字、記錄 `kideducation.tokens.json` 四島命名落差）。
   - 生圖 Prompt 模板：[docs/art/generation-prompts.md](art/generation-prompts.md)。
   - 來源與商用條款紀錄：[docs/art/provenance.md](art/provenance.md) 與參考圖說明 [design/art/README.md](../design/art/README.md)（自 `40d8acd^` 取回 `style-a/` 3 張與 `d1/` 點點 2 張設定稿並核對 SHA-256）。
   - 候選配圖與換詞清單：[docs/art/asset-inventory.md](art/asset-inventory.md)（盤點 37 符號、5 聲調、21 結合韻與 L4 詞彙共 69 筆內容 ID，標出「香煙」、「罵人」與抽象例詞待 Michael 定案）。
2. **美術第二階段（吉祥物點點注音版）**：確認點點角色個性描述、補齊「慶祝」表情，裁切轉入 `app/KidEducation/Assets.xcassets` 並登記 `ArtResources.swift`。
3. **美術第三階段（例字與詞彙圖卡）**：依 Michael 對 `asset-inventory.md` 的換詞定案先更新內容 JSON，再分批生圖、核准、接入 `ArtView`（優先 L4 詞彙，其次 L1 符號與 L2 結合韻）。
4. **美術第四階段（地圖四座島插畫）**：繪製 L1 符號認讀島、L2 聲調結合島、L3 拼讀練習島、L4 聽音闖關島正式插畫，替換 `MapView` 暫代 SF Symbols。
5. **美術第五階段（App Icon 與慶祝小圖）**：製作 1024×1024 不透明無文字 App Icon 與過關星星／貼紙小圖。

