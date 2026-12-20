# 圖片來源紀錄

每一張進入定稿的圖都記一列。上架審核或被問版權時，用這張表說明圖是怎麼來的。規則見 [art-spec.md](art-spec.md)。

**2026-10-04 商用條款查核。** 工具：OpenAI 生圖（本 repo 記為 Codex 內建 image_gen，沒有寫特定模型）。覆蓋 D1 角色圖與 D3 單元 1 內容圖。同一天查過兩份、皆自 2026-01-01 生效的合約：[Individual Terms of Use](https://openai.com/policies/row-terms-of-use/) 與 [API／business Services Agreement](https://openai.com/policies/business-terms/) 第 4.1、4.4 節。圖來自消費者 ChatGPT 或 API 會決定適用哪一份；兩份都把 Output 的權利讓與使用者，不因此分叉卡住。

- (a) Output 權利的讓與只在法律允許的範圍內，不是著作權或獨特性的保證。商業協議除 Services 賠償外不保證不侵權；該賠償並不使圖片因此受著作權保護。
- (b) Output 可能不獨特（個人條款；商業協議第 4.4 節）。
- (c) 不得把這些圖說成人類繪製或手繪（不得把 Output 表示為人類生成）。

兒童內容仍須遵守 OpenAI Usage Policies。

**2026-12-20 補登。** 下列各列只抄 [generation-log.json](../../design/art/generation-log.json) 裡可核對的欄位。`approved: true` 只代表 Michael 做過造型／畫面核准。同日 Michael 確認已進 App 的 D1／D3 圖商用條款通過。

| 檔名（key） | 工具 | 日期 | 風格方向 | 參考圖 | Michael 核准 | 商用條款 |
|---|---|---|---|---|---|---|
| `d1/dian-turnaround` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/characters.png` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d1/dian-expressions` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/characters.png` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d1/hat-turnaround` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/characters.png` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d1/hat-expressions` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/characters.png` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_box_peek_cat_ear` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_box_reveal_cat` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_slot_weather` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_slot_breakfast` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_slot_animal` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_card_toy` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_box_reveal_car` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_box_reveal_banana` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_card_family` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_hint_bed` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_hint_bag` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_hint_bath` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/style-a/` | Michael 2026-10-03 | 2026-12-20 確認通過 |
| `d3/img_sticker_can_guess` | built-in image_gen via Codex (codex exec) | 2026-10-03 | A 扁平圓角 | `design/art/d1/hat-turnaround.png` | Michael 2026-10-03 | 2026-12-20 確認通過 |

App 執行期衍生檔（不是另一次生圖）：

| App key | 來源 | 說明 |
|---|---|---|
| `char_diandian` | `d1/dian-turnaround` 正面裁切 | P2 接入；見 [design/art/README.md](../../design/art/README.md) |
| `char_guesshat` | `d1/hat-turnaround` 正面裁切 | P2 接入；帽上「AI」由 App 疊字 |
| 單元 1 的 13 個 `img_*` | 對應 `d3/<key>` 縮圖 | P4 接入；`img_card_ai` 不另生圖，由猜猜帽渲染 |

完整 prompt 以 generation-log.json 為準，下面逐張照抄，避免表格被長文撐破。

## `d1/dian-turnaround`

- 檔案：`design/art/d1/dian-turnaround.png`
- SHA-256：`5f0388e98b31512e391df6cc7787f5fee0c4b32b434cdea147930e6814c3b9c8`
- 尺寸：1774×887

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Character turnaround sheet of "DianDian", a small round friendly robot buddy in coral color with a heart-shaped light on its chest, big kind eyes, short arms, same design as the reference image. Front view, side view, back view, consistent proportions, transparent background.
```

## `d1/dian-expressions`

- 檔案：`design/art/d1/dian-expressions.png`
- SHA-256：`20e1b49c8520522a99f88e86f9e516dc42d9b7d443e316f5e498ebd9cefe0f48`
- 尺寸：1536×1024

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Expression sheet of "DianDian" (same design as the reference image), four expressions: happy; curious (head slightly tilted, eyes wide); guiding (one arm reaching out and pointing to the side, as if showing the way); encouraging (both fists up, warm smile). Front view, transparent background.
```

## `d1/hat-turnaround`

- 檔案：`design/art/d1/hat-turnaround.png`
- SHA-256：`0dc0d61da8012a18dd8c1ea9570f1fa05bc6a45773176eb372f27ad993298ba9`
- 尺寸：2172×724

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Character turnaround sheet of "Guess Hat", a talking magician's hat in blue with a pointed tip, a friendly face on the hat band, and a small blank badge on the hat, same design as the reference image. Front view, side view, back view, consistent proportions, transparent background. Do not place any writing on the blank badge.
```

## `d1/hat-expressions`

- 檔案：`design/art/d1/hat-expressions.png`
- SHA-256：`6c9cad1bff7d12670308e997664b0aa7af7645649332aa1c003142f99e39b293`
- 尺寸：1536×1024

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
Expression sheet of "Guess Hat" (same design as the reference image), five expressions: guessing (eyes looking up, a small question mark above the hat tip); unsure (hat tilted, small shrug, wavy mouth); happy; thanking (a small polite bow); caught being wrong (shy embarrassed smile, a little sweat drop, not sad). Front view, transparent background. Do not place any writing on the blank badge.
```

## `d3/img_box_peek_cat_ear`

- 檔案：`design/art/d3/img_box_peek_cat_ear.png`
- SHA-256：`f0217b5b65c9bcaa257830f3cb00be844eb2956a9b7cc1d423072699da5fbfed`
- 尺寸：1448×1086

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A closed cardboard box seen from the front with only ONE pointed furry orange-tabby ear peeking out of a small gap at the top. Nothing else of the animal is visible: no face, no eyes, no tail, no paws. The ear must be clearly pointed and easy to see. Plain cream #FFF8EC background. Landscape 4:3.
```

## `d3/img_box_reveal_cat`

- 檔案：`design/art/d3/img_box_reveal_cat.png`
- SHA-256：`c3812f531381d75dbac7ade0e3f8a4c59e33c5d9f1a154a1be6529e00024504f`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A cute orange tabby cat sitting, front view; its pointed ears have the same orange tabby fur and shape as an ear peeking out of a box. Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_slot_weather`

- 檔案：`design/art/d3/img_slot_weather.png`
- SHA-256：`043642de4670f3b746e70b039d5fa8b856b58a914473aed9a6526b7b71eff682`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A weather card where the weather is ambiguous: a sun half hidden behind a big grey-white cloud, part of the sky clear and part cloudy, no rain drops and no full sunshine, so you cannot tell whether it will be sunny today. Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_slot_breakfast`

- 檔案：`design/art/d3/img_slot_breakfast.png`
- SHA-256：`e20ecbb1d7da21327b1eb13c3d432f0fb2462ac5287a632ae8e3121db256c30f`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A tight close-up crop that fills the whole square like a zoomed-in photo: a light wooden table top, with the rim of a round white plate entering from one corner and a small piece of food on it whose kind you cannot tell (only a rounded edge is visible). Do not show recognizable bread, toast, a milk glass or milk. No transparent background: the table fills the square. Square 1:1.
```

## `d3/img_slot_animal`

- 檔案：`design/art/d3/img_slot_animal.png`
- SHA-256：`088fae82d6dc71a945b0182c71f05aedda04c9d4d70487346f2428d36b89705e`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A strongly blurred dark silhouette of a small four-legged animal standing sideways, seen through frosted glass: medium pointed ears, a medium-length tail, no clear details. The shape must be ambiguous and could equally be a cat, a small dog or a fox; do not give it a big bushy fox tail. Soft heavy blur on the whole silhouette, light cream background filling the square. Square 1:1.
```

## `d3/img_card_toy`

- 檔案：`design/art/d3/img_card_toy.png`
- SHA-256：`ffdd2770fac8760ac28cb5fc707a7e83041bfc2916f01ffc558fbc007e103806`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
An electronic toy: a small boxy toy gadget with a speaker grille, a few round buttons and a small light, with little sound-wave lines showing it beeps. It must NOT look like a robot or a character: no face, no eyes, no arms or legs. Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_box_reveal_car`

- 檔案：`design/art/d3/img_box_reveal_car.png`
- SHA-256：`4456ea9060504f801b2e190f85066c292cc61df504792b88720f234dfb1d18f4`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A small green toy car, side view, rounded and friendly, no face. Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_box_reveal_banana`

- 檔案：`design/art/d3/img_box_reveal_banana.png`
- SHA-256：`a1de08ea0978f12188fddf508cb38863793241460a323404b8511be3e351abd8`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A single yellow banana. Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_card_family`

- 檔案：`design/art/d3/img_card_family.png`
- SHA-256：`1ec228ac38bf3750adb2d78a57613726ca6769b8e1c0637292a71f4a4b2ac07c`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A family icon made of two adult figures (a parent pair) standing close together and holding hands, simple rounded stylized shapes with no detailed faces, not realistic people, warm colors. No children. Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_hint_bed`

- 檔案：`design/art/d3/img_hint_bed.png`
- SHA-256：`51317a7abb9e960c774e7a046c4c7115927a86ac2bfd83a0deab5b256ed018f4`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A bed with a pillow and a blanket, front three-quarter view, no people. Same framing as a set of hint cards (bed, school bag, bathroom). Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_hint_bag`

- 檔案：`design/art/d3/img_hint_bag.png`
- SHA-256：`f6ef42fbe5792452fbe309ab6ba1eb2c34392ef721eb129bdc5433afa3a6b159`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A school backpack, front view, no people. Same framing as a set of hint cards (bed, school bag, bathroom). Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_hint_bath`

- 檔案：`design/art/d3/img_hint_bath.png`
- SHA-256：`fcdb7b7fbc51c66b1ed79fd43dbf89df51252833ae3f4070606c10be8e8c8f7b`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A bathroom shown by a bathtub with a little rubber duck and a towel, no people. Same framing as a set of hint cards (bed, school bag, bathroom). Simple iconic composition: one centered subject, bold clear silhouette, plenty of margin, readable when shown as small as 48 pt. Transparent background. Square 1:1.
```

## `d3/img_sticker_can_guess`

- 檔案：`design/art/d3/img_sticker_can_guess.png`
- SHA-256：`e687d80ff0d04dfdafd2d56108acbbb83e1276e6c8111656450ba521bf043f72`
- 尺寸：1254×1254

```
Style: flat vector illustration for a children's learning app, soft rounded shapes, thick friendly outlines, bright but gentle colors, simple shading, clean shapes, playful and calm, no gradients noise.
Constraints: for ages 5-8, friendly and not scary, no text or letters anywhere in the image, no real people, no children, no brand logos, no existing cartoon characters, no religious symbols, no flags, no weapons, no injuries. Color palette: cream #FFF8EC background, yellow #F5B82E, green #3BAA6E, orange #F08A3C, purple #A98BF0, coral #F2877A, blue #1E6FC2.
A reward sticker featuring the Guess Hat character from the reference image (a blue pointed wizard hat with yellow stars, a yellow band, a blank round badge, a friendly face, white gloves) smiling inside a round yellow badge, with a small question mark and sparkles near the hat tip. Thick white die-cut outline around the whole sticker. No text, nothing written on the blank badge. Transparent background. Square 1:1.
```
