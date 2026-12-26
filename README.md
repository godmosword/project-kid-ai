# ㄅㄆㄇ冒險島

給 3–8 歲孩子的 iOS 注音學習 App。打開 App 會直接進入 ep-6〈安安救護車〉的一階「聽聲音找車車」；第 1 題點車之前，或一階完成頁，可以按「玩合體」進入二階「兩台車車合體」。舊的 L1–L4 地圖與課堂畫面還留在程式裡，目前沒有入口。協作規則見 [AGENTS.md](AGENTS.md)，目前待辦見 [TODOS.md](TODOS.md)。

App 顯示名稱是「ㄅㄆㄇ冒險島」。Xcode 專案、Target、Scheme 與 Swift Module 名稱是 `KidEducation`，Bundle ID 是 `com.godmosword.kideducation`。最低系統是 iOS 17，首版只做 iPhone。

## 在模擬器執行

需要 Xcode 16 以上與 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 2.49.1（`brew install xcodegen`）。CI 也固定用 2.49.1。

1. `cd app && xcodegen generate`
2. 打開產生的 `app/KidEducation.xcodeproj`（接續上一步可用 `open KidEducation.xcodeproj`）
3. 在 Xcode 上方選一台 iOS 模擬器，按 Run（⌘R）

`.xcodeproj` 由 XcodeGen 產生、不進 git。專案設定只改 `app/project.yml`，改完重跑第 1 步。

## 目錄

- `app/` — SwiftUI 客戶端
- `content/` — 課程 JSON 與 JSON Schema，內容的唯一真實版本。說明見 [content/README.md](content/README.md)
- `pipeline/` — 離線內容驗證（Python）
- `design/` — 設計 token 與風格參考，不打包進 App
- `docs/` — 決策紀錄與發布資料。接續範圍見 [docs/continuation-plan.md](docs/continuation-plan.md)

## 內容驗證

```
python3 -m venv pipeline/.venv
pipeline/.venv/bin/pip install -r pipeline/requirements.txt
pipeline/.venv/bin/python pipeline/validate_content.py
pipeline/.venv/bin/python pipeline/validate_content.py --fixtures
```

## 驗證層（agent 用）

改到孩子或家長看得到的畫面時，agent 照 [verify-kideducation](.claude/skills/verify-kideducation/SKILL.md) 在專用模擬器上真的點過一遍，錄下縮時影片與最終截圖，推到公開的證據 repo [project-kid-education-evidence](https://github.com/godmosword/project-kid-education-evidence)，再放進 PR 描述。每個功能怎麼走、哪些還驗證不到，見 [Feature Map](.claude/skills/verify-kideducation/references/features/README.md)。

## 授權

- **程式碼採 [MIT](LICENSE)：** `app/`、`pipeline/`、`content/schema/`、`.claude/`、`.github/`。
- **保留所有權利，不適用 MIT：** `content/zhuyin/` 與 `content/episodes/`（教學內容）、`design/`、`docs/`。說明見 [content/LICENSE](content/LICENSE)、[design/LICENSE](design/LICENSE)、[docs/LICENSE](docs/LICENSE)。

根目錄 [LICENSE](LICENSE) 是 MIT 全文。GitHub 會依這個檔辨識成 MIT；教學內容、設計稿與文件仍以各資料夾的 LICENSE 為準。

## 語音與隱私

發音先用裝置端系統語音（`AVSpeechSynthesizer`，`zh-TW`），之後可切換到 App 內預錄音檔。App 不連網、不錄音、不使用麥克風。學習進度只存在這台裝置，不含姓名或年齡。
