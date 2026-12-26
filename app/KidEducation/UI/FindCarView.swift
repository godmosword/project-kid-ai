import SwiftUI

/// 一階：聽聲音找車車。2–3 張超大卡，只點擊。
struct FindCarView: View {
    let store: GameStore
    /// 有值時在喇叭旁邊放「玩合體」；離底部的「下一個」遠一點，減少誤觸。
    var onMerge: (() -> Void)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 16) {
            Text(store.promptText)
                .font(.title.bold())
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("findcar.prompt")
            Button(action: store.replay) {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 88, height: 88)
                    .background(Theme.action, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("再聽一次")
            .accessibilityIdentifier("listen.play")
            .frame(maxWidth: .infinity)
            .overlay(alignment: .trailing) {
                if let onMerge { mergeButton(onMerge) }
            }
            VStack(spacing: store.round.options.count == 3 ? 8 : 12) {
                ForEach(store.round.options, id: \.self) { option in
                    carButton(option)
                }
            }
            if let feedback = store.feedback {
                SpeechBubble(text: feedback, isSpeaking: store.isPlaying)
                    .accessibilityIdentifier("feedback")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("findcar.home")
    }

    private func mergeButton(_ action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 2) {
                Image(systemName: "link").font(.title2.bold())
                Text("玩合體").font(.headline)
            }
            .foregroundStyle(Theme.action)
            .frame(width: 84, height: 72)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.action, lineWidth: 2))
        }
        .buttonStyle(.plain)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .accessibilityIdentifier("game.toMerge")
    }

    private func carButton(_ id: String) -> some View {
        let character = store.episode.character(id: id)
        let plate = store.episode.word(id: character?.vehicleWord ?? "")?.text ?? (character?.name ?? id)
        let hinting = store.hintCharacterID == id
        let compact = store.round.options.count == 3
        return Button { store.select(id) } label: {
            CarPlaceholderView(characterID: id, plate: plate, highlighted: store.selected == id && store.outcome != nil, compact: compact)
                .frame(maxWidth: .infinity, minHeight: compact ? 112 : 168)
                .modifier(CardChrome(state: state(for: id), isHighlighted: store.selected == id && store.isPlaying))
                .rotationEffect(.degrees(hinting && !reduceMotion ? 2.4 : 0))
                .animation(hinting && !reduceMotion ? .easeInOut(duration: 0.18).repeatCount(3, autoreverses: true) : nil,
                           value: store.hintCharacterID)
        }
        .buttonStyle(.plain)
        .disabled(store.outcome != nil)
        .accessibilityLabel(character?.name ?? plate)
        .accessibilityIdentifier("option.\(id)")
    }

    private func state(for id: String) -> OptionState {
        switch store.outcome {
        case .success(let selected)?:
            return selected == id ? .correct : .normal
        default:
            return .normal
        }
    }
}
