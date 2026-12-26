# 本機進度

完成一課會給星星與點點雙手高舉歡呼的慶祝頁。看到完成頁時就寫入進度。進度只存在這台裝置的 UserDefaults，關掉 App 再開仍在。資料不含姓名或年齡。

## Sub-features

- `lesson-stars`：完成頁顯示 1–3 顆星。
- `persist`：看到完成頁後，不論按按鈕或長按 X 離開，重開後課程列表仍顯示完成。
- `reset`：測試用 `-resetProgress` 清掉進度。

## How to get to it (user POV)

- 上完一課，按「完成」看到星星。此時進度已寫入；可按按鈕回列表，或長按 X 回地圖。

## Driving it with control-kideducation

- `record --flow progress-persist`：按完成頁按鈕回列表，留下星星。
- `record --flow celebrate-hold-exit`：完成頁長按 X 回地圖，再進 L1，列表仍顯示完成。

## Gotchas

- 隱私宣告含 `NSPrivacyAccessedAPICategoryUserDefaults` 與 `CA92.1`。
