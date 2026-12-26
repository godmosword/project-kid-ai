import SwiftUI
import UIKit

/// 正式美術資源的中央清單與唯一載入點（Asset Catalog）。
///
/// M1 注音課程先用大字注音卡，還沒有例字圖；清單先留空，之後補圖時再列入。
/// `migrated` ＋ `pending` 必須剛好等於課程 JSON 用到的 `image` key（`AssetCatalogTests.swift` 會比對）。
enum ArtResources {
    /// 內容 JSON（`image` 欄位）用到的 key。
    enum Content {
        /// 已核准並遷移到 Asset Catalog 的 key。
        static let migrated: Set<String> = []

        /// 還沒定稿、暫時用中性色塊的 key。
        static let pending: Set<String> = [
            "car_ambulance_anan", "car_tricycle", "car_excavator_dongdong", "car_bus_blue", "car_racer_red",
            "prop_lunzi", "prop_niba", "prop_shengzi", "prop_chanzi", "prop_chedeng", "prop_huayuan",
        ]

        /// 內容用到的全部 key（已遷移＋待製作）。
        static let all: Set<String> = migrated.union(pending)
    }

    /// 不在內容 JSON 裡、執行期才會用到的圖（P2 吉祥物「點點」正面與完成慶祝歡呼姿態）。
    static let runtime: Set<String> = ["char_diandian", "char_diandian_cheer"]

    /// 由共用角色渲染負責的內容 key。注音版沒有角色渲染。
    static let roleRenderedContentKeys: Set<String> = []

    static func isRoleRendered(_ key: String) -> Bool { roleRenderedContentKeys.contains(key) }

    /// 這個內容 key 是否由 `ArtView` 直接讀正式圖：已遷移、而且不是角色渲染的 key。
    static func usesGenericImage(_ key: String, migrated: Set<String> = Content.migrated) -> Bool {
        migrated.contains(key) && !isRoleRendered(key)
    }

    /// 從 Asset Catalog 取圖；查不到就是 `nil`，由呼叫端決定退路（不顯示空白、也不顯示 key）。
    static func image(named key: String, in bundle: Bundle = .main) -> UIImage? {
        UIImage(named: key, in: bundle, compatibleWith: nil)
    }
}

/// 顯示一個素材：已遷移的 key 讀 Asset Catalog 的正式圖；找不到就畫中性色塊。
/// 有 `label` 時是一個無障礙元素；沒有就交給外層（例如選項卡）的標籤。
struct ArtView: View {
    let key: String?
    var size: CGFloat = 72
    var label: String?

    var body: some View {
        if let label {
            art.accessibilityElement().accessibilityLabel(label).accessibilityAddTraits(.isImage)
        } else {
            art.accessibilityHidden(true)
        }
    }

    @ViewBuilder private var art: some View {
        if let image = genericImage {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .clipShape(RoundedRectangle(cornerRadius: ArtView.isOpaque(image) ? 12 : 0))
                .frame(width: size, height: size)
        } else {
            RoundedRectangle(cornerRadius: 12).fill(Theme.neutralRetry).frame(width: size, height: size)
        }
    }

    private var genericImage: UIImage? {
        guard let key, ArtResources.usesGenericImage(key) else { return nil }
        return ArtResources.image(named: key)
    }

    /// 圖沒有透明度（整張都有底色）。
    static func isOpaque(_ image: UIImage) -> Bool {
        guard let alpha = image.cgImage?.alphaInfo else { return false }
        return alpha == .none || alpha == .noneSkipFirst || alpha == .noneSkipLast
    }
}

/// 編譯後的 bundle 素材完整性檢查：清單上「應該存在」的 key 是不是真的解得出來。
/// bundle 與清單都可注入，測試才能驗缺圖會被點名（正式資源還沒有時，注入清單是唯一能證明檢查有效的方式）。
struct ArtCatalogAudit {
    let bundle: Bundle
    let migratedContentKeys: Set<String>
    let runtimeKeys: Set<String>

    init(bundle: Bundle = .main,
         migratedContentKeys: Set<String> = ArtResources.Content.migrated,
         runtimeKeys: Set<String> = ArtResources.runtime) {
        self.bundle = bundle
        self.migratedContentKeys = migratedContentKeys
        self.runtimeKeys = runtimeKeys
    }

    /// 清單上解不出來的 key，排序後回傳（失敗訊息要點得出缺哪一張）。
    var missingKeys: [String] {
        migratedContentKeys.union(runtimeKeys)
            .filter { ArtResources.image(named: $0, in: bundle) == nil }
            .sorted()
    }

    /// 清單上解得出來的 key（正面確認檢查真的在解圖，不是因為清單空的才通過）。
    var decodableKeys: [String] {
        migratedContentKeys.union(runtimeKeys)
            .filter { ArtResources.image(named: $0, in: bundle) != nil }
            .sorted()
    }
}

/// 清單與內容 JSON 的對照：`migrated` ＋ `pending` 要剛好等於內容用到的 `image` key。
/// 兩邊都可注入，測試才能同時驗「現在是乾淨的」和「漏列或拼錯真的會被抓出來」。
struct ArtRegistryAudit {
    /// 內容用到、清單沒列（新 key，或清單把名字拼錯）。
    let missingFromRegistry: [String]
    /// 清單列了、內容沒用到（過期的 key，或清單把名字拼錯）。
    let notInContent: [String]

    init(contentKeys: Set<String>, registryKeys: Set<String> = ArtResources.Content.all) {
        missingFromRegistry = contentKeys.subtracting(registryKeys).sorted()
        notInContent = registryKeys.subtracting(contentKeys).sorted()
    }

    var isClean: Bool { missingFromRegistry.isEmpty && notInContent.isEmpty }
}
