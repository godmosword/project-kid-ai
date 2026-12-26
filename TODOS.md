# 待辦事項

更新：2026-12-26。基準：`main` 的 `961150b`。Git 一律分支＋草稿 PR，禁止直接推 `main`。未決事項在 Michael 定案前不自行裁定。

詳細範圍見 [docs/continuation-plan.md](docs/continuation-plan.md)、[docs/release/app-store-submission.md](docs/release/app-store-submission.md)、[docs/release/verification-baseline.md](docs/release/verification-baseline.md)。

## 已完成

| 項目 | 狀態 |
|---|---|
| 注音轉型：清場、發音層、L1–L4 課程資料、互動課堂、更名 | 已合併（#29–#31） |
| 接續計畫、舊注音流程證據重錄、送審文件對齊、聽測表、七屏 mid-fi、每日維護排程 | 已合併（#32–#37） |
| 美術規格、例詞換詞、點點接入旁白框與完成頁 | 已合併（#38–#41） |
| 完成頁寫入進度、每日維護 2026-12-25 | 已合併（#42–#43） |
| 冷啟動進入 ep-6「聽聲音找車車」、再玩一次與長按離開後自動唸題 | 已合併（#44–#45） |
| 二階「兩台車車合體」、每日維護 2026-12-26 | 已合併（#46–#47） |

## 仍待決定

- Kids Category 年齡帶：產品文案寫 3–8 歲，送審草稿暫列 6–8。見 [送審清單](docs/release/app-store-submission.md)。
- 系統語音聽測後，若部分符號念不清楚，是否提早補預錄音檔，以及音源與授權。
- 解鎖規則是否維持轉型計畫第 3.2 節初值。舊 L1–L4 入口目前走不到，這項要等入口怎麼接回來再定。
- 開發者名稱、聯絡信箱、隱私權政策網址、支援網址。
- 車車關卡目前用暫代車形；合體畫面還沒有已核准的設計稿。

## 仍待做

- 依 [聽測表](docs/zhuyin-tts-listening-sheet.md) 做實機人耳聽測；聽完再決定要不要改 `tts_text`。
- 實機確認語音、VoiceOver、減少動態效果、iOS 17，以及 iPad 相容模式的橫向。
- 小螢幕：375×667 模擬器上，合體關一般字級與 `accessibility-large` 已看過題目和三台車不用捲動就完整可見。一階在輔助使用字級下，每日維護量到第 1 題內容高於可視高度，要捲動才看得完。是否調版面還沒定。
- 律師看隱私權政策與未成年人個資。
- 定稿美術：例字與詞彙圖卡、地圖插畫、App 圖示、商店截圖。
- 孩子實機試玩、簽署 archive、TestFlight、App Store 送審。本檔不授權這些步驟。
- 舊 L1–L4 畫面與功能檔的清理。
- 驗證 harness：`snapshot` 還不能指定 `--stage`／`--round`；也還沒有把 App 切到背景再回來的流程。
