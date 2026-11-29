import SwiftUI

/// Rhyme Time: hearing the sounds in words, the strongest early step toward reading. Which picture rhymes with "cat"?
/// Three pictures to pick from. (Which one starts with /s/ is Sound Spy.)
struct RhymeRound: Equatable {
    /// Words that rhyme, in groups.
    static let rhymes: [[ReadingWord]] = [
        [.init(text: "cat", picture: "cat"), .init(text: "bat", picture: "bat"), .init(text: "hat", picture: "tophat")],
        [.init(text: "dog", picture: "dog"), .init(text: "frog", picture: "frog")],
        [.init(text: "bee", picture: "bee"), .init(text: "tree", picture: "tree")],
        [.init(text: "car", picture: "car"), .init(text: "star", picture: "star")],
        [.init(text: "hen", picture: "hen"), .init(text: "pen", picture: "pen")],
        [.init(text: "fox", picture: "fox"), .init(text: "box", picture: "box")],
        [.init(text: "sun", picture: "sun"), .init(text: "bun", picture: "buns")],
        [.init(text: "house", picture: "house"), .init(text: "mouse", picture: "mouse")],
        [.init(text: "bear", picture: "bear"), .init(text: "chair", picture: "chair")],
        [.init(text: "moon", picture: "moon"), .init(text: "balloon", picture: "balloon")],
    ]

    /// The word to rhyme with.
    let target: ReadingWord
    let answer: ReadingWord
    let choices: [ReadingWord]

    var question: String { "Which one rhymes with \(target.text)?" }

    /// Said once she finds it, in Bella's voice.
    var solution: String { "\(target.text) and \(answer.text) rhyme!" }

    static func random() -> RhymeRound {
        let group = rhymes.randomElement()!.shuffled()
        let others = rhymes.filter { !$0.contains(group[0]) }.shuffled().prefix(2).map { $0.randomElement()! }
        return RhymeRound(target: group[0], answer: group[1], choices: ([group[1]] + others).shuffled())
    }
}

struct RhymeView: View {
    @Environment(\.isWide) private var isWide
    @State private var round = RhymeRound.random()
    @State private var wrongPick: ReadingWord?
    @State private var shakes = 0
    @State private var isSolved = false
    @State private var stars = 0
    @State private var cheer = ""
    @State private var cheerCount = 0
    @State private var wins = 0

    var body: some View {
        VStack(spacing: 20 * uiScale) {
            CocoSays(text: cheer, hops: cheerCount, cheers: wins, oops: shakes)

            HStack(spacing: 6 * uiScale) {
                Picture("star", size: 32 * uiScale)
                Text("\(stars)")
            }
            .font(.kid(28))
            .foregroundStyle(Color.outline)
            .contentTransition(.numericText())

            // The picture to rhyme with. Tap to hear it again.
            Button(action: ask) {
                VStack(spacing: 6 * uiScale) {
                    Picture(round.target.picture, size: 120 * uiScale * roomy(isWide))
                    Text(round.target.text).font(.kid(36))
                    Label("Listen", systemImage: "speaker.wave.2.fill").font(.kid(18)).foregroundStyle(Color.outline.opacity(0.6))
                }
                .foregroundStyle(Color.outline)
                .frame(width: 220 * uiScale * roomy(isWide), height: 230 * uiScale * roomy(isWide))
                .cartoonCard(Color(red: 1.0, green: 0.95, blue: 0.75))
            }
            .buttonStyle(SquishyButtonStyle())
            .accessibilityLabel("Rhymes with \(round.target.text)")

            Spacer()

            HStack(spacing: 16 * uiScale) {
                ForEach(round.choices, id: \.text) { choice in
                    Button { pick(choice) } label: {
                        Picture(choice.picture, size: 86 * uiScale * roomy(isWide))
                            .frame(width: 104 * uiScale * roomy(isWide), height: 104 * uiScale * roomy(isWide))
                            .cartoonCard(isSolved && choice == round.answer ? .green : .white)
                    }
                    .buttonStyle(SquishyButtonStyle())
                    .phaseAnimator([CGFloat(0), -14, 14, 0], trigger: shakes) { content, x in
                        content.offset(x: choice == wrongPick ? x : 0)
                    } animation: { _ in .linear(duration: 0.08) }
                    .accessibilityLabel(choice.text)
                }
            }
            .padding(.bottom, 40 * uiScale)
        }
        .padding(.horizontal)
        .background(Scenery(.library).ignoresSafeArea())
        .celebration(wins)
        .onAppear(perform: ask)
    }

    private func ask() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { cheer = round.question }
        cheerCount += 1
        Speaker.shared.say(round.question)
    }

    private func pick(_ choice: ReadingWord) {
        guard !isSolved else { return }
        if choice == round.answer {
            wins += 1
            let hooray = Hooray.random
            withAnimation(.spring) {
                isSolved = true
                stars += 1
                cheer = "\(round.solution.prefix(1).uppercased() + round.solution.dropFirst()) \(hooray)"
            }
            cheerCount += 1
            Speaker.shared.say(Speaker.book + round.solution, then: hooray)
            Task {
                try? await Task.sleep(for: .seconds(2.5))
                withAnimation(.spring) {
                    round = .random()
                    isSolved = false
                    wrongPick = nil
                }
                ask()
            }
        } else {
            Haptics.tap()
            wrongPick = choice
            shakes += 1
            withAnimation { cheer = "Hee hee, that's a \(choice.text)! Try again!" }
            Speaker.shared.say("Hee hee, that's a \(choice.text)!")
        }
    }
}

#Preview {
    NavigationStack { RhymeView() }
}
