# 聲調

> PR-1 起入口已改成車車流程。本檔描述的舊 L2 聲調活動孩子走不到（verified-unreachable）：`RootView` 不再建立 `LessonView`，也沒有地圖可以進 L2。程式暫留，待之後清理 PR 刪除。

L2 聽完例字後，用大調號按鈕選一聲、二聲、三聲、四聲或輕聲，下方點點旁白框顯示作答回饋。

## Sub-features

- `tone-options`：五個聲調按鈕。
- `tone-retry`：答錯可重試。

## How to get to it (user POV)

- 目前沒有入口（舊路徑：地圖進入「聲調結合」，需先解鎖或驗證時 `-unlockAll`）。

## Driving it with control-kideducation

- verified-unreachable（2026-12-26 確認）。舊的 `record --flow tone-pick` 已不存在。

## Gotchas

- 第一聲沒有調號，畫面上用 ˉ 表示。
