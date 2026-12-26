import SwiftUI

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
        if let error = model.loadError {
            ContentUnavailableView("內容載入失敗（請大人處理）", systemImage: "exclamationmark.triangle", description: Text(error))
        } else if let store = model.gameStore {
            GameView(store: store, onFinish: model.finishGame, onExit: model.exitGame,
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
