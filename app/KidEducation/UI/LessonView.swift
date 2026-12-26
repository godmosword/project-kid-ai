import SwiftUI
import UIKit

/// 一課的課堂畫面：頂列長按離開、進度點、重聽，下方下一步。
struct LessonView: View {
    @Bindable var store: LessonStore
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
            .scrollDisabled(store.dragStore?.isDragging == true)
            bottomBar
        }
        .background(Theme.bg.ignoresSafeArea())
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: store.activityIndex)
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
        .onChange(of: store.dragStore?.engine.canProceed) { _, ready in
            if ready == true { store.replay() }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("lesson.classroom")
    }

    @ViewBuilder private var content: some View {
        switch store.phase {
        case .card:
            SymbolCardView(store: store)
        case .pick:
            if case .tonePick = store.activity {
                ToneView(store: store)
            } else {
                ListenPickView(store: store)
            }
        case .drag:
            if let dragStore = store.dragStore {
                DragClassroom(store: dragStore)
            }
        case .celebrate:
            CelebrationView(stars: store.starsEarned, title: store.lesson.title)
        }
    }

    private var topBar: some View {
        HStack {
            HoldToExitButton(action: onExit)
                .accessibilityIdentifier("unit.exit")
            Spacer()
            ProgressDots(current: store.phase == .celebrate ? store.activityCount : store.activityIndex,
                         total: max(store.activityCount, 1))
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
                PrimaryButton(title: "回地圖", systemImage: "map.fill") {
                    onFinish()
                }
                .accessibilityIdentifier("unit.backToMap")
            } else if store.canAdvance {
                PrimaryButton(title: store.activityIndex + 1 == store.activityCount ? "完成" : "下一個",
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

/// 把既有 DragView 包進課堂：沿用點選放置與拖曳。
private struct DragClassroom: View {
    let store: UnitStore
    @AccessibilityFocusState private var headingFocused: Bool

    var body: some View {
        DragView(store: store, focus: $headingFocused)
            .onAppear { headingFocused = true }
    }
}
