import SwiftUI

/// Clap It: hearing the parts of words, the step before hearing single sounds. Clap the beats in a word, each lighting
/// up as she claps (ba-na-na is three claps). (Putting single sounds together, c… a… t, is in Read now.)
enum ClapIt {
    struct Word: Equatable {
        let text: String
        let picture: String
        /// Each beat as it's said (IPA, recorded as "sound:" lines) and as it's written under the dots.
        let beats: [String]
        let spelled: [String]
    }

    static let words: [Word] = [
        Word(text: "banana", picture: "banana", beats: ["bə", "næ", "nə"], spelled: ["ba", "na", "na"]),
        Word(text: "apple", picture: "apple", beats: ["æ", "pəl"], spelled: ["ap", "ple"]),
        Word(text: "butterfly", picture: "butterfly", beats: ["bʌ", "tɚ", "flaɪ"], spelled: ["but", "ter", "fly"]),
        Word(text: "elephant", picture: "elephant", beats: ["ɛ", "lə", "fənt"], spelled: ["el", "e", "phant"]),
        Word(text: "octopus", picture: "octopus", beats: ["ɑk", "tə", "pʊs"], spelled: ["oc", "to", "pus"]),
        Word(text: "umbrella", picture: "umbrella", beats: ["ʌm", "bɹɛ", "lə"], spelled: ["um", "brel", "la"]),
        Word(text: "rabbit", picture: "rabbit", beats: ["ɹæ", "bɪt"], spelled: ["rab", "bit"]),
        Word(text: "penguin", picture: "penguin", beats: ["pɛŋ", "ɡwɪn"], spelled: ["pen", "guin"]),
        Word(text: "pizza", picture: "pizza", beats: ["pit", "sə"], spelled: ["piz", "za"]),
        Word(text: "turtle", picture: "turtle", beats: ["tɝ", "təl"], spelled: ["tur", "tle"]),
        Word(text: "zebra", picture: "zebra", beats: ["zi", "bɹə"], spelled: ["ze", "bra"]),
        Word(text: "avocado", picture: "avocado", beats: ["æ", "və", "kɑ", "doʊ"], spelled: ["av", "o", "ca", "do"]),
        Word(text: "strawberry", picture: "strawberry", beats: ["stɹɔ", "bɛ", "ɹi"], spelled: ["straw", "ber", "ry"]),
        Word(text: "ladybug", picture: "ladybug", beats: ["leɪ", "di", "bʌɡ"], spelled: ["la", "dy", "bug"]),
        Word(text: "cupcake", picture: "cupcake", beats: ["kʌp", "keɪk"], spelled: ["cup", "cake"]),
        Word(text: "rainbow", picture: "rainbow", beats: ["ɹeɪn", "boʊ"], spelled: ["rain", "bow"]),
        Word(text: "flower", picture: "flower", beats: ["flaʊ", "ɚ"], spelled: ["flow", "er"]),
        Word(text: "dog", picture: "dog", beats: ["dɔɡ"], spelled: ["dog"]),
        Word(text: "sun", picture: "sun", beats: ["sʌn"], spelled: ["sun"]),
        Word(text: "fish", picture: "fish", beats: ["fɪʃ"], spelled: ["fish"]),
        Word(text: "kite", picture: "kite", beats: ["kaɪt"], spelled: ["kite"]),
    ]

    /// A color for each beat as it lights up.
    static let colors = [Color(red: 0.95, green: 0.39, blue: 0.37), Color(red: 1.0, green: 0.68, blue: 0.2),
                         Color(red: 0.45, green: 0.72, blue: 0.42), Color(red: 0.36, green: 0.61, blue: 0.84)]
}

struct ClapView: View {
    @Environment(\.isWide) private var isWide
    @State private var word = Practice.pick(ClapIt.words, key: { "clap:" + $0.text })!
    /// Beats clapped so far: each clap lights the next one.
    @State private var claps = 0
    @State private var solved = false
    @State private var cheer = ""
    @State private var cheerCount = 0
    @State private var wins = 0

