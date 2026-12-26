import Foundation
@testable import KidEducation

/// 課程與車車小遊戲用到的 `image` key。
enum ContentImageKeys {
    static func all(in course: ZhuyinCourse) -> Set<String> { [] }

    static func all() throws -> Set<String> {
        let course = try RepoContent.course()
        return all(in: course).union(try RepoContent.episodes().imageKeys)
    }
}
