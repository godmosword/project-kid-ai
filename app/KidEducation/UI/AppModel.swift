import Foundation
import Observation
import SwiftUI

/// App 狀態：載入注音字典與車車小遊戲，進度由 ProgressStore 存在本機。
@MainActor
@Observable
final class AppModel {
    private(set) var course: ZhuyinCourse?
    private(set) var episodes: EpisodeCatalog?
    private(set) var loadError: String?
    let progress: ProgressStore
    #if DEBUG
    private var unlockAll = false
    #endif
    var activeLevel: ZhuyinLevel?
    var activeLesson: ZhuyinLesson?
    var startActivity = 0
    var lessonStore: LessonStore?
    var gameStore: GameStore?
    let narrator: any LineSpeaker
    private(set) var pronunciation: (any PronunciationProvider)?
    /// 這次完成頁是否已寫入進度，避免按鈕離開時再寫一次。
    private var didPersistCelebration = false

    /// `speaker`、`pronunciation` 只給測試換成假的；沒給就用裝置端系統語音。
    init(progress: ProgressStore = ProgressStore(), speaker: (any LineSpeaker)? = nil,
         pronunciation injected: (any PronunciationProvider)? = nil) {
        self.progress = progress
        narrator = speaker ?? Narrator()
        do {
            let loaded = try ContentLoader.bundledCourse()
            course = loaded
            let loadedEpisodes = try ContentLoader.bundledEpisodes(catalog: loaded.catalog)
            episodes = loadedEpisodes
            pronunciation = injected ?? PronunciationFactory.make(catalog: loaded.catalog, words: loadedEpisodes.wordSpeech)
            progress.refreshLevels(course: loaded)
            startFindCar()
        } catch {
            loadError = "\(error)"
        }
        #if DEBUG
        openFromLaunchArguments()
        #endif
    }

    #if DEBUG
    /// 驗證用啟動參數：`-resetProgress`、`-openEpisode`、`-openStage`、`-round`。
    /// 舊的 `-openUnit`／`-openLesson`／`-beat`／`-unlockAll` 仍留在 Debug binary，但入口已改成車車流程。
    private func openFromLaunchArguments() {
        let arguments = ProcessInfo.processInfo.arguments
        if arguments.contains("-resetProgress") { progress.reset() }
        unlockAll = arguments.contains("-unlockAll")
        func value(_ name: String) -> String? {
            arguments.firstIndex(of: name).flatMap { arguments.indices.contains($0 + 1) ? arguments[$0 + 1] : nil }
        }
        func intValue(_ name: String) -> Int? {
            value(name).flatMap(Int.init)
        }
        let episodeID = value("-openEpisode") ?? episodes?.index.episodes.first ?? "ep_06"
        let round = intValue("-round") ?? 0
        if arguments.contains("-openEpisode") || arguments.contains("-round") || arguments.contains("-resetProgress") {
            startFindCar(episodeID: episodeID, startRound: round)
        }
        // 保留舊參數名稱，讓驗證 skill 仍能辨識 Debug build。
        _ = intValue("-openUnit")
        _ = intValue("-openLesson")
        _ = intValue("-beat")
        _ = unlockAll
    }
    #endif

    var levels: [ZhuyinLevel] { course?.levels ?? [] }

    func startFindCar(episodeID: String? = nil, startRound: Int = 0) {
        guard let course, let episodes else { return }
        let id = episodeID ?? episodes.index.episodes.first
        guard let id, let episode = episodes.episode(id: id) else {
            loadError = "找不到可以玩的故事集"
            return
        }
        lessonStore = nil
        activeLesson = nil
        activeLevel = nil
        didPersistCelebration = false
        gameStore = GameStore(
            episode: episode,
            catalog: course.catalog,
            pronunciation: pronunciation,
            speaker: narrator,
            startRound: startRound
        )
    }

    /// 完成頁一出現就寫入進度。同一局這次只寫一次。
    func persistCelebrationIfNeeded() {
        if !didPersistCelebration, let store = gameStore, store.phase == .celebrate {
            progress.completeStage(store.progressID, stars: store.starsEarned)
            didPersistCelebration = true
            return
        }
        guard !didPersistCelebration,
              let course, let lesson = activeLesson, let store = lessonStore,
              store.phase == .celebrate else { return }
        progress.completeLesson(lesson, stars: store.starsEarned, course: course)
        didPersistCelebration = true
    }

    func finishGame() {
        persistCelebrationIfNeeded()
        restartGame()
    }

    func exitGame() {
        persistCelebrationIfNeeded()
        restartGame()
    }

    /// 畫面還在時換新的一局。`GameView` 是同一個畫面，`onAppear` 不會再跑，所以在這裡開始念第一題。
    /// 兩局共用語音，要先停舊的再開始新的，新的第一句才不會被切斷。
    private func restartGame() {
        gameStore?.pause()
        startFindCar()
        gameStore?.start()
    }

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
