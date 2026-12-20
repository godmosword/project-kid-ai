# 接續開發計畫

日期：2026-12-20。規劃基準：`main` 的 `77decfe`。  
狀態：**第一批 C0 已依 2026-12-20 `/agent-action 開工` 執行**。其餘節點仍待另一次核准或決策。本檔不授權試玩、送審或改變首版範圍。

風險級別：**L2**（多檔、後續會改到孩子或家長看得到的畫面）。ASR 進正式 App、進度保存、家長摘要、TestFlight／送審仍是之後的 **L3**，不在本計畫一次授權。

## Goal

在不擴大首版範圍的前提下，把目前「模擬器可玩、單元 1 美術已接入」推進到：文件與現況一致、模擬器 UI 回歸有新紀錄、單元 1 能做實機檢查與孩子試玩，再依試玩結果決定修正與是否擴到單元 2–4。

## 現況（規劃依據）

- 四單元內容與引擎已可在模擬器從頭玩到尾。CI 跑 87 個 App 單元測試與 106 個驗證工具測試。
- 已進 App 的執行期圖：角色 `char_diandian`、`char_guesshat`；單元 1 內容圖 13 個 key。`img_card_ai` 仍由猜猜帽渲染，不走通用讀圖。單元 2–4 的 22 個內容 key 仍是暫代圖。地圖仍是原生按鈕，P3 未做。
- 「已進 App」只代表工程接入，不代表商用條款已確認，也不代表定稿美術全部核准。
- 單元 1 試玩彙總仍空白。ASR spike、配音方式、商店聯絡資料都還沒完成。
- 實機阻礙目前有兩處記載，尚未重新核對：`TODOS.md` 寫 CoreDeviceError 4001；`docs/release/verification-baseline.md` 寫裝置已配對，但 Developer Mode 關閉、tunnel 不可用。M1 要先核對現況，再解鎖安裝與執行。
- 驗證基準線在 2026-12-20 只重跑建置、單元測試、工具測試與內容驗證。UI 流程仍是 2026-10-03／`af48ad0` 的 17 條舊結果；目前 Feature Map 已是 23 條，這 23 條還沒在目前 `main` 重跑。
- 文件落後（C0 前）：`TODOS.md` 美術列仍寫「下一步 D1」；`docs/art/next-stage-plan.md` 仍停在 2026-10-03 的舊現況；`docs/art/provenance.md` 表格是空的。C0 已對齊這些敘述。2026-12-20 Michael 確認已進 App 的圖商用條款通過。

### 規格衝突（先列出，不自行裁定）

1. **商用條款 vs 已進 App 的圖。** `TODOS.md` 與 `docs/art/generation-prompts.md` 寫「確認前不放進 App」；`docs/art/provenance.md` 已記 2026-10-04 查核，且 D1／D3 圖已在 App。要 Michael 確認：已進 App 的圖算不算已核准可商用。
2. **舊美術計畫的閘門 vs 已合併的 P4。** `next-stage-plan.md` 寫進 D4 前要完成 P3 地圖；實際上 P4 已合併、P3 未做。要 Michael 確認：單元 1 試玩是否允許在「有角色與單元 1 內容圖、地圖仍是按鈕」的狀態下進行。
3. **provenance 空表 vs 已核准素材。** D1／D3 已標核准並進 App，但來源表沒有逐張列。

## Scope

本輪只授權到「單元 1 試玩完成、問題整理出來」為止：

- C0 文件對齊。
- C1／C2 模擬器 23 條 UI 回歸與基準線更新。
- M1 核對並打通實機安裝。
- C3a 大人在實機檢查單元 1。
- C4 單元 1 孩子試玩彙總。
- C5 ASR spike（可與試玩並行，不進正式 App）。
- C8 整理試玩問題，等 Michael 排序。

可另案並行、但要 Michael 在本計畫裡勾選才做：

- C6 Grok 改 mid-fi 04／04b、同步 Notion。
- C7 地圖高保真設計稿（D2），不接入 App。

試玩後的修正、單元 2–4 大人實機檢查、D5 美術，都要另提 Plan 或另一次決策。

