# 圖片來源與授權紀錄（Provenance）

每一張存放在 `design/art/` 的風格基準圖、角色設定稿，以及未來進入 `app/KidEducation/Assets.xcassets` 的正式圖，都必須在本檔逐筆登錄來源、完整 prompt、SHA-256、核准人與商用條款狀態。上架 App Store 審核或查驗版權時，以本檔為準。美術規範見 [art-spec.md](art-spec.md)。

---

## 1. 生圖工具商用條款查核紀錄

**2026-10-04 商用條款查核（2026-12-20 Michael 確認通過）。**  
工具：OpenAI 生圖（本 repo 原始紀錄為 `built-in image_gen`／`built-in image_gen via Codex (codex exec)`，未綁定單一子模型名稱）。同一天查核兩份皆自 2026-01-01 生效之合約：[Individual Terms of Use](https://openai.com/policies/row-terms-of-use/) 與 [API／Business Services Agreement](https://openai.com/policies/business-terms/) 第 4.1、4.4 節。無論圖像產自個人端或商業／API 端，兩份條款皆在法律允許範圍內將 Output 權利讓與使用者：

- **(a) 權利範圍**：Output 權利的讓與僅在適用法律允許之範圍內成立，並非著作權登記或獨特性之保證；商業協議除 Services 賠償條款外不另保證不侵權，且該賠償條款不使生成圖像因此自動取得著作權保護。
- **(b) 非獨特性**：Output 可能與其他使用者生成之結果相似或不具獨特性（見個人條款及商業協議第 4.4 節）。
- **(c) 揭露義務**：**不得將生成圖像對外宣稱為人類繪製或手繪**（不得把 Output 表示為 human-generated）。

所有用於兒童教育產品之生成內容仍須持續遵守工具方 Usage Policies 與本專案 [art-spec.md](art-spec.md) 第 2 節生圖紅線。若後續階段改用其他生圖工具（例如 Grok 影像生成）或工具方更新服務條款，須在本節補登查核日期與條款連結後始得將圖片納入 App。

---

## 2. 沿用自轉型前之已取回素材（共 5 張）

以下 5 張圖於 2026-12-25 自 git 歷史（`40d8acd^`）原封取回至 `design/art/`，檔案位元組與原始 `generation-log.json` 之 SHA-256 完全一致。轉型前專屬於 AI 教學主題的角色「猜猜帽」與舊單元內容圖均不取回（僅 `style-a/characters.png` 因作為點點設定稿的原始參考圖而保留樣張，不進 App）。

| 檔案路徑 | 尺寸 | 工具 | 生圖日期 | 參考圖 | 核准與商用條款狀態 |
|---|---|---|---|---|---|
| `design/art/style-a/map.png` | 1086×1448 | `built-in image_gen` | 2026-10-03 | 無 | 2026-10-03 Michael 選定方向 A 風格基準（選風樣張，不進 App） |
| `design/art/style-a/characters.png` | 1536×1024 | `built-in image_gen` | 2026-10-03 | 無 | 2026-10-03 Michael 選定方向 A 風格基準；作為點點設定稿之原始參考圖保留（含已退役舊角色，不進 App） |
| `design/art/style-a/card.png` | 1254×1254 | `built-in image_gen` | 2026-10-03 | 無 | 2026-10-03 Michael 選定方向 A 風格基準（選風樣張，不進 App） |
| `design/art/d1/dian-turnaround.png` | 1774×887 | `built-in image_gen via Codex (codex exec)` | 2026-10-03 | `design/art/style-a/characters.png` | 風格與造型 2026-10-03 Michael 核准、商用條款 2026-12-20 確認通過；注音版沿用 |
| `design/art/d1/dian-expressions.png` | 1536×1024 | `built-in image_gen via Codex (codex exec)` | 2026-10-03 | `design/art/style-a/characters.png` | 風格與造型 2026-10-03 Michael 核准、商用條款 2026-12-20 確認通過；注音版沿用 |

---

## 3. App 執行期衍生素材與新製素材登錄表

### 3.1 App 執行期衍生檔（由已核准設定稿裁切縮放，非另一次生圖）

以下檔案皆以預乘透明度（premultiplied alpha）Lanczos 縮放、四周保留 8 px 透明邊、縮至高 600 px 產出，登入 `ArtResources.runtime`：

| App key | 檔案路徑 | 尺寸 | SHA-256 | 來源母檔 | 接入階段與說明 |
|---|---|---|---|---|---|
| `char_diandian` | `app/KidEducation/Assets.xcassets/char_diandian.imageset/char_diandian.png` | 478×600 | `d09f03348d99f5b882a34d1a0df6181235908b86d92dbb5b80795a2cfdb140d0` | `design/art/d1/dian-turnaround.png` 正面 | 第二階段接入 `SpeechBubble` 旁白夥伴頭像（沿用 `40d8acd^` 既有裁切檔） |
| `char_diandian_cheer` | `app/KidEducation/Assets.xcassets/char_diandian_cheer.imageset/char_diandian_cheer.png` | 592×600 | `401798d291a6f397570c701d0a6db030f4a25fda0cbaa5656ded129f362c4237` | `design/art/d1/dian-expressions.png` 左上歡呼表情 | 第二階段接入 `CelebrationView` 過關慶祝主圖 |

### 3.2 注音版新生成圖片（待第三至第五階段填入）

目前尚無注音版新生成圖片（`app/KidEducation/Art/ArtResources.swift` 的 `Content.migrated` 為空集合）。後續第三至第五階段每核准一張新生成圖，即於下表新增一列並在下方附完整 prompt：

| App／設計稿 key | 檔案路徑 | 尺寸 | SHA-256 | 工具 | 生圖日期 | 參考圖 | Michael 核准 | 商用條款 |
|---|---|---|---|---|---|---|---|---|
| _（尚無新製圖片）_ | — | — | — | — | — | — | — | — |

---

## 4. 已取回素材之 SHA-256 與完整原始 Prompt

以下逐筆照錄原始生成紀錄，供日後比對與一致性參考。

### `style-a/map`

- 檔案：`design/art/style-a/map.png`
- SHA-256：`9ad899cfdcb59893eef4a0b344c9ef88ecad6179f2e5e3ae09faa5a07b07ebe0`
- 尺寸：1086×1448

```text
Use case: illustration-story.
Asset type: KidsAI style evaluation preview, not approved production art.
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Primary request: A vertical treasure-map style island world seen from above, four small round islands connected by a winding path: a yellow island with a question-mark shaped hill and a box, a green island with a small bridge, an orange island with a little detective house, a purple island with a small stage with curtains. Clouds, gentle sea, lots of empty space at the bottom for buttons. Portrait 3:4.
```

### `style-a/characters`

- 檔案：`design/art/style-a/characters.png`
- SHA-256：`77fcbb5e3158b44abea0e20326fcd06570034f78467259a1c43b8a1f80a62f8b`
- 尺寸：1536×1024

```text
Use case: illustration-story.
Asset type: KidsAI style evaluation preview, not approved production art.
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Primary request: Two characters side by side on a plain background: (1) "DianDian", a small round friendly robot buddy in coral color with a heart-shaped light on its chest, big kind eyes, short arms; (2) "Guess Hat", a talking magician's top hat in blue with a pointed tip, a friendly face on the hat band, and a small blank badge on the hat. The two must look clearly different in shape and color. Full body, front view. Do not place any writing on the blank badge.
```

### `style-a/card`

- 檔案：`design/art/style-a/card.png`
- SHA-256：`5bdef3bd2ca6d185f7b42a6186675b6a83542ab7b05cbbe9ee860674187e17c1`
- 尺寸：1254×1254

```text
Use case: illustration-story.
Asset type: KidsAI style evaluation preview, not approved production art.
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Primary request: A single square card illustration of a sunny weather symbol: a smiling sun with a few small clouds, centered, plenty of margin, plain light background. Square 1:1. This is only a style evaluation sample, not the ambiguous-weather learning card in the final app.
```

### `d1/dian-turnaround`

- 檔案：`design/art/d1/dian-turnaround.png`
- SHA-256：`5f0388e98b31512e391df6cc7787f5fee0c4b32b434cdea147930e6814c3b9c8`
- 尺寸：1774×887

```text
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Character turnaround sheet of "DianDian", a small round friendly robot buddy in coral color with a heart-shaped light on its chest, big kind eyes, short arms, same design as the reference image. Front view, side view, back view, consistent proportions, transparent background.
```

### `d1/dian-expressions`

- 檔案：`design/art/d1/dian-expressions.png`
- SHA-256：`20e1b49c8520522a99f88e86f9e516dc42d9b7d443e316f5e498ebd9cefe0f48`
- 尺寸：1536×1024

```text
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Expression sheet of "DianDian" (same design as the reference image), four expressions: happy; curious (head slightly tilted, eyes wide); guiding (one arm reaching out and pointing to the side, as if showing the way); encouraging (both fists up, warm smile). Front view, transparent background.
```
