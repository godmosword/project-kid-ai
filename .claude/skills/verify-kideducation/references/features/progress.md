# 本機進度

完成一局找車車或車車合體會給星星與完成頁。兩階分開記（`ep_06.find_car`、`ep_06.merge_cars`）。看到完成頁時就寫入進度。進度只存在這台裝置的 UserDefaults，關掉 App 再開仍在。資料不含姓名或年齡。

## Sub-features

- `stage-stars`：完成頁顯示 1–3 顆星。
- `persist`：看到完成頁後，不論按「再玩一次」或長按 X 離開，這局都已記為完成。
- `reset`：測試用 `-resetProgress` 清掉進度。

## How to get to it (user POV)

- 玩完 ep-6 一階 4 題，看到完成頁。此時進度已寫入；可按「再玩一次」，或長按 X 回到找車車。

## Driving it with control-kideducation

- `record --flow find-car-complete-hold-exit`：打完一局、完成頁長按 X，回到找車車。
- `record --flow merge-cars-complete-hold-exit`：二階同樣的路徑。

## Gotchas

- 隱私宣告含 `NSPrivacyAccessedAPICategoryUserDefaults` 與 `CA92.1`。
- 還沒到完成頁就長按離開，這局不算完成。
- 完成頁的按鈕出現 0.8 秒後才生效，避免連點跳過星星。
