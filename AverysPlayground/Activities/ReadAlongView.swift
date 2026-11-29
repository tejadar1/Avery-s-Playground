import SwiftUI

/// Read: Coco reads a short everyday phrase first ("I see a cat."), lighting up each word as she says it. Then it's
/// the child's turn: she slides Coco's tab along under the words, and each word is read aloud as her finger reaches
/// it, so even a child who can't read yet is reading along. The picture is a clue the whole time; tap any word to
/// hear it again. At the end the whole sentence is read and the picture bounces.
enum ReadAlong {
    struct Sentence: Equatable {
        let text: String
        let picture: String

        var words: [String] { text.split(separator: " ").map(String.init) }
    }

    /// Everyday phrases built from the first words children learn to read (I, see, like, look, my, go, love...),
    /// each with a picture.
    static let sentences = [
        Sentence(text: "I see a cat.", picture: "cat"),
        Sentence(text: "Look at me!", picture: "crocodile"),
        Sentence(text: "I like the sun.", picture: "sun"),
        Sentence(text: "I can hop.", picture: "frog"),
        Sentence(text: "Here is my dog.", picture: "dog"),
        Sentence(text: "We like to play.", picture: "ball"),
        Sentence(text: "I love you.", picture: "heart"),
        Sentence(text: "What is this? A box!", picture: "box"),
        Sentence(text: "Go to bed.", picture: "bed"),
        Sentence(text: "I am happy.", picture: "face-happy"),
        Sentence(text: "Mom and Dad hug me.", picture: "hug"),
        Sentence(text: "Good night, moon.", picture: "moon"),
    ]

    /// The word without its punctuation, lowercased: how it's recorded and looked up.
    static func bare(_ word: String) -> String { word.lowercased().filter(\.isLetter) }
}

struct ReadAlongView: View {
    @Environment(\.isWide) private var isWide
    @AppStorage("readAlongNext") private var next = 0
    @State private var sentence = ReadAlong.sentences[0]
    /// The word she's on; past the last word means she's read it all.
    @State private var at = 0
    /// Coco reads it first, lighting up the word she's reading; then it's the child's turn.
    @State private var listening = true
    @State private var reading: Int?
    /// Where each word sits in the sentence card, so sliding along finds them.
    @State private var frames: [Int: CGRect] = [:]
    @State private var reader: Task<Void, Never>?
    @State private var cheer = ""
    @State private var cheerCount = 0
    @State private var wins = 0
    /// Taps on each word, so the one she touched bounces.
    @State private var pokes: [Int: Int] = [:]

    private var done: Bool { at >= sentence.words.count }

    var body: some View {
        VStack(spacing: 16 * uiScale) {
            CocoSays(text: cheer, hops: cheerCount, cheers: wins)

            // The picture is a clue to what the words say
            Picture(sentence.picture, size: 150 * uiScale * roomy(isWide))
                .boing(wins)
                .frame(width: 190 * uiScale * roomy(isWide), height: 170 * uiScale * roomy(isWide))
                .cartoonCard(.white, cornerRadius: 30 * uiScale)

            Spacer(minLength: 0)

            FlowLayout(spacing: 22 * uiScale, lineSpacing: 18 * uiScale) {
                ForEach(Array(sentence.words.enumerated()), id: \.offset) { index, word in
                    wordView(word, index: index)
                }
            }
            .padding(24 * uiScale)
            .frame(maxWidth: .infinity)
            .coordinateSpace(.named("sentence"))
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 8, coordinateSpace: .named("sentence")).onChanged { slide(to: $0.location) })
            .cartoonCard(Color(red: 1.0, green: 0.98, blue: 0.93), cornerRadius: 30 * uiScale)

