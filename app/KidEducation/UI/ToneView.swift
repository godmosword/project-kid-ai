import SwiftUI

/// L2 聲調聽辨：大調號按鈕，聽完再選。
struct ToneView: View {
    let store: LessonStore

    var body: some View {
        VStack(spacing: 20) {
            Text("聽一聽，這是第幾聲")
                .font(.title.bold())
                .foregroundStyle(Theme.ink)
                .multilineTextAlignment(.center)
                .accessibilityAddTraits(.isHeader)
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
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 12)], spacing: 12) {
                ForEach(options, id: \.id) { tone in
                    Button { store.select(tone.id) } label: {
                        VStack(spacing: 6) {
                            Text(ZhuyinLabel.toneGlyph(tone))
                                .font(Theme.zhuyinFont(size: 44))
                            Text(ZhuyinLabel.toneName(tone.tone))
                                .font(.headline)
                        }
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 100)
                        .modifier(CardChrome(state: state(for: tone.id), isHighlighted: store.selected == tone.id && store.isPlaying))
                    }
                    .buttonStyle(.plain)
                    .disabled(store.outcome != nil || store.inputLocked)
                    .accessibilityLabel(ZhuyinLabel.toneName(tone.tone))
                    .accessibilityIdentifier("option.\(tone.id)")
                }
            }
            if let feedback = store.feedback {
                SpeechBubble(text: feedback, isSpeaking: store.isPlaying)
                    .accessibilityIdentifier("feedback")
            }
        }
    }

    private var options: [ZhuyinTone] {
        guard case .tonePick(_, _, let ids, _) = store.activity else { return store.catalog.tones }
        return ids.compactMap { store.catalog.tone(id: $0) }
    }

    private func state(for id: String) -> OptionState {
        if case .success(let selected) = store.outcome, selected == id { return .correct }
        return .normal
    }
}