    var body: some View {
        VStack(spacing: 16 * uiScale) {
            CocoSays(text: cheer, hops: cheerCount, cheers: wins)
            clapRound
        }
        .padding([.horizontal, .bottom])
        .background(Scenery(.classroom).ignoresSafeArea())
        .celebration(wins)
        .onAppear(perform: startClap)
    }

    // MARK: Clap the beats

    private var clapRound: some View {
        VStack(spacing: 18 * uiScale) {
            Button { Speaker.shared.say(Speaker.book + word.text) } label: {
                // Smaller on an iPad held sideways, so the clap button fits under the beats
                Picture(word.picture, size: 190 * uiScale * (isWide ? 0.85 : roomy(isWide)))
                    .padding(16 * uiScale)
                    .cartoonCard(.white, cornerRadius: 36 * uiScale)
            }
            .buttonStyle(SquishyButtonStyle())
            .accessibilityLabel("Hear the word")

            // The word in beats, faded until she claps them: each clap lights the next one in its own color.
            HStack(spacing: 8 * uiScale) {
                ForEach(word.spelled.indices, id: \.self) { index in
                    let lit = index < claps
                    if index > 0 {
                        // A little dot between beats: ba · na · na
                        Circle().fill(Color.outline.opacity(index < claps ? 0.8 : 0.3)).frame(width: 9 * uiScale, height: 9 * uiScale)
                    }
                    Text(word.spelled[index])
                        .font(.kid(34))
                        .fixedSize()  // never "str…": the whole beat, always
                        .foregroundStyle(lit ? .white : Color.outline.opacity(0.35))
                        .padding(.horizontal, 16 * uiScale)
                        .frame(minWidth: 58 * uiScale, minHeight: 64 * uiScale)
                        .cartoonCard(lit ? ClapIt.colors[index % ClapIt.colors.count] : .white.opacity(0.7), cornerRadius: 20 * uiScale)
                        .scaleEffect(index == claps - 1 && !solved ? 1.15 : 1)
                }
            }
            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: claps)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(word.text): \(word.spelled.joined(separator: " "))")

            Spacer(minLength: 0)

            Button(action: clap) {
                Image(systemName: "hands.clap.fill")
                    .font(.system(size: 64 * uiScale, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 150 * uiScale, height: 150 * uiScale)
                    .cartoonCard(Color(red: 0.62, green: 0.45, blue: 0.9), cornerRadius: 75 * uiScale)
            }
            .buttonStyle(SquishyButtonStyle())
            .disabled(solved)
            .accessibilityLabel("Clap")
            .accessibilityIdentifier("Clap")
        }
    }

    private func startClap() {
        withAnimation(.spring) {
            claps = 0
            solved = false
        }
        say(Speaker.book + word.text, then: "Clap the beats!", shown: "\(word.text.capitalized)! Clap the beats!")
    }

    /// Lights the next beat and says it; the last one finishes the word.
    private func clap() {
        guard !solved, claps < word.beats.count else { return }
        Haptics.tap()
        Speaker.shared.say(word.spelled[claps], ipa: word.beats[claps])
        claps += 1
        guard claps == word.beats.count else { return }
        wins += 1
        withAnimation(.spring) { solved = true }
        let hooray = Hooray.random
        show("\(word.spelled.joined(separator: "-").capitalized)! \(word.beats.count) \(word.beats.count == 1 ? "clap" : "claps")! \(hooray)")
        Task {
            await Speaker.shared.finishSpeaking()  // the last beat
            Haptics.success()
            Speaker.shared.say(Speaker.book + word.text, then: hooray)
            try? await Task.sleep(for: .seconds(3))
            word = Practice.pick(ClapIt.words.filter { $0 != word }, key: { "clap:" + $0.text })!
            startClap()
        }
    }

    // MARK: Coco

    private func show(_ text: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { cheer = text }
        cheerCount += 1
    }

    private func say(_ text: String, then next: String? = nil, shown: String) {
        show(shown)
        if let next { Speaker.shared.say(text, then: next) } else { Speaker.shared.say(text) }
    }
}

#Preview {
    NavigationStack { ClapView() }
}
