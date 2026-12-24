import SwiftUI

typealias HeadingFocus = AccessibilityFocusState<Bool>.Binding

/// 旁白的一句（回饋、提示、指示、結語）：字和聲音同時出現。
struct NarratorLine: View {
    let store: UnitStore
    let item: TextItem?
    var identifier: String? = nil

    var body: some View {
        if let item, item.audience == .child {
            SpeechBubble(text: item.zhHant, isSpeaking: store.isSpeaking(item.zhHant))
                .accessibilityIdentifier(identifier ?? "")
        }
    }
}

/// 選擇題與回顧：點選項即作答；有聲音的卡是一整列，另有重聽鈕，和選取分開。
struct QuestionView: View {
    let store: UnitStore
    let focus: HeadingFocus

    var body: some View {
        if let question = store.engine.question, case .question(let q) = store.phase {
            VStack(spacing: 20) {
                Text(question.prompt.zhHant)
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityFocused(focus)
                if let stage = question.stage {
                    ArtView(key: stage.image, size: 90, label: stage.a11yLabel)
                }
                if question.options.contains(where: { $0.soundScript != nil }) {
                    VStack(spacing: 12) {
                        ForEach(question.options, id: \.id) { option in
                            SoundOptionRow(option: option, state: state(of: option, q), heard: store.hasHeard(option.id),
                                           isHighlighted: store.speakingHighlight == option.id,
                                           onSelect: { store.send(.select(option.id)) },
                                           onPlay: { store.playSound(of: option) })
                        }
                    }
                } else {
                    OptionGrid(options: question.options) { option in
                        OptionCard(option: option, state: state(of: option, q),
                                   isHighlighted: store.speakingHighlight == option.id) {
                            store.send(.select(option.id))
                        }
                    }
                }
                NarratorLine(store: store, item: feedback(q, question), identifier: "feedback")
            }
        }
    }

    private func feedback(_ q: QuestionState, _ question: UnitEngine.Question) -> TextItem? {
        switch q.outcome {
        case .success?: question.feedback.success
        case .revealed?: question.feedback.reveal
        case nil: q.attempts > 0 ? question.feedback.notYet : (store.hintShown ? question.hint : nil)
        }
    }

    private func state(of option: Option, _ q: QuestionState) -> OptionState {
        let dimmed: OptionState = q.disabled.contains(option.id) ? .disabled : .normal
        switch q.outcome {
        case .success(let selected)?:
            return selected == option.id ? .correct : dimmed
        case .revealed(let selected, let correct)?:
            if correct.contains(option.id) { return .correct }
            return selected == option.id ? .chosen : dimmed
        case nil:
            return dimmed
        }
    }
}

/// 開場：一般旁白。
struct LinesView: View {
    let store: UnitStore
    let focus: HeadingFocus

    var body: some View {
        VStack(spacing: 16) {
            if case .intro(let lines) = store.engine.beat.kind {
                ForEach(Array(lines.enumerated()), id: \.element.id) { index, line in
                    NarratorLine(store: store, item: line).accessibilityFocused(focus, index == 0)
                }
            }
        }
    }
}

/// 關卡完成頁。
struct StickerView: View {
    let store: UnitStore
    let focus: HeadingFocus

    var body: some View {
        if case .sticker(let sticker, let lines) = store.engine.beat.kind {
            VStack(spacing: 20) {
                ArtView(key: sticker.image, size: 110, label: sticker.a11yLabel)
                    .frame(width: 180, height: 180)
                    .background(Theme.surface, in: Circle())
                    .overlay(Circle().stroke(Theme.cardStroke, lineWidth: 2))
                    .accessibilityFocused(focus)
                ForEach(lines, id: \.id) { NarratorLine(store: store, item: $0) }
            }
        }
    }
}

private extension View {
    func accessibilityFocused(_ focus: HeadingFocus, _ isFirst: Bool) -> some View {
        modifier(FirstFocus(focus: focus, isFirst: isFirst))
    }
}

private struct FirstFocus: ViewModifier {
    let focus: HeadingFocus
    let isFirst: Bool

    func body(content: Content) -> some View {
        if isFirst { content.accessibilityFocused(focus) } else { content }
    }
}
