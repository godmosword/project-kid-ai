# 生圖 Prompt 模板（注音版）

視覺與紅線規範見 [art-spec.md](art-spec.md)；待配圖項目與視覺線索見 [asset-inventory.md](asset-inventory.md)。  
英文 prompt 在生圖工具中穩定度較高，因此下方模板統一使用英文撰寫、中文說明。每次生圖請將「**固定風格區塊＋固定限制區塊＋單張題目區塊**」完整組合貼入，並在定稿後把實際使用的完整 prompt 與 SHA-256 登錄至 [provenance.md](provenance.md)。

---

## 1. 固定區塊（每次生圖必貼）

**2026-10-03 Michael 已選定方向 A（扁平圓角）**，注音版全面沿用同一套筆觸、圓角外框與色票，不再混用其他畫風。參考基準圖位於 [design/art/README.md](../../design/art/README.md)。

### 1.1 風格區塊（方向 A｜扁平圓角）

```text
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
```

### 1.2 限制區塊（注音版 3–8 歲與無文字紅線）

```text
Constraints: for ages 3-8, friendly and not scary, strictly NO text anywhere in the image (no Bopomofo / Zhuyin symbols, no Chinese characters, no English letters, no numbers, no signs or speech-bubble text), no real people, no realistic children, no brand logos, no existing cartoon characters, no religious symbols, no national flags, no cigarettes or alcohol, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, dark ink outline #2B2B3A.
```

---

## 2. 題目模板（依階段選用）

> 本階段（美術第一階段）僅建立模板與盤點清單，**不實際生圖**；後續各階段開工前先請 Michael 確認題目清單。

### 2.1 吉祥物「點點」表情與動作（第二階段）

生圖時請一併上傳 `design/art/d1/dian-turnaround.png` 與 `design/art/d1/dian-expressions.png` 作為角色一致性參考圖，確保頭頂圓球天線、珊瑚色圓身體與胸前暖黃愛心燈比例一致。

**過關慶祝表情（`d1/dian-celebrating`）**
```text
Character illustration of "DianDian" (exact same character design and proportions as the reference image: a small round friendly coral #F2877A robot buddy with a small yellow antenna bulb on top, round earpieces, big warm dark eyes, short arms, and a glowing yellow heart-shaped light on its chest). Expression: celebrating happily with both short arms raised up cheering, big joyful smile, surrounded by three simple rounded golden stars and tiny confetti dots. Front view, full body, bold clear silhouette, plenty of margin, transparent background. Square 1:1. Do not include any text, letters, or numbers.
```

---

### 2.2 例字與詞彙 1:1 圖卡（第三階段）

每張圖卡在 App 裡會與大號注音／國字並列顯示（`ArtView` 預設 `72pt`），因此構圖必須**單一主角、置中、輪廓粗明、留白充足**，縮小至 `48pt` 仍清楚可辨。生圖時可附上 `design/art/style-a/card.png` 作為線條與上色參考。

**一般具體物品／動植物模板（透明背景）**
```text
A single icon-style illustration of <ENGLISH_SUBJECT_DESCRIPTION> (representing the vocabulary word "<CHINESE_WORD>" for young children). Simple iconic composition: one centered subject, bold clear silhouette, friendly rounded shapes, plenty of margin around the subject, immediately recognizable when scaled down to 48 pt. Transparent background. Square 1:1. Strictly no text, no Zhuyin symbols, no Chinese characters, no letters.
```

- 範例代入（`sym_t`「兔子」→ `img_word_tuzi`）：
  `<ENGLISH_SUBJECT_DESCRIPTION>` = `a cute plump white rabbit with long rounded ears sitting in three-quarter view, gentle smile, holding nothing`
- 範例代入（`cmp_ua`「青蛙」→ `img_word_qingwa`）：
  `<ENGLISH_SUBJECT_DESCRIPTION>` = `a friendly round green frog sitting on a simple flat lily pad, big round eyes, gentle smile`

**家庭稱謂簡化圖示偶模板（不畫真人與真實兒童）**
```text
A single friendly stylized character-doll icon representing "<FAMILY_ROLE_IN_ENGLISH>", drawn as a simple rounded storybook peg-doll figure with minimal dot-and-smile facial features (clearly stylized illustration, NOT a realistic person or photo, NO children). <DISTINCTIVE_VISUAL_CUE>. Simple iconic composition: centered bust or full-figure icon, bold clear silhouette, warm palette, plenty of margin, readable at 48 pt. Transparent background. Square 1:1. Strictly no text or letters on clothing or background.
```

---

### 2.3 冒險島地圖四座島嶼插圖（第四階段）

對應 `MapView` 四個等級關卡（L1–L4），每座島各自獨立輸出為透明背景插圖，由 SwiftUI 排版與疊加標題、鎖頭及星星列。生圖時可附上 `design/art/style-a/map.png` 作為島嶼海岸線、樹木與雲朵筆觸參考。

1. **L1 符號認讀島（黃島 `#F5B82E` → `img_island_lvl1`）**
```text
A single small floating treasure island seen from a cozy elevated three-quarter view, themed around golden yellow (#F5B82E) sandy hills and warm green bushes, featuring a friendly wooden storybook stand (blank pages with NO text or letters) and a small treasure chest on a winding sandy path, surrounded by a soft turquoise water rim. Transparent background, bold clean silhouette, plenty of margin. Square 1:1.
```

2. **L2 聲調結合島（綠島 `#3BAA6E` → `img_island_lvl2`）**
```text
A single small floating island seen from a cozy elevated three-quarter view, themed around lush green (#3BAA6E) rolling hills that gently rise, dip, and curve like playful musical waves, with a small wooden bridge over a tiny waterfall and rounded trees, surrounded by a soft turquoise water rim. No musical notation symbols or text. Transparent background, bold clean silhouette, plenty of margin. Square 1:1.
```

3. **L3 拼讀練習島（橘島 `#F08A3C` → `img_island_lvl3`）**
```text
A single small floating island seen from a cozy elevated three-quarter view, themed around warm autumn orange (#F08A3C) trees and sandy paths, featuring three colorful blank wooden toy blocks (strictly blank faces with NO letters, NO numbers, NO symbols) neatly stacked by a cozy little workshop cottage, surrounded by a soft turquoise water rim. Transparent background, bold clean silhouette, plenty of margin. Square 1:1.
```

4. **L4 聽音闖關島（紫島 `#A98BF0` → `img_island_lvl4`）**
```text
A single small floating island seen from a cozy elevated three-quarter view, themed around cheerful lavender purple (#A98BF0) trees and golden accents, featuring a festive little wooden stage with purple curtains and a blank pennant flag at the summit (strictly NO text or letters), surrounded by a soft turquoise water rim. Transparent background, bold clean silhouette, plenty of margin. Square 1:1.
```
