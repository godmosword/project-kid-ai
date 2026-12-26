import Foundation
import Observation

/// 單一課程項目的本機進度。不含姓名、年齡或其他個資。
struct ItemProgress: Codable, Equatable, Sendable {
    var stars: Int = 0
    var completed: Bool = false
    var attempts: Int = 0
    var lastPlayedAt: Date? = nil
}

/// 裝置端進度快照。只存課程 id、星星、完成狀態與解鎖等級。
struct ProgressData: Codable, Equatable, Sendable {
    var schemaVersion: Int = 1
    var items: [String: ItemProgress] = [:]
    var unlockedLevel: Int = 1
    var lastPlayedLevelID: String? = nil
}

/// 本機離線進度：只寫這台裝置的 UserDefaults，零網路、零外傳。
@MainActor
@Observable
final class ProgressStore {
    static let storageKey = "progress.v1"

    private(set) var data: ProgressData
    private let defaults: UserDefaults
    private let key: String

    init(defaults: UserDefaults = .standard, key: String = ProgressStore.storageKey) {
        self.defaults = defaults
        self.key = key
        self.data = Self.load(from: defaults, key: key)
    }

    func item(_ id: String) -> ItemProgress {
        data.items[id] ?? ItemProgress()
    }

    func stars(for id: String) -> Int { item(id).stars }

    func isCompleted(_ id: String) -> Bool { item(id).completed }

    func recordAttempt(_ id: String, at date: Date = Date()) {
        var next = item(id)
        next.attempts += 1
        next.lastPlayedAt = date
        data.items[id] = next
        persist()
    }

    /// 完成一課：星星只升不降，並依課程重算解鎖。
    /// 完成一局車車小遊戲：星星只升不降。id 例如 `ep_06.find_car`。
    func completeStage(_ id: String, stars: Int, at date: Date = Date()) {
        var next = item(id)
        next.completed = true
        next.stars = max(next.stars, min(3, max(0, stars)))
        next.attempts += 1
        next.lastPlayedAt = date
        data.items[id] = next
        persist()
    }

    func completeLesson(_ lesson: ZhuyinLesson, stars: Int, course: ZhuyinCourse, at date: Date = Date()) {
        var next = item(lesson.id)
        next.completed = true
        next.stars = max(next.stars, min(3, max(0, stars)))
        next.attempts += 1
        next.lastPlayedAt = date
        data.items[lesson.id] = next
        refreshLevels(course: course, at: date)
        persist()
    }

    func markPlayed(levelID: String) {
        data.lastPlayedLevelID = levelID
        persist()
    }

    func isLevelUnlocked(_ level: ZhuyinLevel, unlockAll: Bool = false) -> Bool {
        if unlockAll { return true }
        if level.level <= 1 { return true }
        return level.level <= data.unlockedLevel
    }

    func isLevelCompleted(_ level: ZhuyinLevel) -> Bool {
        isCompleted(level.levelID) || level.lessons.filter(\.required).allSatisfy { isCompleted($0.id) }
    }

    /// 一級的星星：必修課平均後取 0...3。
    func stars(for level: ZhuyinLevel) -> Int {
        let required = level.lessons.filter(\.required)
        guard !required.isEmpty else { return 0 }
        let total = required.reduce(0) { $0 + stars(for: $1.id) }
        return min(3, Int((Double(total) / Double(required.count)).rounded()))
    }

    func completedLessonCount(in level: ZhuyinLevel) -> Int {
        level.lessons.filter { isCompleted($0.id) }.count
    }

    /// 測試與 Debug 用：清掉本機進度，回到 L1 剛開始的狀態。
    func reset() {
        data = ProgressData()
        defaults.removeObject(forKey: key)
    }

    func refreshLevels(course: ZhuyinCourse, at date: Date = Date()) {
        var unlocked = 1
        for level in course.levels.sorted(by: { $0.level < $1.level }) {
            let required = level.lessons.filter(\.required)
            let done = !required.isEmpty && required.allSatisfy { isCompleted($0.id) }
            if done {
                var next = item(level.levelID)
                next.completed = true
                next.stars = max(next.stars, stars(for: level))
                next.lastPlayedAt = date
                data.items[level.levelID] = next
                if level.level == unlocked {
                    unlocked = min(4, level.level + 1)
                }
            } else {
                break
            }
        }
        data.unlockedLevel = max(1, unlocked)
    }

    private func persist() {
        do {
            let encoded = try JSONEncoder().encode(data)
            defaults.set(encoded, forKey: key)
        } catch {
            // 寫入失敗時保留記憶體狀態，不讓課堂中斷。
        }
    }

    private static func load(from defaults: UserDefaults, key: String) -> ProgressData {
        guard let raw = defaults.data(forKey: key) else { return ProgressData() }
        do {
            let decoded = try JSONDecoder().decode(ProgressData.self, from: raw)
            guard decoded.schemaVersion == 1 else { return ProgressData() }
            var cleaned = decoded
            cleaned.unlockedLevel = min(4, max(1, decoded.unlockedLevel))
            cleaned.items = decoded.items.mapValues { item in
                var next = item
                next.stars = min(3, max(0, item.stars))
                next.attempts = max(0, item.attempts)
                return next
            }
            return cleaned
        } catch {
            defaults.removeObject(forKey: key)
            return ProgressData()
        }
    }
}

enum ProgressStars {
    /// 答錯次數換成星星：全對 3 顆，錯過仍完成至少 1 顆。
    static func award(wrongAttempts: Int) -> Int {
        if wrongAttempts <= 0 { return 3 }
        if wrongAttempts <= 2 { return 2 }
        return 1
    }
}
