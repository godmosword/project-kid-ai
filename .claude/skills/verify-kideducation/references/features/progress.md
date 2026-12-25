# 本機進度

完成一課會給星星與點點雙手高舉歡呼的慶祝頁。進度只存在這台裝置的 UserDefaults，關掉 App 再開仍在。資料不含姓名或年齡。

## Sub-features

- `lesson-stars`：完成頁顯示 1–3 顆星。
- `persist`：重開後課程列表仍顯示完成。
- `reset`：測試用 `-resetProgress` 清掉進度。

## How to get to it (user POV)

- 上完一課，按「完成」看到星星，再回列表。

## Driving it with control-kideducation

- `record --flow progress-persist`。

## Gotchas

- 隱私宣告含 `NSPrivacyAccessedAPICategoryUserDefaults` 與 `CA92.1`。
