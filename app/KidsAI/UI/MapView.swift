import Observation
import SwiftUI

/// App 狀態：載入注音課程。進度本機保存留到下一階段，目前只在記憶體。
@MainActor
@Observable
final class AppModel {
    private(set) var course: ZhuyinCourse?
    private(set) var loadError: String?
    private(set) var completed: Set<String> = []
    #if DEBUG
    private var unlockAll = false
    #endif
    var activeLevel: ZhuyinLevel?
    let narrator = Narrator()
    private(set) var pronunciation: (any PronunciationProvider)?

    init() {
        do {
            let loaded = try ContentLoader.bundledCourse()
            course = loaded
            pronunciation = PronunciationFactory.make(catalog: loaded.catalog)
        } catch {
            loadError = "\(error)"
        }
        #if DEBUG
        openFromLaunchArguments()
        #endif
    }

    #if DEBUG
    /// 驗證用啟動參數：`-unlockAll`、`-openUnit`（0 起算）。只在 Debug build。
    private func openFromLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        unlockAll = arguments.contains("-unlockAll")
        func value(_ name: String) -> Int? {
            arguments.firstIndex(of: name).flatMap { arguments.indices.contains($0 + 1) ? Int(arguments[$0 + 1]) : nil }
        }
        guard let unit = value("-openUnit"), levels.indices.contains(unit) else { return }
        open(levels[unit])
        _ = value("-beat")
    }
    #endif

    var levels: [ZhuyinLevel] { course?.levels ?? [] }

    func isPlayable(_ level: ZhuyinLevel) -> Bool {
        #if DEBUG
        if unlockAll { return true }
        #endif
        if level.level == 1 { return true }
        return level.unlockRequires.allSatisfy { completed.contains($0) }
    }

    func open(_ level: ZhuyinLevel) {
        guard isPlayable(level) else { return }
        activeLevel = level
    }

    func closeLevel() {
        activeLevel = nil
    }
}

/// 地圖首頁：L1–L4 四個關卡區。
struct MapView: View {
    let model: AppModel

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 8)
            ForEach(Array(model.levels.enumerated()), id: \.element.levelID) { index, level in
                island(index, level)
                    .frame(maxWidth: .infinity, alignment: index.isMultiple(of: 2) ? .leading : .trailing)
            }
            Spacer(minLength: 8)
            SpeechBubble(text: Self.question)
        }
        .padding(24)
        .frame(maxWidth: 700)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg.ignoresSafeArea())
        .task { await model.narrator.speak([SpeechLine(text: Self.question, role: .narrator)], userInitiated: false) { _ in } }
    }

    static let question = "我們來學注音吧"

    private func island(_ index: Int, _ level: ZhuyinLevel) -> some View {
        let playable = model.isPlayable(level)
        let done = model.completed.contains(level.levelID)
        let name = Theme.islandNames[index % Theme.islandNames.count]
        return Button { model.open(level) } label: {
            HStack(spacing: 10) {
                Image(systemName: playable ? Theme.islandIcons[index % Theme.islandIcons.count] : "lock.fill")
                Text(name)
                if done { Image(systemName: "star.fill") }
            }
            .font(.title2.bold())
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 24)
            .frame(minHeight: 72)
            .background(Theme.islands[index % Theme.islands.count], in: Capsule())
            .opacity(playable ? 1 : 0.5)
        }
        .buttonStyle(.plain)
        .disabled(!playable)
        .accessibilityLabel(playable ? name : "\(name)，還沒開放")
        .accessibilityIdentifier("map.island.\(index)")
    }
}

/// 關卡外框：列出本級課程，之後再接上真正的題目畫面。
struct LevelPreviewView: View {
    let model: AppModel
    let level: ZhuyinLevel

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                HoldToExitButton(action: model.closeLevel)
                    .accessibilityIdentifier("unit.exit")
                Spacer()
                Text(level.title).font(.title.bold()).foregroundStyle(Theme.ink)
                Spacer()
                Color.clear.frame(width: Theme.touch, height: Theme.touch)
            }
            .padding(.horizontal, 16)
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(level.lessons, id: \.id) { lesson in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(lesson.title).font(Theme.zhuyinFont(size: 28)).foregroundStyle(Theme.ink)
                            Text("\(lesson.activities.count) 個活動")
                                .font(.headline)
                                .foregroundStyle(Theme.inkSecondary)
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
                    }
                }
                .padding(20)
            }
            SpeechBubble(text: "這一關正在準備")
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("level.preview")
    }
}
