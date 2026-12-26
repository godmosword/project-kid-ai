import SwiftUI
import UIKit

@main
struct KidEducationApp: App {
    @State private var model = AppModel()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RootView(model: model)
                .environment(\.locale, Locale(identifier: "zh-Hant-TW"))
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                .overlay { if scenePhase != .active { PrivacyCover() } }
        }
    }
}

struct RootView: View {
    @Bindable var model: AppModel

    var body: some View {
        ZStack { content }
            // 放在最外層：一階與二階切換時，舊畫面可能比新畫面晚消失，不能由它把常亮關掉。
            .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
            .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
    }

    /// 這一集沒有二階時是 nil。獨立成有型別的屬性：在 ViewBuilder 裡寫「方法 : nil」編譯器推不出型別。
    private var mergeAction: (() -> Void)? {
        guard model.canPlayMergeCars else { return nil }
        return { model.playMergeCars() }
    }

    @ViewBuilder private var content: some View {
        if let error = model.loadError {
            ContentUnavailableView("內容載入失敗（請大人處理）", systemImage: "exclamationmark.triangle", description: Text(error))
        } else if let store = model.mergeStore {
            MergeCarsView(store: store, onPlayAgain: model.playMergeCars, onFindCar: model.exitGame,
                          onCelebrate: model.persistCelebrationIfNeeded)
        } else if let store = model.gameStore {
            GameView(store: store, onFinish: model.finishGame, onExit: model.exitGame,
                     onMerge: mergeAction,
                     onCelebrate: model.persistCelebrationIfNeeded)
        } else {
            ContentUnavailableView("內容載入失敗（請大人處理）", systemImage: "exclamationmark.triangle",
                                   description: Text("找不到可以玩的故事集"))
        }
    }
}

private struct PrivacyCover: View {
    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            Image(systemName: "character.book.closed.fill")
                .font(.system(size: 72))
                .foregroundStyle(Theme.action)
                .accessibilityHidden(true)
        }
    }
}
