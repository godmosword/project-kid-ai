# 驗證基準線（模擬器）

更新：2026-12-20。建置、單元測試、工具測試與內容驗證對應 commit `4ab3be7`；23 條 UI 流程對應 commit `af308ed`。Xcode 27.2，模擬器 iPhone 17e／iOS 27.0（專用模擬器 `KidEducation-Verify`）。

這份只記錄**模擬器上跑過、而且有 xcresult 或工具輸出可以對照的結果**，不是送審授權，也不代表可以發布。實機、試玩、法務與商店資料都還沒做（見下面「待補的輸入」）。後續重驗與各階段範圍以[注音版接續開發計畫](../continuation-plan.md)為準，送審資料的缺口以[送審清單](app-store-submission.md)為準。

## 已完成的檢查

| 項目 | 結果 | 說明 |
|---|---|---|
| 建置 | 通過 | 2026-12-20 在 `4ab3be7` 重跑：Debug 測試建置與 Release 模擬器建置都成功 |
| App 單元測試 | 87／87 通過 | 2026-12-20 在 `4ab3be7` 重跑；xcresulttool 確認 0 失敗、0 跳過 |
| verify-kideducation 工具測試 | 106 項通過 | 2026-12-20 重跑 |
| 內容與驗證器 | 通過 | 2026-12-20 重跑：8 個內容檔全部通過，validator fixtures 48 PASS |
| UI 流程 | 23／23 通過 | 2026-12-20 在 `af308ed` 重跑目前 Feature Map 的 23 條流程。用 `control-kideducation drive --flow` 逐條跑，由 CLI 回報 `passed: true`；這次沒有錄證據影片。流程清單見[驗證地圖](../../.claude/skills/verify-kideducation/references/features/README.md)。這只證明模擬器上的真實點擊流程，不證明實機、語音、VoiceOver 或減少動態效果 |
| 動態字級（輔助使用 2） | 2 條通過 | **這次沒有重跑。** 仍是 2026-10-03 的結果：feature id `system-states`、進入點 `dynamic-type`；真實點擊的 `choice-answer` 與 `drag-tap-to-place` 都通過；run `20261003-101740-af48ad0`；跑完字級已改回 default |
| Release build 設定 | 11 項全部通過 | **這次沒有重跑。** 仍是 2026-10-03／`af48ad0` 的結果：沒有 Debug 啟動參數或觀察員選單的字串、沒有任何隱私權限 key、iPhone 直向、8 個內建 JSON 都在、宣告最低 iOS 17.0 |
| Privacy Manifest 申報內容 | 與預期一致 | **這次沒有重跑。** 仍是 2026-10-03 的結果：`PrivacyInfo.xcprivacy` 申報「不追蹤」、「不收集資料」，而且需要說明理由的 API 那一欄是空的。這是**申報內容**的檢查，不等於執行期真的沒有用到這類 API |
| 需要說明理由的 API 符號 | 抽查沒有命中 | **這次沒有重跑。** 仍是 2026-10-03 的結果：用 `nm` 抽查部分直接引用的符號，沒有相符的；這是子集抽查，不是全面掃描 |
| 美術風格預覽 | 9 張 draft，已逐張看過 | **這次沒有重跑。** 仍是 2026-10-03 的結果：三種風格各 3 張，已記 SHA-256；沒有打包進 App。其後風格已選 A；D1 角色與 D3 單元 1 內容圖已進 App。2026-12-20 Michael 確認這些已進 App 的圖商用條款通過。這次基準線沒有重做美術驗收 |
| AX2 證據的視覺檢查 | 通過 | **這次沒有重跑。** 仍是 2026-10-03 的結果：Codex 逐張看過：抽出的 7 格、2 張最終截圖、2 個 GIF 都只有ㄅㄆㄇ冒險島畫面和覆寫過的 status bar。`control-kideducation evidence review --ok` 成功，`images_checked=11`。證據留在本機，沒有發布到 PR |

## 限制

- 全部在模擬器上執行，沒有任何實機結果。
- 這次重跑了建置、App 單元測試、verify-kideducation 工具測試、內容與驗證器，以及 23 條 UI 流程；沒有重跑動態字級、Release build 設定、Privacy Manifest、`nm` 抽查與 AX2 證據檢查。
- 有幾條單獨跑的 UI run 遇到已知的 Xcode 27 收尾卡住：CLI 的處理方式是把卡住的 xcodebuild 停掉，並重開專用模擬器，**不是**重跑同一條流程。那幾條的通過是由 CLI 的 done／failed handshake 和流程斷言證明的，不是由 xcresult 證明。
- 截圖與錄影沒有聲音，所以旁白、語速／音高、「一起說」的實際發聲都沒有被證明。
- `nm` 抽查只是機械比對部分直接引用的符號，**不是**法務審查，也不是完整的隱私稽核。
- 美術：風格已選 A；角色與單元 1 內容圖已進 App；單元 2–4 仍是暫代圖。這次基準線沒有重做美術驗收。2026-12-20 Michael 確認已進 App 的 D1／D3 圖商用條款通過。
- 孩子的試玩報告（舊模板已在 [#29](https://github.com/godmosword/project-kid-education/pull/29) 轉型清場時移除）這次沒有動，也沒有引用其中任何內容。
- 本機這次可用的模擬器 runtime 是 iOS 27.0，不是 iOS 27.2。

## 待補的輸入

全部待辦，沒有一項在這次驗證裡完成：

- 孩子的實機試玩。
- 尚需實機確認的項目：手指拖曳、語音、VoiceOver、減少動態效果。
- iOS 17 runtime 實際執行（目前只宣告最低 17.0，這次只在 iOS 27.0 跑過）。
- 小螢幕（最小到 iPhone SE）與 iPad 相容模式的實機確認。
- 單元 2–4 正式圖、地圖高保真、App 圖示。角色與單元 1 內容圖已進 App，但這次沒有重做美術驗收（舊美術預覽文件已在 [#29](https://github.com/godmosword/project-kid-education/pull/29) 轉型清場時移除）。
- 開發者名稱、聯絡信箱、隱私權政策與支援網址、律師看隱私權政策與未成年人個資。
- 簽署的實機 archive、TestFlight、App Store 送審。

大人的開發機目前已經配對，但 Developer Mode 是關閉的、tunnel 不可用。這只會卡住**本機用 Xcode 裝到實機上執行與測試**；依 Apple 的[說明](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device)，Developer Mode 不影響正常的 TestFlight 安裝。簽署的 archive、TestFlight 與商店資料是因為上面各自的條件還沒滿足而待辦，不是因為 Developer Mode。