## Out of scope

- 正式 App 加入語音辨識、麥克風、隱私 key（L3）。
- 進度保存、貼紙本、家長閘、本週摘要、匯出。
- 改 `content/schema/`、事件 `emit`、網路白名單、真模型猜測（S4）。
- 單元 2–4 正式美術批量製作。
- 本輪把單元 2–4 大人實機檢查當交付門檻。
- App 圖示、商店截圖、TestFlight、App Store 送審。
- 預錄配音接口。
- 改 `AGENTS.md` 角色分工。
- 把地圖高保真接入 `MapView.swift`。

## 待 Michael 決策

1. 已進 App 的 D1／D3 圖，商用條款是否確認通過。
2. 單元 1 試玩是否接受「地圖尚未高保真」。
3. 本輪是否做 C6、C7。
4. 試玩後：修正優先順序、是否加「AI 看到的」欄、是否改系統語音、是否開始單元 2–4 美術與實機檢查。

未決前，不開始 D5，不把 spike 結果寫進正式 App，不把 C0 寫成「商用已核准」。

## Task DAG

五條工作流分開，不共用一個過時的「配對完成」前提。

```text
流 A 文件與模擬器
  C0 文件對齊 → C1 重跑 23 條 UI 流程 → C2 只更新這次重跑的基準線列

流 B 實機準備
  M1 核對配對／Developer Mode／tunnel → 能安裝並打開 Debug KidsAI

流 C 單元 1 試玩回路
  M1 → C3a 大人實機檢查單元 1 → C4 孩子試玩彙總 → C8 整理問題 → Michael 排序
  之後的修正、再試玩、單元 2–4 檢查：另案

流 D 並行但不進正式 App
  M1 → C5 ASR spike（只交數字）

流 E 設計／Notion（需本計畫勾選）
  C6 mid-fi 04／04b 與 Notion
  C7 地圖高保真設計稿（D2 門檻，不接入 App）
```

| 節點 | 誰 | 先決條件 | 做什麼 | 完成門檻 | 不做 |
|---|---|---|---|---|---|
| C0 | 文件執行者 | 本計畫核准 | 同步 TODOS 美術列、舊美術計畫現況、provenance、基準線過時美術句 | 文件寫出實際已接入的 13 個內容 key、2 個角色 runtime key、`img_card_ai` 例外；商用與核准狀態只記可核實來源，未決就標待確認 | 不因「已進 App」寫成商用已通過；不改 App |
| C1 | Mac 上的 verify-kidsai | C0 可先做；不依賴實機 | 用目前 `main` 重跑 23 條 UI 流程 | 每條有通過或失敗紀錄；失敗先停 | 不把 17 條舊結果或舊證據算成這次通過 |
| C2 | 文件 | C1 有結果 | 只改這次重跑的列 | 寫明 23 條是本輪回歸；實機、語音、VoiceOver、減少動態效果仍未驗證 | 不用基準線代替之後 UI PR 的證據 |
| M1 | Michael | 無 | 核對並排除目前實機阻礙 | iPhone 能安裝並打開 Debug KidsAI；大人能從地圖進入單元 1 | 不寫孩子資料 |
| C3a | Michael | M1 | 大人在 iPhone 玩單元 1，看拖曳、VoiceOver、語音、減少動態效果 | 單元 1 問題清單 | 本輪不把單元 2–4 實機檢查當完成條件 |
| C4 | Michael | M1；建議先做 C3a | 依 unit1 protocol 試玩單元 1 | 彙總表只有合計與共通觀察 | 不寫姓名、原話、照片、錄音 |
| C5 | Michael | M1 | 依 spike protocol 實測 | 報告只有數字；當天刪 ASRSpike | 不把 ASR 做進正式 App |
| C6 | Grok | 本計畫勾選 C6 | mid-fi 04／04b 改三鈕；同步 Notion | 與內容 v1、首版範圍一致 | 不改 App |
| C7 | Grok | 本計畫勾選 C7 | 地圖高保真設計稿 | 保留四島、鎖、星星、下方問句；一般字級／SE／AX2 預覽可讀；Michael 核准設計稿 | 不改 `MapView.swift`；「看過」不算核准 |
| C8 | Claude | C4 彙總已填 | 整理要修項 | 阻斷與可延後分開，交 Michael 排序 | 不直接改玩法 |

