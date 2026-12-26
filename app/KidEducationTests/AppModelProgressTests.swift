import Foundation
import Testing
@testable import KidEducation

@MainActor
@Suite("完成頁出現就寫入進度")
struct AppModelProgressTests {
    private func makeModel() -> (AppModel, ProgressStore, UserDefaults, String) {
        let suite = "progress.celebrate.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let progress = ProgressStore(defaults: defaults, key: "progress.v1")
        return (AppModel(progress: progress), progress, defaults, suite)
    }

    private func finishCurrentLesson(_ model: AppModel) async throws {
        let store = try #require(model.lessonStore)
        store.start()
        var steps = 0
        while store.phase != .celebrate, steps < 20 {
            steps += 1
            if store.phase == .pick {
                try await answerCorrectly(store)
            }
            store.advance()
        }
        #expect(store.phase == .celebrate)
    }

    private func answerCorrectly(_ store: LessonStore) async throws {
        for _ in 0..<40 where store.inputLocked {
            try await Task.sleep(for: .milliseconds(50))
        }
        switch store.activity {
        case .listenPick(_, _, _, let answer, _),
             .picturePick(_, _, let answer),
             .tonePick(_, _, _, let answer):
            store.select(answer)
        default:
            Issue.record("目前不是選擇題")
        }
        #expect(store.outcome != nil)
    }

    @Test("看到完成頁就記為完成，不必按離開按鈕")
    func celebratePersistsWithoutLeaving() async throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        let level = try #require(model.levels.first)
        let lesson = try #require(level.lessons.first)
        model.open(level)
        model.openLesson(lesson)
        try await finishCurrentLesson(model)
        #expect(!progress.isCompleted(lesson.id))
        model.persistCelebrationIfNeeded()
        #expect(progress.isCompleted(lesson.id))
        #expect(progress.stars(for: lesson.id) == 3)
        #expect(progress.item(lesson.id).attempts == 1)
    }

    @Test("完成頁長按離開後進度仍在，也不重複累加 attempts")
    func holdExitKeepsProgressOnce() async throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        let level = try #require(model.levels.first)
        let lesson = try #require(level.lessons.first)
        model.open(level)
        model.openLesson(lesson)
        try await finishCurrentLesson(model)
        // 單元測試直接呼叫存檔；真正畫面由 LessonView 在完成頁出現時觸發。
        model.persistCelebrationIfNeeded()
        model.closeLevel()
        #expect(progress.isCompleted(lesson.id))
        #expect(progress.item(lesson.id).attempts == 1)
        #expect(model.lessonStore == nil)
        #expect(model.activeLevel == nil)
    }

    @Test("還沒到完成頁就離開，這課不算完成")
    func leavingBeforeCelebrateDoesNotComplete() throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        let level = try #require(model.levels.first)
        let lesson = try #require(level.lessons.first)
        model.open(level)
        model.openLesson(lesson)
        model.lessonStore?.start()
        model.closeLevel()
        #expect(!progress.isCompleted(lesson.id))
    }

    @Test("最後一堂 L1 必修課在完成頁寫入後解鎖 L2")
    func lastRequiredLessonUnlocksNextLevel() async throws {
        let (model, progress, defaults, suite) = makeModel()
        defer { defaults.removePersistentDomain(forName: suite) }
        let course = try #require(model.course)
        let level = course.levels[0]
        for lesson in level.lessons.dropLast() {
            progress.completeLesson(lesson, stars: 3, course: course)
        }
        #expect(!progress.isLevelUnlocked(course.levels[1]))
        let last = try #require(level.lessons.last)
        model.open(level)
        model.openLesson(last)
        try await finishCurrentLesson(model)
        model.persistCelebrationIfNeeded()
        model.closeLevel()
        #expect(progress.isCompleted(last.id))
        #expect(progress.isLevelUnlocked(course.levels[1]))
    }
}
