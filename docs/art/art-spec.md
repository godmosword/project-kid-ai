# 美術規格書 v2（注音版）

更新：2026-12-25。  
對象：負責以 Codex／Grok 生圖與審核定案的 Michael，以及負責將定稿素材接入 App 的工程（Claude Code）。

生圖用的 prompt 模板見 [generation-prompts.md](generation-prompts.md)；既有核准圖與後續每張定稿圖的來源與商用查核見 [provenance.md](provenance.md)；注音課程候選配圖盤點與換詞建議見 [asset-inventory.md](asset-inventory.md)。

---

## 1. 製作方式與分階段順序

- **生圖與審核流程**：沿用 2026-10-03 已核准的**方向 A（扁平圓角）**，由 Codex／Grok 依統一 prompt 模板生圖，經 Michael 逐批挑選與核准後，才由工程轉入 `app/KidEducation/Assets.xcassets` 並登記至 `ArtResources.swift`。
- **分階段順序（每一步各開一個獨立草稿 PR，不跳步）**：
  1. **第一階段（本版）**：重建注音版美術規格、prompt 模板、來源紀錄與候選配圖清單，並從 git 歷史取回風格 A 樣張與「點點」設定稿參考圖（不生新圖、不改 App）。
  2. **第二階段（吉祥物點點注音版）**：確認點點在注音版的吉祥物定位，補齊「慶祝」表情（或沿用既有 4 種表情裁切），轉入 Asset Catalog 供地圖、課堂鼓勵與過關慶祝使用。
  3. **第三階段（例字與詞彙圖卡）**：先由 Michael 定案 [asset-inventory.md](asset-inventory.md) 中標註「建議換詞／抽象詞」的項目，再分批生圖（優先做 L4 聽音選詞與配對題用到的詞彙，其次做 L1 37 符號與 L2 結合韻具象例字），在課程 JSON 補上選填 `image` 欄位並接入 `ArtView`。
  4. **第四階段（地圖四座島插畫）**：繪製 L1 符號認讀島、L2 聲調結合島、L3 拼讀練習島、L4 聽音闖關島的正式插畫，取代目前 `MapView` 的 SF Symbols 暫代圖示。
  5. **第五階段（App Icon 與慶祝小圖）**：製作 1024×1024 App Icon（無透明度、無文字）與過關星星／貼紙等小型 UI 插圖。
- **來源可追溯要求**：每一張進入 `design/art/` 定稿或 `Assets.xcassets` 的圖，都必須在 [provenance.md](provenance.md) 記錄工具、日期、完整 prompt、參考圖、SHA-256、造型核准日與商用條款查核狀態，供 App Store 上架審核與版權查驗使用。

---

## 2. 生圖紅線（硬規則）

1. **禁止真人與兒童影像**：不得使用或模仿真實兒童、真人的照片或長相；不得上傳任何兒童照片作為參考圖。課程中遇到「爸爸、媽媽、哥哥、阿姨」等家庭稱謂時，一律以**簡化圓潤圖示偶（stylized simple rounded figures，無寫實五官、不畫真人小孩）**或經 Michael 核准的友善動物角色呈現。
2. **圖內絕對禁止任何文字與符號**：**圖裡不得出現任何注音符號（ㄅㄆㄇ）、國字、英文字母、數字或標點**（連招牌、書本封面、衣服花紋、狀聲詞氣泡都必須空白）。所有注音與國字一律由 SwiftUI 在執行期疊加，才能確保字形正確、支援 Dynamic Type 放大並讓 VoiceOver 正確朗讀。
3. **原創性**：不得模仿既有卡通角色、繪本人物、品牌吉祥物或商標；prompt 內不得寫入任何現有作品、工作室或畫家名稱。
4. **3–8 歲兒童友善**：不嚇人、不焦慮——禁止尖牙、流血、黑暗恐怖、受傷、哭泣特寫、生氣謾罵表情或任何武器。遇到蟲類（如「蜘蛛」）或帶刺動物（如「刺蝟」）必須畫成圓潤微笑的卡通造型。
5. **中立與合規**：不帶宗教符號、國旗、政治標誌、菸酒或特定品牌商品（例如舊例詞「香煙」列為不適齡待換項目，不得生圖）。
6. **商用授權前置確認**：每次使用生圖工具前，須確認該工具當下有效的使用條款允許商業使用與 App Store 發行；不得對外宣稱 AI 生成圖像為人類手繪（見 [provenance.md](provenance.md) 條款摘錄）。
7. **教學線索優先**：標註「需核准」的圖卡會影響孩子對詞彙或題意的理解，定稿前須由 Michael 確認「3–8 歲孩子不看字也能一眼認出圖在畫什麼」，且不靠單一顏色區分答案。

---

## 3. 吉祥物角色：點點（DianDian）

注音版只保留**點點**一位吉祥物作為孩子的冒險島學習夥伴；轉型前的 AI 教學角色「猜猜帽」已退役，不再使用。

