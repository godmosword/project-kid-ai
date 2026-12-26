import SwiftUI

/// 一局車車小遊戲：頂列長按離開、進度點、重聽，完成後再玩一次或去玩合體。
struct GameView: View {
    @Bindable var store: GameStore
    let onFinish: () -> Void
    let onExit: () -> Void
    /// 這一集沒有二階時是 nil，就不顯示「玩合體」。
    var onMerge: (() -> Void)?
    var onCelebrate: () -> Void = {}
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            GameTopBar(current: store.phase == .celebrate ? store.roundCount : store.roundIndex,
                       total: store.roundCount, onExit: onExit, onReplay: store.replay)
            ScrollView {
                content
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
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
        .onDisappear {
            store.pause()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { store.resume() } else { store.pause() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("game.classroom")
    }

    @ViewBuilder private var content: some View {
        switch store.phase {
        case .play:
            FindCarView(store: store, onMerge: store.isUntouched ? onMerge : nil)
        case .celebrate:
            CelebrationView(
                stars: store.starsEarned,
                title: store.episode.title,
                cheerText: "這一局完成了",
                carID: store.episode.coverImage,
                plate: store.episode.word(id: store.episode.character(id: store.episode.coverImage)?.vehicleWord ?? "")?.text
                    ?? store.episode.title
            )
        }
    }

    @ViewBuilder private var bottomBar: some View {
        VStack(spacing: 8) {
            if store.phase == .celebrate {
                CelebrationButtons(
                    next: onMerge.map { CelebrationButtons.Item(title: "玩合體", systemImage: "link", id: "game.toMerge", action: $0) },
                    again: .init(title: "再玩一次", systemImage: "arrow.clockwise", id: "game.playAgain", action: onFinish)
                )
            } else if store.canAdvance {
                PrimaryButton(title: store.roundIndex + 1 == store.roundCount ? "完成" : "下一個",
                              systemImage: "arrow.right") {
                    store.advance()
                }
                .accessibilityIdentifier("unit.next")
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 12)
        .frame(minHeight: Theme.touch + 24)
    }
}

/// 遊戲頂列：長按離開、進度點、再念一次。一階與二階共用。
struct GameTopBar: View {
    let current: Int
    let total: Int
    let onExit: () -> Void
    let onReplay: () -> Void

    var body: some View {
        HStack {
            HoldToExitButton(action: onExit)
                .accessibilityIdentifier("unit.exit")
            Spacer()
            ProgressDots(current: current, total: max(total, 1))
            Spacer()
            IconButton(systemImage: "speaker.wave.2.fill", label: "再念一次", action: onReplay)
                .accessibilityIdentifier("unit.replay")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }
}

/// 完成頁的按鈕：上面是另一個玩法（綠底），下面是重玩（白底）。
/// 出現 0.8 秒後才生效，避免連點「完成」就跳過星星。
struct CelebrationButtons: View {
    struct Item {
        let title: String
        let systemImage: String
        let id: String
        let action: () -> Void
    }

    /// 沒有另一個玩法時，重玩就是唯一的主按鈕。
    var next: Item?
    let again: Item
    @State private var ready = false

    var body: some View {
        VStack(spacing: 8) {
            if let next { button(next, secondary: false) }
            button(again, secondary: next != nil)
        }
        .disabled(!ready)
        .task {
            try? await Task.sleep(for: .milliseconds(800))
            if !Task.isCancelled { ready = true }
        }
    }

    private func button(_ item: Item, secondary: Bool) -> some View {
        PrimaryButton(title: item.title, systemImage: item.systemImage, secondary: secondary, action: item.action)
            .accessibilityIdentifier(item.id)
    }
}
