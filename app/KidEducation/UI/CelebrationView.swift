import SwiftUI

/// 完成一局：本集車車、星星與正向鼓勵。點點不再出現。
struct CelebrationView: View {
    let stars: Int
    let title: String
    var cheerText = "這一局完成了"
    var carID: String = "car_ambulance_anan"
    var plate: String = "救護車"
    /// 有值時改放合體的車（車頭、車廂的注音），不放 `carID`。
    var mergedPlates: (initial: String, final: String)?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false

    var body: some View {
        VStack(spacing: 16) {
            Group {
                if let mergedPlates {
                    MergedCarsView(initial: mergedPlates.initial, final: mergedPlates.final)
                } else {
                    CarPlaceholderView(characterID: carID, plate: plate, highlighted: true)
                }
            }
                .frame(height: 140)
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
                        .foregroundStyle(index < stars ? Theme.accent : Theme.cardStroke)
                        .scaleEffect(appeared && !reduceMotion ? 1 : 0.6)
                        .animation(reduceMotion ? nil : .spring(duration: 0.45).delay(Double(index) * 0.08), value: appeared)
                }
            }
            .accessibilityLabel("得到 \(stars) 顆星")
            .accessibilityIdentifier("lesson.stars")
            Text(title)
                .font(.title2.bold())
                .foregroundStyle(Theme.ink)
            SpeechBubble(text: cheerText, showMascot: false)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .accessibilityIdentifier("lesson.celebrate")
        .onAppear { appeared = true }
    }
}