| 項目 | 規格 |
|---|---|
| 角色名稱 | 點點（DianDian） |
| 角色定位 | ㄅㄆㄇ冒險島的溫暖小機器人學伴，陪伴孩子認符號、聽聲調、拼注音、領星星（注音版無 AI 對比情境，純粹作為友善引導與鼓勵夥伴；角色個性文案待 Michael 在 PR 中最終確認） |
| 外觀特徵 | 圓滾滾的珊瑚色小機器人，頭頂有一顆圓球小天線、兩側圓耳罩，胸前有一顆發亮的黃色愛心燈，大眼睛、短手臂，整體全為圓角軟線條 |
| 主色 | `color.diandian` 珊瑚色 `#F2877A`（搭配奶油米白臉部與暖黃愛心燈） |
| 既有已核准設定稿 | `design/art/d1/dian-turnaround.png`（正、側、背三視圖）與 `design/art/d1/dian-expressions.png`（開心、好奇、指引、鼓勵 4 種表情），皆為透明背景，2026-10-03 核准造型、2026-12-20 確認商用條款 |
| 注音版表情組 | 1. **開心（happy）**：日常招呼與答對回饋<br>2. **好奇（curious）**：歪頭張大眼，引導聽音選卡<br>3. **指引（guiding）**：伸手指向注音卡或拖曳槽位<br>4. **鼓勵（encouraging）**：雙拳加油，用於「再試一次」溫柔打氣（不責備、不難過）<br>5. **慶祝（celebrating，第二階段待補）**：雙手高舉歡呼配小星星（無文字），用於單元完成頁 `CelebrationView` |

---

## 4. 視覺規格（Design Tokens 與 SwiftUI 共用）

單一真實來源為 [design/tokens/kideducation.tokens.json](../../design/tokens/kideducation.tokens.json) 與 `app/KidEducation/UI/Theme.swift`；改動任何色碼、字級或圓角時兩邊必須同步修改並重算 WCAG 對比。瀏覽器預覽見 [design/style-tile/index.html](../../design/style-tile/index.html) 與 [design/midfi/index.html](../../design/midfi/index.html)。

### 4.1 色彩與對比

| Token 名稱 | 色碼 | 注音版用途 | 文字對比（已驗算） |
|---|---|---|---|
| `color.bg` | `#FFF8EC` | 兒童畫面底色（奶油色） | — |
| `color.surface` | `#FFFFFF` | 卡片底色 | — |
| `color.ink` | `#2B2B3A` | 主要文字與注音符號 | `bg` 上 13.2:1 |
| `color.ink-secondary` | `#5C5C7A` | 次要說明文字、進度文字 | `bg` 上 6.1:1 |
| `color.island.recognize` | `#F5B82E` 黃 | **L1 符號認讀島**（`lvl1_symbols`）主色 | 配 `ink` 7.8:1 |
| `color.island.prompt` | `#3BAA6E` 綠 | **L2 聲調結合島**（`lvl2_tones`）主色 | 配 `ink` 4.7:1 |
| `color.island.verify` | `#F08A3C` 橘 | **L3 拼讀練習島**（`lvl3_spelling`）主色 | 配 `ink` 5.6:1 |
| `color.island.create` | `#A98BF0` 紫 | **L4 聽音闖關島**（`lvl4_mixed`）主色 | 配 `ink` 5.1:1 |
| `color.action` | `#1A7A4B` 深綠 | 主要行動鈕（出發、下一題、完成） | 配白字 5.3:1 |
| `color.neutral-retry` | `#E9E4DA` 暖灰 | 「再聽一次／再試一次」與未遷移圖卡暫代底色（不用紅色） | 配 `ink` ≥ 10:1 |
| `color.card-stroke` | `#8C8475` | 卡片與按鈕 2pt 邊框 | `surface` 上 3.7:1、`bg` 上 3.5:1（非文字 ≥ 3:1） |
| `color.speaking` | `#FFE9A8` | 正在播音的卡片底色（必搭聲波圖示） | 配 `ink` 11.6:1 |
| `color.diandian` | `#F2877A` 珊瑚 | 吉祥物點點主色 | 配 `ink` 5.7:1 |
| `color.parent` | `#3D4A5C` 石板灰 | 家長設定／離場相關介面（與兒童頁區隔） | 配白字 9.0:1 |

> **Token 命名落差紀錄（本階段不改 JSON key，待另案決定）：**
> `design/tokens/kideducation.tokens.json` 內的四島 key 仍沿用轉型前命名（`recognize`／`prompt`／`verify`／`create`）以及保留舊 `color.ai`（`#1E6FC2`）。在 SwiftUI `Theme.islands` 中已按陣列順序對應注音版四島：
> - `island.recognize`（`#F5B82E`）→ **L1 符號認讀**（暫代圖示 `book.fill`）
> - `island.prompt`（`#3BAA6E`）→ **L2 聲調結合**（暫代圖示 `waveform`）
> - `island.verify`（`#F08A3C`）→ **L3 拼讀練習**（暫代圖示 `square.grid.3x3.fill`）
> - `island.create`（`#A98BF0`）→ **L4 聽音闖關**（暫代圖示 `flag.checkered`）

