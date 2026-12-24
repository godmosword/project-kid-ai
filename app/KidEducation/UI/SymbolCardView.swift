import SwiftUI

/// L1 認讀卡：大字注音，點一下就發音，並顯示例詞提示。
struct SymbolCardView: View {
    let store: LessonStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if case .symbolCard(_, let symbolID, let prompt) = store.activity,
           let symbol = store.catalog.symbol(id: symbolID) {
            VStack(spacing: 20) {
                Text(prompt ?? "這是\(symbol.symbol)")
                    .font(.title.bold())
                    .foregroundStyle(Theme.ink)
                    .accessibilityAddTraits(.isHeader)
                Button(action: store.tapCard) {
                    VStack(spacing: 12) {
                        Text(symbol.symbol)
                            .font(Theme.zhuyinFont(size: 108))
                            .foregroundStyle(Theme.ink)
                            .minimumScaleFactor(0.6)
                        Text(symbol.exampleWord)
                            .font(.title.bold())
                            .foregroundStyle(Theme.inkSecondary)
                    }
                    .frame(maxWidth: .infinity, minHeight: 240)
                    .background(store.isPlaying ? Theme.speaking : Theme.surface, in: RoundedRectangle(cornerRadius: 28))
                    .overlay(RoundedRectangle(cornerRadius: 28).stroke(Theme.cardStroke, lineWidth: 3))
                    .scaleEffect(store.isPlaying && !reduceMotion ? 1.03 : 1)
                    .animation(reduceMotion ? nil : .spring(duration: 0.35), value: store.isPlaying)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(symbol.symbol)，\(symbol.exampleWord)")
                .accessibilityHint("點一下聽發音")
                .accessibilityIdentifier("symbol.card")
                SpeechBubble(text: "點卡片聽一聽", isSpeaking: store.isPlaying)
            }
        }
    }
}
