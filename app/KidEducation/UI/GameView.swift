import SwiftUI
import UIKit

/// 一局車車小遊戲：頂列長按離開、進度點、重聽，完成後再玩一次。
struct GameView: View {
    @Bindable var store: GameStore
    let onFinish: () -> Void
    let onExit: () -> Void
    var onCelebrate: () -> Void = {}
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 0) {
            topBar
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
            UIApplication.shared.isIdleTimerDisabled = true
            store.start()
            if store.phase == .celebrate { onCelebrate() }
        }
        .onChange(of: store.phase) { _, phase in
            if phase == .celebrate { onCelebrate() }
        }
        .onDisappear {
            store.pause()
            UIApplication.shared.isIdleTimerDisabled = false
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
            FindCarView(store: store)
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

    private var topBar: some View {
        HStack {
            HoldToExitButton(action: onExit)
                .accessibilityIdentifier("unit.exit")
            Spacer()
            ProgressDots(current: store.phase == .celebrate ? store.roundCount : store.roundIndex,
                         total: max(store.roundCount, 1))
            Spacer()
            IconButton(systemImage: "speaker.wave.2.fill", label: "再念一次", action: store.replay)
                .accessibilityIdentifier("unit.replay")
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    @ViewBuilder private var bottomBar: some View {
        VStack(spacing: 8) {
            if store.phase == .celebrate {
                PrimaryButton(title: "再玩一次", systemImage: "arrow.clockwise") {
                    onFinish()
                }
                .accessibilityIdentifier("game.playAgain")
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