- **無障礙色彩原則**：所有文字對比 ≥ 4.5:1、非文字元件邊框 ≥ 3:1。**顏色永遠不能是唯一線索**——播音中除了 `#FFE9A8` 底色還要有喇叭聲波圖示；選中／完成除了底色還要有粗框或勾選圖示；答錯不變紅、不打紅叉，一律用中性暖灰與溫和提示重試。

### 4.2 字型與字級

- 注音符號使用支援台灣注音字形的蘋方繁體（`PingFangTC-Semibold`，見 `Theme.zhuyinFont`），一般介面文字使用系統字型並支援 Dynamic Type（上限至輔助使用字級 `ax2`）。
- 兒童畫面：大號注音主角字 ≥ 40pt（符號卡內可達 64–88pt）、題目 `34pt` 以上、選項 `22pt` 以上、最小字 `17pt`；每行不超過 12 個中文字。

### 4.3 觸控尺寸與版面

- 兒童可點擊目標最小 **60 × 60 pt**（高於 Apple 44pt 下限，配合 3–8 歲手指精細度）；選項卡最小 **140 × 140 pt**；拖曳注音卡基準 **96 pt**（`Theme.zhuyinCard`）。
- 間距採用 `8pt` 倍數格線；卡片圓角 `20pt`、主要膠囊鈕圓角 `28pt`。
- 一屏專注一件事，主要行動鈕放在畫面下方拇指易達區；離場採長按 2 秒返回地圖（`HoldToExitButton`），防止誤觸。

### 4.4 動態效果

- 只用 SwiftUI 原生動畫（不加第三方套件）；進出場 `≤ 400ms`；系統開啟「減少動態效果（Reduce Motion）」時改為單純淡入淡出。
- 過關慶祝動畫 `≤ 800ms`，嚴禁每秒超過 3 次的閃爍。

---

## 5. 圖檔規格與命名規則

| 素材類型 | 比例 | 生圖母檔尺寸 | App 轉檔尺寸（`@2x`/`@3x` 單張通用） | 背景要求 | 命名前綴範例 |
|---|---|---|---|---|---|
| 吉祥物角色（點點） | 直向／橫向設定表 | 最長邊 ≥ 1536 px | 裁切後高 `600 px`（四周留 8px 透明邊） | 透明 PNG | `char_diandian`、`char_diandian_celebrate` |
| 例字與詞彙圖卡 | 1:1 | `1024 × 1024`（或 `1254 × 1254`） | `600 × 600 px` | 透明背景優先；場景型單色底由 `ArtView` 自動裁 12pt 圓角 | `img_word_baba`、`img_word_tuzi` |
| 地圖島嶼插圖 | 1:1 或 4:3 | 最長邊 ≥ 1024 px | 寬 `600 px` | 透明 PNG（方便放在奶油底色地圖上） | `img_island_lvl1`～`img_island_lvl4` |
| 慶祝／星星／貼紙 | 1:1 | `1024 × 1024` | `400 × 400 px` | 透明 PNG（貼紙可含白色描邊） | `img_ui_celebrate_star` |
| App Icon | 1:1 | `1024 × 1024` | `1024 × 1024 px` | **不透明滿版**（不可含 alpha 透明通道、不可含文字） | `AppIcon` |

- **透明邊處理**：含透明背景的 PNG 在縮放進 `app/KidEducation/Assets.xcassets` 前，須先做預乘透明度（premultiplied alpha）處理，避免深色或淺色底合成時出現灰黑髒邊。
- **目錄分工**：
  - `design/art/`：存放生圖母檔、設定稿與風格樣張，**不打包進 App**，受 `design/LICENSE` 保護（非 MIT）。
  - `app/KidEducation/Assets.xcassets`：只放經 Michael 核准造型且確認商用條款後的壓縮正式圖；key 必須與 `ArtResources.swift` 及課程 JSON 完全一致（由 `AssetCatalogTests` 自動把關）。

---

## 6. 單張定稿檢查表

每張圖在放進 `design/art/` 定稿或轉入 `Assets.xcassets` 前，逐項核對：

- [ ] 視覺風格符合方向 A（扁平圓角、粗柔深色外框、溫和飽和度、無雜訊漸層）
- [ ] **圖內完全沒有任何注音符號、國字、英數或符號文字**
- [ ] 無真人、無真實兒童、無品牌商標、無既有卡通角色影子、無國旗或宗教符號
- [ ] 3–8 歲友善不嚇人，且縮小至 `48pt`／`72pt`（`ArtView` 預設尺寸）時輪廓依然一眼可辨
- [ ] 通過 [asset-inventory.md](asset-inventory.md) 對應項目的「視覺線索」要求（標需核准者已經 Michael 確認）
- [ ] 不只靠顏色傳達意義
- [ ] 比例、尺寸、透明背景與檔名符合第 5 節規範
- [ ] 已完整登錄至 [provenance.md](provenance.md)（含 SHA-256、工具、日期、完整 prompt 與商用條款狀態）
