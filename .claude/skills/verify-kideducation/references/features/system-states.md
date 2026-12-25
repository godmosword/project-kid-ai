# 系統狀態

進背景時會用中性圖示遮住畫面（`KidEducationApp` 的 `PrivacyCover`：米色底＋`character.book.closed.fill` 圖示，沒有任何文字或孩子的內容）。字級、減少動態效果、VoiceOver 仍需後續驗證。

## Sub-features

- `background-cover`：進背景出現遮罩。
- `dynamic-type`：輔助使用字級（needs-flow；`control-kideducation sim text-size` 可以改字級，但還沒有流程走完整課堂）。

## How to get to it (user POV)

- 打開 App 後切到背景。

## Driving it with control-kideducation

- needs-flow：`control-kideducation` 沒有把 App 切到背景的命令，`Flows.swift` 也還沒有背景流程，所以目前自動化到不了這個畫面（2026-12-25 確認）。

## Gotchas

- 遮罩不再使用舊角色圖。
- 回到前景時課堂會自動重念目前這一題（`LessonStore.resume`），完成慶祝頁不重念。
