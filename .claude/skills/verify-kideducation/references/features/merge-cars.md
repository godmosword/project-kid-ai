# 兩台車車合體

ep-6〈安安救護車〉的二階。系統語音唸一個音節，孩子先點左邊的聲母車、再點右邊的韻母車，兩台車合體，顯示拼好的注音（不標聲調）並再唸一次。共 4 題：ㄅㄚ、ㄔㄜ、ㄏㄨㄚ、ㄉㄥ。第 1 題右邊只有一台車；第 2 題起多一台干擾車，要聽音才選得對。

## Sub-features

- `from-find-car`：一階第 1 題點車之前，或一階完成頁，按「玩合體」進入。不必先玩完一階。
- `wrong-then-right`：先點韻母車顯示「先點這台」，不扣星；選了聲母車後點干擾車顯示「再試一次」並重唸，聲母車維持已選；點對就合體。
- `complete-hold-exit`：完成頁依點到干擾車的次數給星星，寫入 `ep_06.merge_cars`。長按 X 或「玩找車車」回一階，「再玩合體」從第 1 題重來。

## How to get to it (user POV)

- 打開 App，在第 1 題還沒點車之前按喇叭旁的「玩合體」。
- 或打完找車車，在完成頁按「玩合體」。

## Driving it with control-kideducation

- `record --flow merge-cars-from-find-car`：冷啟動、按「玩合體」、合起第一題。
- `record --flow merge-cars-wrong-then-right`：從第 2 題開始，順序點反、點干擾車、再點對。
- `record --flow merge-cars-complete-hold-exit`：打完 4 題、完成頁長按離開。

## Gotchas

- 語音還在唸時韻母車會變淡、不能點；聲母車隨時可以點。
- 正解的上下位置每題不同：第 2、4 題在下，第 3 題在上。
- `-openStage merge_cars` 只能準備前置狀態，不能證明入口。
- 模擬器影片沒有聲音。換階後第一句會不會唸、會不會被切斷，由單元測試 `StageSwitchTests` 證明；唸得準不準要實機聽。
- 要另外用 375×667 的模擬器，看一般與最大字級下三台車是否不用捲動就完整可見。
