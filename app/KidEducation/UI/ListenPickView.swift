import SwiftUI

/// 聽音選符號／詞彙：先播聲音，再用大按鈕作答。答錯可重試。
struct ListenPickView: View {
    let store: LessonStore

    var body: some View {
        VStack(spacing: 20) {
            Text(prompt)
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
            optionGrid
            if let feedback = store.feedback {
                SpeechBubble(text: feedback, isSpeaking: store.isPlaying)
                    .accessibilityIdentifier("feedback")
            }
        }
    }

    private var prompt: String {
        switch store.activity {
        case .picturePick: "選出正確的注音"
        case .listenPick(_, let audio, _, _, _):
            audio.kind == "word" ? "聽一聽，選出這個詞" : "聽一聽，選出這個音"
        default: "聽一聽，選一選"
        }
    }

    private var options: [(id: String, label: String)] {
        switch store.activity {
        case .listenPick(_, _, let options, _, let labels):
            return options.map { ($0, ZhuyinLabel.option($0, catalog: store.catalog, labels: labels)) }
        case .picturePick(_, let options, _):
            return options.map { ($0, ZhuyinLabel.option($0, catalog: store.catalog)) }
        default:
            return []
        }
    }

    private var optionGrid: some View {
        let items = options
        return LazyVGrid(columns: [GridItem(.adaptive(minimum: 120), spacing: 12)], spacing: 12) {
            ForEach(items, id: \.id) { item in
                Button { store.select(item.id) } label: {
                    Text(item.label)
                        .font(item.label.count <= 2 ? Theme.zhuyinFont(size: 48) : .title.bold())
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 96)
                        .modifier(CardChrome(state: state(for: item.id), isHighlighted: store.selected == item.id && store.isPlaying))
                }
                .buttonStyle(.plain)
                .disabled(store.outcome != nil || store.inputLocked)
                .accessibilityLabel(item.label)
                .accessibilityIdentifier("option.\(item.id)")
            }
        }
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
