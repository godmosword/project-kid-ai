import Foundation
@testable import KidEducation

/// 注音課程目前沒有例字圖；之後補圖時從這裡收集 `image` key。
enum ContentImageKeys {
    static func all(in course: ZhuyinCourse) -> Set<String> { [] }

    static func all() throws -> Set<String> { all(in: try RepoContent.course()) }
}
