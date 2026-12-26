import Observation
import SwiftUI

/// App 狀態：載入注音課程，進度由 ProgressStore 存在本機。
@MainActor
@Observable
final class AppModel {
    private(set) var course: ZhuyinCourse?
    private(set) var loadError: String?
    let progress: ProgressStore
    #if DEBUG
    private var unlockAll = false
    #endif
    var activeLevel: ZhuyinLevel?
    var activeLesson: ZhuyinLesson?
    var startActivity = 0
    var lessonStore: LessonStore?
    let narrator = Narrator()
    private(set) var pronunciation: (any PronunciationProvider)?
    /// 這次上課是否已在完成頁寫入進度，避免按鈕離開時再寫一次。
    private var didPersistCelebration = false

    init(progress: ProgressStore = ProgressStore()) {
        self.progress = progress
        do {
            let loaded = try ContentLoader.bundledCourse()
            course = loaded
            pronunciation = PronunciationFactory.make(catalog: loaded.catalog)
            progress.refreshLevels(course: loaded)
        } catch {
            loadError = "\(error)"
        }
        #if DEBUG
        openFromLaunchArguments()
        #endif
    }

    #if DEBUG
    /// 驗證用啟動參數：`-unlockAll`、`-resetProgress`、`-openUnit`、`-openLesson`、`-beat`。只在 Debug build。
    private func openFromLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-resetProgress") { progress.reset() }
        unlockAll = arguments.contains("-unlockAll")
        func value(_ name: String) -> Int? {
            arguments.firstIndex(of: name).flatMap { arguments.indices.contains($0 + 1) ? Int(arguments[$0 + 1]) : nil }
        }
        guard let unit = value("-openUnit"), levels.indices.contains(unit) else { return }
        let level = levels[unit]
        open(level)
        if let lessonIndex = value("-openLesson"), level.lessons.indices.contains(lessonIndex) {
            startActivity = value("-beat") ?? 0
            openLesson(level.lessons[lessonIndex])
        }
    }
    #endif

    var levels: [ZhuyinLevel] { course?.levels ?? [] }

    func isPlayable(_ level: ZhuyinLevel) -> Bool {
        #if DEBUG
        if unlockAll { return true }
        #endif
        return progress.isLevelUnlocked(level)
    }

    func open(_ level: ZhuyinLevel) {
        guard isPlayable(level) else { return }
        activeLevel = level
        activeLesson = nil
        lessonStore = nil
        startActivity = 0
        progress.markPlayed(levelID: level.levelID)
    }

    func openLesson(_ lesson: ZhuyinLesson) {
        guard let course, let level = activeLevel else { return }
        activeLesson = lesson
        didPersistCelebration = false
        lessonStore = LessonStore(
            course: course,
            level: level,
            lesson: lesson,
            pronunciation: pronunciation,
            speaker: narrator,
            startActivity: startActivity
        )
    }

    /// 完成頁一出現就寫入進度。同一堂課這次上課只寫一次。
    func persistCelebrationIfNeeded() {
        guard !didPersistCelebration,
              let course, let lesson = activeLesson, let store = lessonStore,
              store.phase == .celebrate else { return }
        progress.completeLesson(lesson, stars: store.starsEarned, course: course)
        didPersistCelebration = true
    }

    func closeLesson() {
        persistCelebrationIfNeeded()
        activeLesson = nil
        lessonStore = nil
        startActivity = 0
        didPersistCelebration = false
    }

    func closeLevel() {
        persistCelebrationIfNeeded()
        activeLesson = nil
        lessonStore = nil
        activeLevel = nil
        startActivity = 0
        didPersistCelebration = false
    }

    func finishLesson() {
        closeLesson()
    }
}

/// 地圖首頁：L1–L4 四個關卡區，顯示真實星星與解鎖。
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
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("map.home")
    }

    static let question = "我們來學注音吧"

    private func island(_ index: Int, _ level: ZhuyinLevel) -> some View {
        let playable = model.isPlayable(level)
        let stars = model.progress.stars(for: level)
        let done = model.progress.isLevelCompleted(level)
        let name = Theme.islandNames[index % Theme.islandNames.count]
        return Button { model.open(level) } label: {
            HStack(spacing: 10) {
                Image(systemName: playable ? Theme.islandIcons[index % Theme.islandIcons.count] : "lock.fill")
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                    if playable {
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { star in
                                Image(systemName: star < stars ? "star.fill" : "star")
                                    .font(.caption)
                            }
                            Text("\(model.progress.completedLessonCount(in: level))/\(level.lessons.count)")
                                .font(.caption.bold())
                        }
                    }
                }
                if done { Image(systemName: "checkmark.circle.fill") }
            }
            .font(.title2.bold())
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 24)
            .frame(minHeight: 80)
            .background(Theme.islands[index % Theme.islands.count], in: Capsule())
            .opacity(playable ? 1 : 0.5)
        }
        .buttonStyle(.plain)
        .disabled(!playable)
        .accessibilityLabel(playable ? "\(name)，\(stars) 顆星" : "\(name)，還沒開放")
        .accessibilityIdentifier("map.island.\(index)")
    }
}

/// 某一級的課程列表：大按鈕、短標題，點進去開始上課。
struct LessonListView: View {
    let model: AppModel
    let level: ZhuyinLevel

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                HoldToExitButton(action: model.closeLevel)
                    .accessibilityIdentifier("unit.exit")
                Spacer()
                Text(Theme.islandNames[max(0, level.level - 1)])
                    .font(.title.bold())
                    .foregroundStyle(Theme.ink)
                Spacer()
                Color.clear.frame(width: Theme.touch, height: Theme.touch)
            }
            .padding(.horizontal, 16)
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Array(level.lessons.enumerated()), id: \.element.id) { index, lesson in
                        Button { model.openLesson(lesson) } label: {
                            HStack {
                                Text(lesson.title)
                                    .font(Theme.zhuyinFont(size: 28))
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                stars(model.progress.stars(for: lesson.id))
                                if model.progress.isCompleted(lesson.id) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.action)
                                }
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
                            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
                            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.cardStroke, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("lesson.\(index)")
                        .accessibilityValue(model.progress.isCompleted(lesson.id) ? "已完成" : "未完成")
                    }
                }
                .padding(20)
            }
            SpeechBubble(text: "選一課開始玩")
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("level.lessons")
    }

    private func stars(_ count: Int) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .foregroundStyle(index < count ? Theme.islands[0] : Theme.cardStroke)
            }
        }
        .accessibilityHidden(true)
    }
}
