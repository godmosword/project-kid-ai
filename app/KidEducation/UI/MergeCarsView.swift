import SwiftUI

/// 二階「兩台車車合體」：左邊聲母車、右邊韻母車，先左後右各點一下。
struct MergeCarsView: View {
    let store: MergeStore
    let onPlayAgain: () -> Void
    /// 回一階：完成頁的「玩找車車」和長按 X 都走這裡。
    let onFindCar: () -> Void
    var onCelebrate: () -> Void = {}
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var typeSize
    @AccessibilityFocusState private var resultFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            GameTopBar(current: store.phase == .celebrate ? store.roundCount : store.roundIndex,
                       total: store.roundCount, onExit: onFindCar, onReplay: store.replay)
            ScrollView {
                content
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .frame(maxWidth: 700)
                    .frame(maxWidth: .infinity)
            }
            bottomBar
        }
        .background(Theme.bg.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: store.roundIndex)
        .onAppear {
            store.start()
            if store.phase == .celebrate { onCelebrate() }
        }
        .onChange(of: store.phase) { _, phase in
            if phase == .celebrate { onCelebrate() }
        }
        .onChange(of: store.isPlaying) { _, playing in
            // 唸完音節才移焦點，VoiceOver 才不會和音節重疊。
            if !playing, store.canAdvance { resultFocused = true }
        }
        .onDisappear { store.pause() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.resume() } else { store.pause() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("merge.classroom")
    }

    @ViewBuilder private var content: some View {
        switch store.phase {
        case .play:
            VStack(spacing: 12) {
                heading
                if !typeSize.isAccessibilitySize { listenButton }
                if store.isMerged { result } else { cars }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("merge.home")
        case .celebrate:
            CelebrationView(
                stars: store.starsEarned,
                title: store.episode.title,
                mergedPlates: (store.glyph(of: store.round.initialCar), store.glyph(of: store.round.finalCar))
            )
        }
    }

    /// 回饋直接換掉題目文字，不另外佔位置，車子不會跳動，小螢幕也放得下。
    private var heading: some View {
        Text(store.feedback ?? store.promptText)
            .font(.title.bold())
            .foregroundStyle(Theme.ink)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier(store.feedback == nil ? "merge.prompt" : "feedback")
            .accessibilitySortPriority(5)
    }

    private var listenButton: some View {
        Button(action: store.replay) {
            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 36, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 88, height: 88)
                .background(Theme.action, in: Circle())
                .overlay(Circle().stroke(Theme.speaking, lineWidth: store.isPlaying ? 6 : 0))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("再聽一次")
        .accessibilityIdentifier("listen.play")
        .accessibilitySortPriority(4)
    }

    private var cars: some View {
        HStack(spacing: 16) {
            Button(action: store.selectInitial) {
                card(.head, store.round.initialCar, mark: store.initialSelected ? .selected : .yourTurn)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("聲母車，\(store.spokenName(of: store.round.initialCar))")
            .accessibilityAddTraits(store.initialSelected ? .isSelected : [])
            .accessibilityIdentifier("merge.initial.\(store.round.initialCar)")
            .accessibilitySortPriority(3)
            VStack(spacing: 16) {
                ForEach(Array(store.finals.enumerated()), id: \.element) { index, car in
                    Button { store.selectFinal(car) } label: {
                        card(.wagon, car, mark: store.initialSelected ? .yourTurn : .none)
                    }
                    .buttonStyle(.plain)
                    .disabled(store.finalsLocked)
                    .opacity(store.finalsLocked ? 0.55 : 1)
                    .accessibilityLabel("韻母車，\(store.spokenName(of: car))")
                    .accessibilityIdentifier("merge.final.\(car)")
                    .accessibilitySortPriority(Double(2 - index))
                }
            }
        }
        .accessibilityElement(children: .contain)
    }

    private func card(_ kind: MergeCarPlaceholder.Kind, _ car: String, mark: MergeCardMark) -> some View {
        let small = typeSize.isAccessibilitySize
        return MergeCarPlaceholder(kind: kind, glyph: store.glyph(of: car), bodyHeight: small ? 32 : 52)
            .padding(small ? 4 : 12)
            .frame(maxWidth: .infinity, minHeight: small ? 96 : Theme.optionCard)
            .modifier(MergeCardChrome(mark: mark))
            .modifier(Wobble(count: store.wobbles[car] ?? 0))
    }

    private var result: some View {
        VStack(spacing: 8) {
            MergedCarsView(initial: store.glyph(of: store.round.initialCar), final: store.glyph(of: store.round.finalCar))
            Text(store.syllable?.zhuyin ?? "")
                .font(.custom("PingFangTC-Semibold", fixedSize: 72))
                .foregroundStyle(Theme.ink)
            if let word = store.word {
                Text(word.text).font(.title.bold()).foregroundStyle(Theme.ink)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("合起來，\(store.syllable?.ttsText ?? "")")
        .accessibilityIdentifier("merge.result")
        .accessibilityFocused($resultFocused)
    }

    @ViewBuilder private var bottomBar: some View {
        VStack(spacing: 8) {
            if store.phase == .celebrate {
                CelebrationButtons(
                    next: .init(title: "玩找車車", systemImage: "car.fill", id: "merge.toFindCar", action: onFindCar),
                    again: .init(title: "再玩合體", systemImage: "arrow.clockwise", id: "merge.playAgain", action: onPlayAgain)
                )
            } else if store.canAdvance {
                PrimaryButton(title: store.roundIndex + 1 == store.roundCount ? "完成" : "下一個",
                              systemImage: "arrow.right", action: store.advance)
                    .accessibilityIdentifier("unit.next")
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .frame(minHeight: Theme.touch + 24)
    }
}

private enum MergeCardMark {
    case none, yourTurn, selected
}

/// 「輪到我」是虛線粗框加手指，「已選」是實線粗框加箭頭。兩者都不靠動畫，也不借用答對與播放中的樣式。
private struct MergeCardChrome: ViewModifier {
    let mark: MergeCardMark

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: Theme.cardRadius)
        content
            .background(mark == .selected ? Theme.neutralRetry : Theme.surface, in: shape)
            .overlay {
                switch mark {
                case .none: shape.stroke(Theme.cardStroke, lineWidth: 2)
                case .yourTurn: shape.stroke(Theme.action, style: StrokeStyle(lineWidth: 4, dash: [10, 6]))
                case .selected: shape.stroke(Theme.action, lineWidth: 5)
                }
            }
            .overlay(alignment: .topTrailing) {
                if mark != .none {
                    Image(systemName: mark == .yourTurn ? "hand.point.up.left.fill" : "arrow.right.circle.fill")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(Theme.action)
                        .padding(6)
                        .accessibilityHidden(true)
                }
            }
            .contentShape(shape)
    }
}

/// 次數一變就左右輕晃一次；減少動態效果時不動。
private struct Wobble: ViewModifier {
    let count: Int
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if reduceMotion {
            content
        } else {
            content.keyframeAnimator(initialValue: CGFloat.zero, trigger: count) { view, x in
                view.offset(x: x)
            } keyframes: { _ in
                KeyframeTrack {
                    LinearKeyframe(-8, duration: 0.09)
                    LinearKeyframe(8, duration: 0.14)
                    LinearKeyframe(-5, duration: 0.12)
                    SpringKeyframe(0, duration: 0.2)
                }
            }
        }
    }
}
