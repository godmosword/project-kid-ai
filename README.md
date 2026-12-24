# ㄅㄆㄇ冒險島

給 3–8 歲孩子的 iOS 注音學習 App。依程度分成 L1 符號認讀、L2 聲調與結合韻、L3 拖曳拼讀、L4 聽音闖關。協作規則見 [AGENTS.md](AGENTS.md)。

App 顯示名稱是「ㄅㄆㄇ冒險島」。Xcode 專案名稱是 `KidEducation`，Bundle ID 是 `com.godmosword.kideducation`。

## 在模擬器執行

需要 Xcode 16 以上與 [XcodeGen](https://github.com/yonaskolb/XcodeGen)（`brew install xcodegen`）。

1. `cd app && xcodegen generate`
2. 打開產生的 `app/KidEducation.xcodeproj`（接續上一步可用 `open KidEducation.xcodeproj`）
3. 在 Xcode 上方選一台 iOS 模擬器，按 Run（⌘R）

`.xcodeproj` 由 XcodeGen 產生、不進 git。專案設定只改 `app/project.yml`，改完重跑第 1 步。

## 驗證層（agent 用）

改到孩子或家長看得到的畫面時，agent 照 [verify-kideducation](.claude/skills/verify-kideducation/SKILL.md) 在專用模擬器上真的點過一遍，錄下縮時影片與最終截圖，推到公開的證據 repo [project-kid-education-evidence](https://github.com/godmosword/project-kid-education-evidence)，再放進 PR 描述。每個功能怎麼走、哪些還驗證不到，見 [Feature Map](.claude/skills/verify-kideducation/references/features/README.md)。

## 授權

- **程式碼採 [MIT](LICENSE)：** `app/`、`pipeline/`、`content/schema/`、`.claude/`、`.github/`。
- **保留所有權利，不適用 MIT：** `content/zhuyin/`（教學內容）、`design/`、`docs/`。說明見 [content/LICENSE](content/LICENSE)、[design/LICENSE](design/LICENSE)、[docs/LICENSE](docs/LICENSE)。

## 語音與隱私

發音先用裝置端系統語音（`AVSpeechSynthesizer`，`zh-TW`），之後可切換到 App 內預錄音檔。App 不連網、不錄音、不使用麥克風。學習進度只存在這台裝置，不含姓名或年齡。
