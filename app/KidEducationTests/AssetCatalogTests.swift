import Foundation
import Testing
import UIKit
@testable import KidEducation

private final class TestBundleMarker {}

private enum ArtTestBundle {
    static var bundle: Bundle { Bundle(for: TestBundleMarker.self) }
    static let fixtureKey = "test_fixture_checker_8x8"
    static let fixturePixels = CGSize(width: 8, height: 8)
}

@Suite("正式美術資源清單")
struct ArtRegistryTests {
    @Test("已遷移＋待製作剛好等於課程用到的 key")
    func registryMatchesContent() throws {
        let content = try ContentImageKeys.all()
        let audit = ArtRegistryAudit(contentKeys: content)
        #expect(audit.missingFromRegistry.isEmpty, "內容用到、清單沒列：\(audit.missingFromRegistry)")
        #expect(audit.notInContent.isEmpty, "清單列了、內容沒用到（過期或拼錯）：\(audit.notInContent)")
    }

    @Test("已遷移與待製作不重疊，加起來不少不多")
    func migratedAndPendingDoNotOverlap() {
        let migrated = ArtResources.Content.migrated
        let pending = ArtResources.Content.pending
        #expect(migrated.isDisjoint(with: pending))
        #expect(ArtResources.Content.all.count == migrated.count + pending.count)
    }

    @Test("漏列與拼錯的 key 會被對照抓出來")
    func registryAuditCatchesMissingAndTypo() {
        let content: Set<String> = ["img_zhuyin_baba"]
        let typo = "img_zhuyin_babaa"
        let audit = ArtRegistryAudit(contentKeys: content, registryKeys: [typo])
        #expect(!audit.isClean)
        #expect(audit.missingFromRegistry == ["img_zhuyin_baba"])
        #expect(audit.notInContent == [typo])
    }
}

@Suite("編譯後的素材可以解碼")
@MainActor
struct AssetCatalogTests {
    @Test("清單上該有的 key 在實際 App bundle 都解得出來")
    func defaultRegistryDecodesInAppBundle() {
        #expect(Bundle.main.url(forResource: "zhuyin", withExtension: nil) != nil, "Bundle.main 應該是宿主 App（裡面有打包的 zhuyin/）")
        #expect(Bundle.main.bundleURL != ArtTestBundle.bundle.bundleURL)
        let audit = ArtCatalogAudit()
        #expect(audit.missingKeys.isEmpty, "App bundle 解不出來：\(audit.missingKeys)")
        #expect(audit.decodableKeys.contains("char_diandian"))
        #expect(audit.decodableKeys.contains("char_diandian_cheer"))
        #expect(audit.decodableKeys.count == ArtResources.Content.migrated.union(ArtResources.runtime).count)
    }

    @Test("標成待製作的 key 不得已經在 App 裡解得出來")
    func pendingKeysAreNotInAppBundle() {
        let unexpected = ArtResources.Content.pending
            .filter { ArtResources.image(named: $0, in: .main) != nil }
            .sorted()
        #expect(unexpected.isEmpty, "這些 key 標成待製作，卻在 App bundle 解得出來：\(unexpected)")
    }

    @Test("工程用測試素材只在測試 bundle 解得出來，不會被打包進 App")
    func fixtureDecodesFromTestBundleOnly() throws {
        let image = try #require(ArtResources.image(named: ArtTestBundle.fixtureKey, in: ArtTestBundle.bundle),
                                 "測試素材應該在測試 bundle 解得出來")
        let pixels = CGSize(width: image.size.width * image.scale, height: image.size.height * image.scale)
        #expect(pixels == ArtTestBundle.fixturePixels)
        #expect(ArtResources.image(named: ArtTestBundle.fixtureKey, in: .main) == nil,
                "測試素材不得出現在 App bundle")
    }

    @Test("缺圖與拼錯的 key 會被點名，解得出來的不會")
    func catalogAuditNamesMissingKeys() {
        let audit = ArtCatalogAudit(bundle: ArtTestBundle.bundle,
                                    migratedContentKeys: [ArtTestBundle.fixtureKey, "img_fixture_typo"],
                                    runtimeKeys: ["char_missing_runtime_art"])
        #expect(audit.missingKeys == ["char_missing_runtime_art", "img_fixture_typo"])
        #expect(audit.decodableKeys == [ArtTestBundle.fixtureKey])
    }
}
