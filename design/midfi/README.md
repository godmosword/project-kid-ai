# 注音版 mid-fi 參考稿（v1 草稿，七屏 390×844）

給設計審閱與驗證層對照 App 畫面用（[design-map.md](../../.claude/skills/verify-kideducation/references/design-map.md)）。**僅供參考，不打包進 App**（`app/project.yml` 不引用 `design/`）。

- 色票、字級、圓角與最小觸控尺寸（60×60pt）皆對應 [kideducation.tokens.json](../tokens/kideducation.tokens.json) 與 [style-tile](../style-tile/index.html)。
- 可直接用瀏覽器打開 [index.html](index.html) 一次檢視七屏，或單獨打開各畫面 HTML。
- 狀態：**初版草稿（待 Michael 核准）**。核准後若有視覺調整需求，再另開 UI PR 修改 SwiftUI 畫面。

| 檔案 | 畫面 | 對應 SwiftUI 畫面 |
|---|---|---|
| [01-map.html](01-map.html) | 01 地圖首頁 | `MapView` |
| [02-lesson-list.html](02-lesson-list.html) | 02 課程列表 | `LessonListView` |
| [03-symbol-card.html](03-symbol-card.html) | 03 認讀卡 | `SymbolCardView`（含 `LessonView` 外框） |
| [04-listen-pick.html](04-listen-pick.html) | 04 聽音選注音 | `ListenPickView`（答對回饋態） |
| [05-tone-pick.html](05-tone-pick.html) | 05 聲調聽辨 | `ToneView`（五聲調按鈕） |
| [06-spell-drag.html](06-spell-drag.html) | 06 拖曳拼讀 | `DragClassroom`（排序拼讀完成態） |
| [07-celebrate.html](07-celebrate.html) | 07 完成慶祝 | `CelebrationView` |
