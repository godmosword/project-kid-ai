import SwiftUI

/// 地圖首頁：L1–L4 四個關卡區，顯示真實星星與解鎖。入口已改成車車流程，畫面暫留。
struct MapView: View {
    let model: AppModel

    var body: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 8)
            ForEach(Array(model.levels.enumerated()), id: \.element.levelID) { index, level in
                island(index, level)
                    .frame(maxWidth: .infinity, alignment: index.isMultiple(of: 2) ? .leading : .trailing)
            }
            Spacer(minLength: 8)
            SpeechBubble(text: Self.question)
        }
        .padding(24)
        .frame(maxWidth: 700)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg.ignoresSafeArea())
        .task { await model.narrator.speak([SpeechLine(text: Self.question, role: .narrator)], userInitiated: false) { _ in } }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("map.home")
    }

    static let question = "我們來學注音吧"

    private func island(_ index: Int, _ level: ZhuyinLevel) -> some View {
        let playable = model.isPlayable(level)
        let stars = model.progress.stars(for: level)
        let done = model.progress.isLevelCompleted(level)
        let name = Theme.islandNames[index % Theme.islandNames.count]
        return Button { model.open(level) } label: {
            HStack(spacing: 10) {
                Image(systemName: playable ? Theme.islandIcons[index % Theme.islandIcons.count] : "lock.fill")
                VStack(alignment: .leading, spacing: 4) {
                    Text(name)
                    if playable {
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { star in
                                Image(systemName: star < stars ? "star.fill" : "star")
                                    .font(.caption)
                            }
                            Text("\(model.progress.completedLessonCount(in: level))/\(level.lessons.count)")
                                .font(.caption.bold())
                        }
                    }
                }
                if done { Image(systemName: "checkmark.circle.fill") }
            }
            .font(.title2.bold())
            .foregroundStyle(Theme.ink)
            .padding(.horizontal, 24)
            .frame(minHeight: 80)
            .background(Theme.islands[index % Theme.islands.count], in: Capsule())
            .opacity(playable ? 1 : 0.5)
        }
        .buttonStyle(.plain)
        .disabled(!playable)
        .accessibilityLabel(playable ? "\(name)，\(stars) 顆星" : "\(name)，還沒開放")
        .accessibilityIdentifier("map.island.\(index)")
    }
}

/// 某一級的課程列表：大按鈕、短標題，點進去開始上課。
struct LessonListView: View {
    let model: AppModel
    let level: ZhuyinLevel

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                HoldToExitButton(action: model.closeLevel)
                    .accessibilityIdentifier("unit.exit")
                Spacer()
                Text(Theme.islandNames[max(0, level.level - 1)])
                    .font(.title.bold())
                    .foregroundStyle(Theme.ink)
                Spacer()
                Color.clear.frame(width: Theme.touch, height: Theme.touch)
            }
            .padding(.horizontal, 16)
            ScrollView {
                VStack(spacing: 12) {
                    ForEach(Array(level.lessons.enumerated()), id: \.element.id) { index, lesson in
                        Button { model.openLesson(lesson) } label: {
                            HStack {
                                Text(lesson.title)
                                    .font(Theme.zhuyinFont(size: 28))
                                    .foregroundStyle(Theme.ink)
                                Spacer()
                                stars(model.progress.stars(for: lesson.id))
                                if model.progress.isCompleted(lesson.id) {
                                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Theme.action)
                                }
                            }
                            .padding(18)
                            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
                            .background(Theme.surface, in: RoundedRectangle(cornerRadius: Theme.cardRadius))
                            .overlay(RoundedRectangle(cornerRadius: Theme.cardRadius).stroke(Theme.cardStroke, lineWidth: 2))
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("lesson.\(index)")
                        .accessibilityValue(model.progress.isCompleted(lesson.id) ? "已完成" : "未完成")
                    }
                }
                .padding(20)
            }
            SpeechBubble(text: "選一課開始玩")
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
        .background(Theme.bg.ignoresSafeArea())
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("level.lessons")
    }

    private func stars(_ count: Int) -> some View {
        HStack(spacing: 2) {
            ForEach(0..<3, id: \.self) { index in
                Image(systemName: index < count ? "star.fill" : "star")
                    .foregroundStyle(index < count ? Theme.islands[0] : Theme.cardStroke)
            }
        }
        .accessibilityHidden(true)
    }
}
