# App Store 送審資料（首版）

更新：2026-12-25。依注音轉型完成後的實際行為（`a03653a`）與 Notion「合規／資料流 Checklist v1.2」整理（後續待辦見[注音版接續開發計畫](../continuation-plan.md)）。App 若改動會碰到資料或隱私的行為，這份、[隱私權政策](privacy-policy.md)與 `app/KidEducation/PrivacyInfo.xcprivacy` 都要一起改。

## 還沒準備好的

| 項目 | 狀態 | 誰 |
|---|---|---|
| 聯絡信箱（政策與 App Store 的支援聯絡） | 佔位符，送審前填 | Michael |
| 隱私權政策網址、支援網址 | 未定（GitHub Pages 或其他） | Michael |
| 律師看隱私權政策與未成年人個資（Checklist T1） | 待做 | Michael |
| **Kids Category 年齡帶與文案對齊（待與律師確認）** | 目前 `AGENTS.md`、`README.md` 與[隱私權政策](privacy-policy.md)寫「3–8 歲」，原送審草稿暫列勾選 Kids Category **6–8**（商店描述寫 5 歲共玩）。Apple 可能要求跨年齡帶時勾選最小一檔（5 歲以下）或調整對外年齡文案；勾選上架後很難撤回，送審前與律師一併定案 | Michael |
| 讀 Review Guidelines 1.3、5.1.4（Checklist R1） | 下面已逐條對照，送審前再看一次最新版 | Michael |
| 開發者名稱（政策裡的「我們」） | 待定 | Michael |
| App 顯示名稱 | 已定：ㄅㄆㄇ冒險島 | Kaiyi |
| 發音實機聽測定稿（或切換預錄音檔） | 待實機人耳聽測 | Michael |
| iPad 相容模式的橫向（審查員常用 iPad 測） | 實機確認一次 | Michael |
| 定稿美術、注音版設計稿、商店截圖、App 圖示（目前 `project.yml` 暫設空圖示） | 待補 | Michael |
| 實機試玩、TestFlight | 等實機 Developer Mode 與簽署 | Michael |

## App Store Connect 要填的

- **主要類別：** 教育（Education）。
- **Kids Category：** 是。**年齡帶檔位待與律師確認**（候選：維持原草稿 **6–8** 並調整對外文案，或改勾 **5 歲以下** 以涵蓋 3–8 歲定位中的最小年齡；勾選上架後很難變更）。
- **App 隱私（營養標籤）：** **不收集資料（Data Not Collected）**。理由：
  - App 不連網，也不傳任何資料出裝置。
  - 學習進度（課程 ID、星星數、解鎖等級）只存在這台裝置的本機 `UserDefaults`，不上傳、不含姓名或年齡。
  - 沒有帳號，也沒有任何第三方 SDK。
- **年齡分級問卷：** 內容類題目都選「無／否」（沒有暴力、恐怖、成人主題、賭博、不受限的網頁瀏覽、使用者產生內容或聊天）。「為兒童製作（Made for Kids）」選「是」，年齡帶依上方定案填寫。問卷會改版，送審前照最新版逐題確認。
- **出口合規（加密）：** App **不使用任何加密**，也不發任何網路請求（轉型前舊版的 CryptoKit 核准碼檢查已移除）。`app/project.yml` 已設定 `INFOPLIST_KEY_ITSAppUsesNonExemptEncryption = NO`。若 App Store Connect 詢問是否使用非豁免加密，填「否」。
- **價格與內購：** 沒有 App 內購買。

## Kids Category 規定對照

| 規定 | ㄅㄆㄇ冒險島 |
|---|---|
| 1.3、5.1.4：不得有第三方分析或廣告 | 沒有任何第三方套件（[AGENTS.md](../../AGENTS.md) 硬規則） |
| 1.3：連到 App 外或購買前要有家長閘 | 沒有外部連結、沒有系統設定跳轉，也沒有購買，不需要家長閘 |
| 5.1.4：不得傳出可識別個人的資料 | 不連網、不收集任何個人資料；本機僅存課程完成進度 |
| 5.1.1：要有隱私權政策 | [中英雙語草稿](privacy-policy.md)，公開網址待定 |
| 2.3：描述與截圖要和 App 一致 | 等注音版定稿美術與圖示完成後重拍商店截圖 |

## 給 App Review 的說明（英文，貼到 Review Notes；`<age band>` 送審前依定案填入）

> ㄅㄆㄇ冒險島 is a Traditional Chinese Zhuyin (Bopomofo) phonetic learning app for children (Kids Category, `<age band>`). The app speaks Zhuyin symbols and Mandarin prompts using Apple's built-in on-device speech synthesis (`AVSpeechSynthesizer`, `zh-TW`); please turn Silent Mode off so you can hear the audio. No account, login, or internet connection is required.
>
> On launch, the home map shows four progressive levels: "符號認讀" (Level 1, unlocked at start), "聲調結合" (Level 2), "拼讀練習" (Level 3), and "聽音闖關" (Level 4). Tap "符號認讀" and choose any lesson to begin. Each activity guides the child through symbol flashcards, listen-and-pick questions, tone recognition, or tap/drag-to-spell exercises. Tap the green "下一個" (Next) or "完成" (Finish) button at the bottom to advance. To leave a lesson or level list, press and hold the X button in the top-left corner for 1.5 seconds (a short tap shows a gentle reminder so young children do not exit by accident). Completing all required lessons in a level unlocks the next level.
>
> Learning progress (lesson IDs, star counts, and unlocked level only—no names, ages, or personal data) is saved locally on the device via `UserDefaults` (`CA92.1`) and removed if the app is deleted. The app is iPhone portrait only (running in iPhone compatibility mode on iPad), makes zero network requests, does not access the microphone or speech recognition, collects no data, and contains no ads, analytics, third-party SDKs, external links, or in-app purchases.

## 正式版（Release build）的確認

2026-12-25 在 `a03653a` 以 `xcodebuild -project app/KidEducation.xcodeproj -scheme KidEducation -configuration Release -destination 'generic/platform=iOS Simulator'` 實測確認（送審前請對最終 Archive 再跑一次）：

- **無 Debug 測試入口：** 驗證專用啟動參數（`-openUnit`、`-openLesson`、`-beat`、`-unlockAll`、`-resetProgress`）與 `ObserverMenu` 皆包在 `#if DEBUG` 內；以 `strings` 掃描 Release 執行檔 `KidEducation.app/KidEducation` 為 0 命中。
- **無敏感權限 key：** Release `Info.plist` 中 `CFBundleDisplayName = "ㄅㄆㄇ冒險島"`、`ITSAppUsesNonExemptEncryption = false`，沒有 `NSMicrophoneUsageDescription`、`NSSpeechRecognitionUsageDescription` 或任何其他 `*UsageDescription`。
- **課程資源完整：** Release bundle 內含 `zhuyin/` 五個 JSON（`symbols.json` 與 `level_1`–`level_4`）。
- **Privacy Manifest 與符號一致：** `app/KidEducation/PrivacyInfo.xcprivacy` 申報 `NSPrivacyTracking = false`、`NSPrivacyCollectedDataTypes = []`，並申報 `NSPrivacyAccessedAPICategoryUserDefaults`（理由碼 `CA92.1`：僅讀寫本 App 自身的學習進度）。以 `nm -u` 檢查 Release 執行檔引用的外部符號，僅命中 `_OBJC_CLASS_$_NSUserDefaults`，無 `CryptoKit`、`systemUptime`、`mach_absolute_time`、`statfs` 等其他清單項目。