## Files

| 節點 | 候選檔案 |
|---|---|
| C0 | `TODOS.md`、`docs/art/next-stage-plan.md`、`docs/art/provenance.md`、`docs/release/verification-baseline.md` |
| C2 | `docs/release/verification-baseline.md` |
| C4 | `docs/playtests/unit1-report.md` |
| C5 | `docs/spikes/asr-spike-report.md` |
| C6 | `design/` 內 mid-fi HTML；Notion 不在本 repo |
| C7 | `design/` 地圖參考稿 |

不改 `content/schema/`、`app/project.yml` 簽署或套件。後續修正檔案等各案 Plan 再列。

## Verification

本計畫本身：核對連結、35 個內容 key、13＋2 個已接入執行期圖、試玩與 spike 文件仍是空白模板。

C1／C2：

```bash
C=.claude/skills/verify-kidsai/control-kidsai
$C sim ensure && $C sim boot && $C sim statusbar
$C build --for-testing && $C install && $C doctor
# 依 Feature Map 逐條 record --flow；失敗即停
pipeline/.venv/bin/python pipeline/validate_content.py
pipeline/.venv/bin/python pipeline/validate_content.py --fixtures
python3 -m unittest discover .claude/skills/verify-kidsai/tests
cd app && xcodegen generate
xcodebuild -project KidsAI.xcodeproj -scheme KidsAI -destination 'platform=iOS Simulator,name=iPhone 17e' CODE_SIGNING_ALLOWED=NO test -skip-testing:KidsAIUITests
```

C4／C5 只接受彙總與數字。之後任何 UI PR 仍要自己的 `record --flow`、最終截圖、Feature Map 與 design-map。

## Risks / rollback

- 文件把未決商用條款寫成已通過：C0 禁止這種寫法。回退該文件 commit。
- 用過時 P3 閘門擋住單元 1 試玩：衝突 2 未決前，不把地圖高保真當試玩前置。
- 把 23 條模擬器回歸寫成實機或無障礙通過：C2 禁止。
- 試玩資料外洩：只收彙總。
- 一次做完整條 DAG：禁止。核准後第一批只做 C0。

## 最小驗證命令（核准後第一批）

```bash
git rev-parse HEAD   # 從 77decfe 或更新的 main 開始
# C0 之後：人工核對衝突 1–3 仍標待確認，且 provenance 沒有虛構來源
```

## 本計畫審查

2026-12-20 完成一次獨立 Codex 唯讀工程審。採納：

1. 實機阻礙改為先核對配對、Developer Mode、tunnel，不沿用單一過時原因。
2. 單元 1 試玩回路與單元 2–4 檢查分開；本輪不把四單元實機檢查當交付。
3. C6／C7 改為需本計畫勾選；C7 完成門檻對齊 D2，且不接入 App。
4. C0 分開記錄「已進 App」「來源可核實」「商用是否確認」。
5. C1／C2 寫明 23 條是本輪回歸，不延伸成實機或輔助使用通過。

未採納為本輪實作項：無。審查沒有要求現在改 App。

## 收尾

- 本計畫：C0、C1、C2 已做；C6 的 repo mid-fi 已改，Notion 仍無法連上。
- 2026-12-20 Michael 決定：商用條款確認通過；單元 1 試玩前要先做地圖高保真；本輪做 C6，其後也開始 C7。
- C7 設計稿在 `design/map-hifi/`。2026-12-20 Michael 已核准這份設計稿。接入 App 仍要另提 L2 計畫，這次不改 `MapView.swift`。
- 決策 4（試玩後事項）仍待試玩後再定。
- 不要一次做完整條 DAG。
- 各 UI／L3 項仍要各自的 Plan。

實際參與：Grok 起草計畫並執行 C0 文件對齊；Codex 做獨立唯讀工程審。C0 沒有改 App。
