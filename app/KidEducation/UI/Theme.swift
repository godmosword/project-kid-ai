import SwiftUI

/// 對應 design/tokens/kideducation.tokens.json（改值時兩邊一起改）。
enum Theme {
    static let bg = Color(hex: 0xFFFDF7)
    static let surface = Color.white
    static let ink = Color(hex: 0x2D2A26)
    /// 暖橘對比只有約 3.16:1，只能用在很大的字。
    static let accent = Color(hex: 0xE86A33)
    static let inkSecondary = Color(hex: 0x5C5C7A)
    static let action = Color(hex: 0x1A7A4B)
    static let neutralRetry = Color(hex: 0xE9E4DA)
    static let cardStroke = Color(hex: 0x8C8475)
    static let speaking = Color(hex: 0xFFE9A8)
    static let diandian = Color(hex: 0xF2877A)
    static let ai = Color(hex: 0x1E6FC2)
    static let parent = Color(hex: 0x3D4A5C)

    static let islands: [Color] = [Color(hex: 0xF5B82E), Color(hex: 0x3BAA6E), Color(hex: 0xF08A3C), Color(hex: 0xA98BF0)]
    static let islandIcons = ["book.fill", "waveform", "square.grid.3x3.fill", "flag.checkered"]

    /// 注音符號要走支援注音的中文字型，避免模擬器或缺字時畫成方框。
    static func zhuyinFont(size: CGFloat, weight: Font.Weight = .bold) -> Font {
        .custom("PingFangTC-Semibold", size: size).weight(weight)
    }
    static let islandNames = ["符號認讀", "聲調結合", "拼讀練習", "聽音闖關"]

    /// 兒童可點物件最小 60pt、選項卡最小 140pt。注音符號用更大的字級。
    static let touch: CGFloat = 60
    static let optionCard: CGFloat = 140
    static let cardRadius: CGFloat = 20
    static let buttonRadius: CGFloat = 28
    static let zhuyinCard: CGFloat = 96
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}

extension EnvironmentValues {
    /// 內容區可用的寬度（畫面寬度扣掉左右留白，最多 700），由單元畫面提供。
    @Entry var contentWidth: CGFloat = 335
}