            Spacer(minLength: 0)
        }
        .padding([.horizontal, .bottom])
        .background(Scenery(.library).ignoresSafeArea())
        .celebration(wins)
        .onAppear { start(ReadAlong.sentences[next % ReadAlong.sentences.count]) }
        .onDisappear { reader?.cancel() }
    }

    /// One word with its bar under it, lit up while Coco reads it, and Coco's tab under it when it's next.
    private func wordView(_ word: String, index: Int) -> some View {
        let read = index < at, here = index == at && !listening, said = index == reading
        return VStack(spacing: 6 * uiScale) {
            Text(word)
                .font(.kid(44))
                .foregroundStyle(read || here || said ? Color.outline : Color.outline.opacity(0.4))
                .padding(.horizontal, 6 * uiScale)
                .background(RoundedRectangle(cornerRadius: 12 * uiScale).fill(Color(red: 1.0, green: 0.85, blue: 0.4).opacity(said ? 0.8 : 0)))
                .contentShape(Rectangle())
                .onTapGesture { pokes[index, default: 0] += 1; help(with: word) }
                .boing(pokes[index, default: 0])
                .accessibilityLabel(word)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { help(with: word) }
            // The bar under the word: filled once she's read it
            Capsule()
                .fill(read ? Color(red: 0.36, green: 0.4, blue: 0.75) : here ? Color(red: 1.0, green: 0.75, blue: 0.3) : Color.outline.opacity(0.12))
                .frame(height: 10 * uiScale)
            // Coco's tab under the word she's on: slide it along, or tap it
            if here { tab } else { tab.hidden() }  // keeps its space; hidden ones aren't buttons, even to VoiceOver
        }
        .fixedSize()
        .onGeometryChange(for: CGRect.self) { $0.frame(in: .named("sentence")) } action: { frames[index] = $0 }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: at)
    }

    private var tab: some View {
        Picture("crocodile", size: 36 * uiScale)
            .padding(.horizontal, 14 * uiScale)
            .padding(.vertical, 6 * uiScale)
            .cartoonCard(.white, cornerRadius: 18 * uiScale)
            .onTapGesture(perform: advance)
            .accessibilityLabel("Next word")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { advance() }
    }

    private func start(_ new: ReadAlong.Sentence) {
        reader?.cancel()
        withAnimation(.spring) {
            sentence = new
            at = 0
            listening = true
            reading = nil
        }
        reader = Task { await readFirst() }
    }

    /// Coco reads the sentence word by word, lighting each one up, then hands it over.
    private func readFirst() async {
        say("Listen! I'll read it first.")
        await Speaker.shared.finishSpeaking()
        for (index, word) in sentence.words.enumerated() {
            guard !Task.isCancelled else { return }
            withAnimation(.spring(response: 0.25)) { reading = index }
            Speaker.shared.say(Speaker.book + ReadAlong.bare(word))
            await Speaker.shared.finishSpeaking()
            try? await Task.sleep(for: .seconds(0.25))
        }
        guard !Task.isCancelled else { return }
        withAnimation(.spring) {
            reading = nil
            listening = false
        }
        say("Your turn! Slide me under the words.")
    }

    /// Her finger has slid along to the next word: it's read.
    private func slide(to point: CGPoint) {
        guard !listening, !done, let word = frames[at] else { return }
        if point.x >= word.minX - 10, point.y > word.minY - 40, point.y < word.maxY + 40 { advance() }
    }

    /// The next word is read aloud, and after the last, the whole sentence.
    private func advance() {
        guard !listening, !done else { return }
        Haptics.tap()
        Speaker.shared.say(Speaker.book + ReadAlong.bare(sentence.words[at]))
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { at += 1 }
        if done { finish() }
    }

    private func finish() {
        wins += 1
        Sounds.shared.play(.sparkle)
        let hooray = Hooray.random
        reader = Task {
            await Speaker.shared.finishSpeaking()
            guard !Task.isCancelled else { return }
            show("\(sentence.text) \(hooray)")
            Speaker.shared.say(Speaker.book + sentence.text, then: hooray)
            try? await Task.sleep(for: .seconds(4))
            await Speaker.shared.finishSpeaking()
            guard !Task.isCancelled else { return }
            next += 1
            start(ReadAlong.sentences[next % ReadAlong.sentences.count])
        }
    }

    /// A word she wants to hear again.
    private func help(with word: String) {
        Haptics.tap()
        Speaker.shared.say(Speaker.book + ReadAlong.bare(word))
    }

    private func show(_ text: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { cheer = text }
        cheerCount += 1
    }

    private func say(_ text: String) {
        show(text)
        Speaker.shared.say(text)
    }
}

#Preview {
    NavigationStack { ReadAlongView() }
}
