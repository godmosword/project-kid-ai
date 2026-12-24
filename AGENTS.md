# Project KidEducation（ㄅㄆㄇ冒險島）— Agent 規則

本檔是所有 AI agent（Claude Code、Codex、Grok）的共同規則。規則只改這一份，`CLAUDE.md` 只負責匯入本檔。

## 專案一句話
給 3–8 歲孩子的 iOS 注音學習 App「ㄅㄆㄇ冒險島」。依程度分級：L1 基礎 37 符號認讀 → L2 聲調與結合韻 → L3 二拼／三拼拖曳拼讀 → L4 聽音詞彙與綜合闖關。Xcode 專案／Target／Scheme／Swift Module 為 `KidEducation`，Bundle ID 為 `com.godmosword.kideducation`，repo 為 `project-kid-education`。

## 角色
- **寫程式：** Claude Code（唯一寫手）
- **審 PR：** Codex、Grok
- **定案：** Michael（人類）。遇到需要決定的事，停下來問，不要自行決定。

## 工作流程
- **先計畫再動手：** 每個任務先提出計畫（要改哪些檔、怎麼驗證、有什麼風險），等 Michael 同意後才寫程式。
- **風險分級與審查：** 以 [docs/AGENT-WORKFLOW.md](docs/AGENT-WORKFLOW.md) 為準（L0／L1 可直接做、事後回報；L2／L3 用 `/agent-plan`、`/agent-action`）。
- **Git：** 一律開新分支並開**草稿 PR**；**禁止直接 commit 或 push 到 `main`**。不得 force push。合併只由 Michael 決定。
- **UI 證據：** 「碰到 UI」指改到孩子或家長看得到的畫面或流程，包括 `app/KidEducation/UI/`、`app/KidEducation/KidEducationApp.swift`、`content/zhuyin/` 的文字或流程，以及進 App 的 design token。這類 PR 必須附上照 `.claude/skills/verify-kideducation/SKILL.md` 產出、並用 `control-kideducation evidence publish` 推到 `godmosword/project-kid-education-evidence` 的證據：受影響功能的 `record --flow` 縮時影片（同一段裡要有觸發動作和最終狀態）加上最終畫面截圖，並寫明 feature id 和進入點。同一個 PR 要同步更新 Feature Map（`references/features/`、`references/design-map.md`）。用啟動參數跳關只能準備前置狀態，不能當證明本身。審查者（Codex、Grok）要拿證據對照功能檔和 `design-map.md` 的設計稿，列出不一致的地方。證據永遠不得出現兒童資料。
- **每日維護：** launchd 每天自動執行的 `/maintain-verification-skill` 只能改 `.claude/skills/verify-kideducation/` 的 `SKILL.md` 與 `references/`（不能改 harness），最多開一個 draft PR，由 Michael 核准合併；agent 不得 push、不得合併、不得發布證據。push 與開 PR 只由 wrapper 在範圍防護與洩漏掃描通過後進行（見 SKILL.md 的 Maintain）。
- **一個 PR 只做一件事。** PR 描述寫清楚：做了什麼、怎麼驗證、已知限制。
- **不確定就問，不要猜。** 規格互相衝突時，列出衝突並詢問 Michael。

## 技術硬規則
- **客戶端：** SwiftUI 原生 iOS。
- **最低 iOS 版本：** iOS 17。不得使用高於最低版本的 API，除非用 `if #available` 包起來並提供退路。
- **專案檔：** 由 XcodeGen 產生。只改 `app/project.yml`，不要手改 `.xcodeproj`；`.xcodeproj` 不進 git。
- **第三方套件：** 一律不得加入（SPM、CocoaPods 皆同），除非 Michael 在 PR 中明確同意。
- **分析／廣告／崩潰回報 SDK：** 一律禁止（App Store Kids Category 規定）。
- **網路：** App 預設不發出任何網路請求。例外只限白名單內的自家端點（目前：無）。
- **語音：** 只允許裝置端系統語音或 App 內預錄音檔。不做語音辨識、不用麥克風，不得新增 `NSMicrophoneUsageDescription`／`NSSpeechRecognitionUsageDescription`。
- **兒童資料：** 只存本機。不得收集或傳出姓名、聲音檔、照片、裝置識別碼。
- **公開 repo：** 本 repo 是 public。不得 commit 任何金鑰、token、`.env` 或憑證；金鑰只放本機環境變數。不得出現兒童姓名、錄音、照片或可識別個人的測試紀錄。

## 目錄
- `app/` — SwiftUI 客戶端（XcodeGen）
- `content/` — 注音課程 JSON＋JSON Schema，內容的唯一真實版本
- `pipeline/` — 離線內容驗證（Python）
- `design/` — 設計 token 與風格參考，不打包進 App
- `docs/` — 決策紀錄與發布資料
- `.claude/skills/verify-kideducation/` — 驗證 skill、`control-kideducation` CLI、Feature Map 與設計對照（所有 agent 都要讀）

## 文件來源
- **決策：** 以已核准的注音轉型計畫與 Michael 的確認為準。
- **程式與內容：** 以本 repo 為準。
