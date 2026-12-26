import SwiftUI

/// 授權確認前的暫代車：SwiftUI 素色車形色塊＋車牌字。注音不疊在花背景上。
struct CarPlaceholderView: View {
    let characterID: String
    let plate: String
    var highlighted = false
    var compact = false

    var body: some View {
        VStack(spacing: compact ? 6 : 10) {
            carBody
                .frame(maxWidth: .infinity, minHeight: compact ? 56 : 88)
            Text(plate)
                .font(compact ? .title2.bold() : .title.bold())
                .foregroundStyle(Theme.ink)
                .padding(.horizontal, 16)
                .padding(.vertical, compact ? 4 : 8)
                .frame(maxWidth: .infinity)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.ink, lineWidth: 2))
        }
        .padding(compact ? 8 : 12)
        .accessibilityHidden(true)
    }

    @ViewBuilder private var carBody: some View {
        switch characterID {
        case "car_tricycle":
            tricycle
        case "car_excavator_dongdong":
            excavator
        case "car_bus_blue":
            bus
        case "car_racer_red":
            racer
        default:
            ambulance
        }
    }

    private var ambulance: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(hex: 0xF4F1EA))
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Theme.ink, lineWidth: highlighted ? 4 : 2))
            HStack(spacing: 10) {
                RoundedRectangle(cornerRadius: 6).fill(Color(hex: 0xD7263D)).frame(width: 18, height: 42)
                RoundedRectangle(cornerRadius: 6).fill(Color(hex: 0xD7263D)).frame(width: 42, height: 18)
            }
            wheels(color: Theme.ink)
        }
    }

    private var tricycle: some View {
        ZStack {
            Capsule()
                .fill(Color(hex: 0xF2C14E))
                .overlay(Capsule().stroke(Theme.ink, lineWidth: highlighted ? 4 : 2))
                .padding(.horizontal, 28)
            wheels(color: Theme.ink, spread: 70)
        }
    }

    private var excavator: some View {
        ZStack(alignment: .topTrailing) {
            RoundedRectangle(cornerRadius: 14)
                .fill(Color(hex: 0xE0A100))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(Theme.ink, lineWidth: highlighted ? 4 : 2))
            Capsule()
                .fill(Color(hex: 0x8C8475))
                .frame(width: 54, height: 12)
                .rotationEffect(.degrees(-28))
                .offset(x: 8, y: 10)
            wheels(color: Theme.ink)
        }
    }

    private var bus: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: 0x3D7CC9))
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Theme.ink, lineWidth: highlighted ? 4 : 2))
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 4).fill(Color.white.opacity(0.9)).frame(width: 22, height: 18)
                }
            }
            .offset(y: -10)
            wheels(color: Theme.ink)
        }
    }

    private var racer: some View {
        ZStack {
            Capsule()
                .fill(Color(hex: 0xD7263D))
                .overlay(Capsule().stroke(Theme.ink, lineWidth: highlighted ? 4 : 2))
            Capsule()
                .fill(Color.white.opacity(0.85))
                .frame(width: 36, height: 16)
                .offset(y: -8)
            wheels(color: Theme.ink)
        }
    }

    private func wheels(color: Color, spread: CGFloat = 86) -> some View {
        HStack {
            Circle().fill(color).frame(width: 22, height: 22)
            Spacer()
            Circle().fill(color).frame(width: 22, height: 22)
        }
        .padding(.horizontal, 22)
        .frame(width: spread + 44)
        .offset(y: 34)
    }
}

/// 二階的暫代車。聲母是車頭、韻母是車廂，形狀就分得出來，不只靠顏色；同一種車外觀完全相同。
struct MergeCarPlaceholder: View {
    enum Kind { case head, wagon }

    let kind: Kind
    let glyph: String
    var bodyHeight: CGFloat = 52

    var body: some View {
        VStack(spacing: 6) {
            Group {
                switch kind {
                case .head: head
                case .wagon: wagon
                }
            }
            .frame(maxWidth: 120)
            .frame(height: bodyHeight)
            // 車牌注音字級固定：跟著系統放大的話，「ㄨㄚ」會超出車牌。
            Text(glyph)
                .font(.custom("PingFangTC-Semibold", fixedSize: 40))
                .foregroundStyle(Theme.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.ink, lineWidth: 2))
        }
        .accessibilityHidden(true)
    }

    private var head: some View {
        VStack(spacing: 0) {
            HStack(alignment: .bottom, spacing: 0) {
                UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 4)
                    .fill(Theme.islands[0])
                    .overlay(UnevenRoundedRectangle(topLeadingRadius: 14, topTrailingRadius: 4).stroke(Theme.ink, lineWidth: 2))
                    .frame(height: bodyHeight * 0.45)
                UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8)
                    .fill(Theme.islands[0])
                    .overlay(UnevenRoundedRectangle(topLeadingRadius: 8, topTrailingRadius: 8).stroke(Theme.ink, lineWidth: 2))
                    .overlay(RoundedRectangle(cornerRadius: 3).fill(Color.white).padding(8))
                    .frame(width: 48)
            }
            wheels
        }
    }

    private var wagon: some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: 8)
                .fill(Theme.islands[1])
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Theme.ink, lineWidth: 2))
                .overlay {
                    HStack(spacing: 8) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 3).fill(Color.white)
                        }
                    }
                    .padding(8)
                }
            wheels
        }
    }

    private var wheels: some View {
        HStack {
            Circle().fill(Theme.ink)
            Spacer()
            Circle().fill(Theme.ink)
        }
        .padding(.horizontal, 14)
        .frame(height: 12)
    }
}

/// 合體後的兩台車：從左右滑到中間接起來。減少動態效果時直接接好。
struct MergedCarsView: View {
    let initial: String
    let final: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var joined = false

    var body: some View {
        HStack(spacing: 0) {
            MergeCarPlaceholder(kind: .head, glyph: initial)
                .frame(width: 124)
                .offset(x: joined || reduceMotion ? 0 : -48)
            Capsule().fill(Theme.ink)
                .frame(width: 14, height: 8)
            MergeCarPlaceholder(kind: .wagon, glyph: final)
                .frame(width: 124)
                .offset(x: joined || reduceMotion ? 0 : 48)
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.45, bounce: 0.3), value: joined)
        .onAppear { joined = true }
        .accessibilityHidden(true)
    }
}
