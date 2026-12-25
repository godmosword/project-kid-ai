import SwiftUI

/// 完成一課：星星與正向鼓勵，再回地圖或課程列表。
struct CelebrationView: View {
    let stars: Int
    let title: String
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 16) {
            DianDian(pose: .cheer, size: 128)
                .scaleEffect(appeared && !reduceMotion ? 1 : 0.85)
                .animation(reduceMotion ? nil : .spring(duration: 0.45), value: appeared)
                .accessibilityHidden(true)
            Text("太棒了")
                .font(.largeTitle.bold())
                .foregroundStyle(Theme.ink)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 12) {
                ForEach(0..<3, id: \.self) { index in
                    Image(systemName: index < stars ? "star.fill" : "star")
                        .font(.system(size: 44))
                        .foregroundStyle(index < stars ? Theme.islands[0] : Theme.cardStroke)
                        .scaleEffect(appeared && !reduceMotion ? 1 : 0.6)
                        .animation(reduceMotion ? nil : .spring(duration: 0.45).delay(Double(index) * 0.08), value: appeared)
                }
            }
            .accessibilityLabel("得到 \(stars) 顆星")
            .accessibilityIdentifier("lesson.stars")
            Text(title)
                .font(.title2.bold())
                .foregroundStyle(Theme.inkSecondary)
            SpeechBubble(text: "這一課完成了", showMascot: false)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .accessibilityIdentifier("lesson.celebrate")
        .onAppear { appeared = true }
    }
}
