import Foundation
import Testing
@testable import KidEducation

@MainActor
@Suite("本機進度保存")
struct ProgressStoreTests {
    private func makeStore() -> (ProgressStore, UserDefaults, String) {
        let suite = "progress.tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let key = "progress.v1"
        return (ProgressStore(defaults: defaults, key: key), defaults, suite)
    }

    @Test("寫入後重開仍看得到完成與星星")
    func persistsAcrossReload() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let course = try RepoContent.course()
        let lesson = course.levels[0].lessons[0]
        store.completeLesson(lesson, stars: 3, course: course)
        let reloaded = ProgressStore(defaults: defaults, key: "progress.v1")
        #expect(reloaded.isCompleted(lesson.id))
        #expect(reloaded.stars(for: lesson.id) == 3)
        #expect(reloaded.data.unlockedLevel == 1)
    }

    @Test("L1 必修課全部完成後解鎖 L2")
    func unlocksNextLevel() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let course = try RepoContent.course()
        #expect(store.isLevelUnlocked(course.levels[0]))
        #expect(!store.isLevelUnlocked(course.levels[1]))
        for lesson in course.levels[0].lessons where lesson.required {
            store.completeLesson(lesson, stars: 2, course: course)
        }
        #expect(store.isLevelCompleted(course.levels[0]))
        #expect(store.isLevelUnlocked(course.levels[1]))
        #expect(!store.isLevelUnlocked(course.levels[2]))
        #expect(store.data.unlockedLevel == 2)
    }

    @Test("reset 清掉進度並回到只開 L1")
    func resetClearsProgress() throws {
        let (store, defaults, suite) = makeStore()
        defer { defaults.removePersistentDomain(forName: suite) }
        let course = try RepoContent.course()
        store.completeLesson(course.levels[0].lessons[0], stars: 3, course: course)
        store.reset()
        #expect(!store.isCompleted(course.levels[0].lessons[0].id))
        #expect(store.data.unlockedLevel == 1)
        #expect(defaults.data(forKey: "progress.v1") == nil)
    }

    @Test("壞資料回到空白進度，不讓 App 當掉")
    func corruptDataFallsBack() {
        let suite = "progress.corrupt.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.set(Data("not-json".utf8), forKey: "progress.v1")
        let store = ProgressStore(defaults: defaults, key: "progress.v1")
        #expect(store.data == ProgressData())
        defaults.removePersistentDomain(forName: suite)
    }

    @Test("進度資料不含姓名或年齡欄位")
    func storesNoPersonalFields() throws {
        let encoded = try JSONEncoder().encode(ProgressData())
        let json = String(decoding: encoded, as: UTF8.self)
        #expect(!json.contains("name"))
        #expect(!json.contains("age"))
        #expect(!json.contains("birthday"))
    }

    @Test("星星依答錯次數計算")
    func starAwards() {
        #expect(ProgressStars.award(wrongAttempts: 0) == 3)
        #expect(ProgressStars.award(wrongAttempts: 2) == 2)
        #expect(ProgressStars.award(wrongAttempts: 5) == 1)
    }
}
