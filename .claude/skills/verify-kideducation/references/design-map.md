# 設計對照（design map）

注音版七個核心畫面的 mid-fi 參考稿仍放在 [`design/midfi/`](../../../../design/midfi/README.md)，但 PR-1 入口已改成車車小遊戲。色票以 [`design/tokens/kideducation.tokens.json`](../../../../design/tokens/kideducation.tokens.json) 為準：底色 `#FFFDF7`、文字與注音 `#2D2A26`。暖橘 `#E86A33` 對比約 3.16:1，只用于很大的星星。

目前狀態：**車車小遊戲尚無已核准 mid-fi**。舊注音 mid-fi 不再對到入口畫面。

| 畫面 | 對到的功能 | 設計稿 | 目前 App 與設計決定的對照／差異 |
|---|---|---|---|
| 聽聲音找車車 | [find-car](./features/find-car.md) | 尚無已核准稿 | 暖米白底、深炭灰字、2–3 張超大卡、大喇叭、點錯「再試一次」、無紅色叉叉、無點點。車車是 SwiftUI 素色車形色塊＋車牌字，不是黏土貼紙。 |
| 兩台車車合體 | [merge-cars](./features/merge-cars.md) | 尚無已核准稿 | 左聲母車（車頭）、右 1–2 台韻母車（車廂），正解與干擾車外觀相同。虛線粗框加手指＝輪到我，實線粗框加箭頭＝已選。回饋換掉題目文字。車形是 SwiftUI 暫代圖。 |
| 完成慶祝 | [progress](./features/progress.md) | 舊 [`07-celebrate.html`](../../../../design/midfi/07-celebrate.html) 已不適用 | 拿掉點點，改本集救護車暫代圖＋「太棒了」＋依答錯次數的星星＋「這一局完成了」。綠底主按鈕是另一個玩法，白底次按鈕是重玩。二階改放合體的車。看到完成頁就寫入進度。按「再玩一次」或長按 X 回到第 1 題並自動唸題目。 |
| 舊地圖／L1–L4 | 舊功能檔 | 舊 mid-fi | 畫面暫留專案，但不再是入口。 |
