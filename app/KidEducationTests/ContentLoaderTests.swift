import Foundation
import Testing
@testable import KidEducation

@Suite("內容載入")
struct ContentLoaderTests {
    @Test("repo 裡的注音課程都能嚴格解碼並通過契約檢查")
    func loadsCourse() throws {
        let course = try RepoContent.course()
        #expect(course.catalog.kind == "zhuyin_symbols")
        #expect(course.levels.count == 4)
    }

    @Test("格式錯誤的活動一律失敗", arguments: [
        #"{"id":"act_x","type":"listen_pick"}"#,
        #"{"id":"act_x","type":"spell_drag","prompt":"排出注音"}"#,
    ])
    func rejectsMalformedActivity(json: String) {
        #expect(throws: (any Error).self) { try JSONDecoder().decode(ZhuyinActivity.self, from: Data(json.utf8)) }
    }
}
