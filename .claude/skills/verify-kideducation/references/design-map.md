# 設計對照（design map）

注音版七個核心畫面的 mid-fi 參考稿放在 [`design/midfi/`](../../../../design/midfi/README.md)（總覽頁：[`design/midfi/index.html`](../../../../design/midfi/index.html)），色票與尺寸以 [`design/tokens/kideducation.tokens.json`](../../../../design/tokens/kideducation.tokens.json) 與 [`design/style-tile/index.html`](../../../../design/style-tile/index.html) 為準。

目前狀態：**注音版 HTML mid-fi v1 初稿（待 Michael 核准）**。

| 畫面 | 對到的功能 | 設計稿 | 目前 App 與 mid-fi 的對照／差異 |
|---|---|---|---|
| 地圖首頁 | [map](./features/map.md)、[zhuyin-map](./features/zhuyin-map.md) | [`01-map.html`](../../../../design/midfi/01-map.html) | 四關卡區左右交錯、鎖定半透明、星星與堂數、下方點點（`char_diandian`）＋`我們來學注音吧` 旁白框一致；尚未加島嶼插畫與路線裝飾 |
| 課程列表 | [unit-flow](./features/unit-flow.md) | [`02-lesson-list.html`](../../../../design/midfi/02-lesson-list.html) | 頂列長按 X、標題、每課白底圓角卡＋三星＋完成勾勾、底部點點＋`選一課開始玩` 一致 |
| 認讀卡 | [unit-flow](./features/unit-flow.md) | [`03-symbol-card.html`](../../../../design/midfi/03-symbol-card.html) | 頂列長按 X＋進度點＋重念喇叭、108pt 注音大字＋例詞、播音時 `speaking` 暖黃底、下方點點＋`點卡片聽一聽` 與 `→ 下一個` 一致；差異：App 停止發音後卡片回復白底 `surface` |
| 聽音選注音 | [listen-pick](./features/listen-pick.md)、[choice-question](./features/choice-question.md) | [`04-listen-pick.html`](../../../../design/midfi/04-listen-pick.html) | 88pt 綠色大喇叭、雙欄選項卡、答對粗框＋點點＋`答對了！`＋底部 `→ 下一個／完成` 一致；差異：App 選中卡的 `speaking` 底色與右上小喇叭只在發音進行中顯示，播畢後保留 4pt 深色粗框 |
| 聲調 | [tone](./features/tone.md) | [`05-tone-pick.html`](../../../../design/midfi/05-tone-pick.html) | 88pt 大喇叭、五聲調卡（`ˉ ˊ ˇ ˋ ˙` 配中文聲調名）與點點回饋旁白一致；差異：iPhone 390pt 寬度下 `adaptive(minimum: 100)` 排成上三下二（與 `05-tone-pick.html` 相同） |
| 拖曳拼讀 | [spell-drag](./features/spell-drag.md)、[drag](./features/drag.md) | [`06-spell-drag.html`](../../../../design/midfi/06-spell-drag.html) | 圓形編號槽 1／2、放入後粗框白卡、下方卡片盤保留干擾卡、點點＋`排好了！` 與 `→ 下一個` 一致 |
| 完成慶祝 | [progress](./features/progress.md)、[review-and-sticker](./features/review-and-sticker.md) | [`07-celebrate.html`](../../../../design/midfi/07-celebrate.html) | 點點雙手高舉歡呼圖（`char_diandian_cheer`）、`太棒了`、三顆大星、課名、`這一課完成了` 與底部 `回地圖`（實際行為回該級課程列表）一致。看到完成頁就寫入進度；長按 X 回地圖也保留完成狀態 |
