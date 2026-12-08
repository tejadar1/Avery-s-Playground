import SwiftUI

/// Read: Coco reads a short everyday phrase first ("I see a cat."), lighting up each word as she says it. Then it's
/// the child's turn: she slides her finger along under the words like a reading pointer. The bar fills under her
/// finger and the word is sounded out as she goes, c... a... t..., then said whole, cat!, so she can say it along.
/// Words to know by heart (the, see, I) can't be sounded out, so they're said whole as her finger starts them, and
/// their bar is orange from the start. Coco's tab rides under her finger, like Reading.com's read-along.
/// The picture is a clue the whole time; tap any word to hear it again.
enum ReadAlong {
    struct Sentence: Equatable {
        let text: String
        let picture: String

        var words: [String] { text.split(separator: " ").map(String.init) }
    }

    /// A ladder of sentences, each level a little longer: three words, then four or five, then her name and her
    /// favorite things, then two-sentence stories. Every word is one she can sound out (cat, fox, swim) or a word to
    /// know by heart (the, is, oh). {name} is her name.
    static let levels: [[Sentence]] = [
        [
            Sentence(text: "I see a cat.", picture: "cat"),
            Sentence(text: "I can hop.", picture: "frog"),
            Sentence(text: "Look at me!", picture: "crocodile"),
            Sentence(text: "I see a pig.", picture: "pig"),
            Sentence(text: "I love you.", picture: "heart"),
            Sentence(text: "I see a hen.", picture: "hen"),
            Sentence(text: "Go to bed.", picture: "bed"),
            Sentence(text: "I see a bus.", picture: "bus"),
            Sentence(text: "I am happy.", picture: "face-happy"),
        ],
        [
            Sentence(text: "I like the sun.", picture: "sun"),
            Sentence(text: "Here is my dog.", picture: "dog"),
            Sentence(text: "The fox is in the box.", picture: "fox"),
            Sentence(text: "We like to play.", picture: "ball"),
            Sentence(text: "A bug is on the rug.", picture: "ladybug"),
            Sentence(text: "What is this? A box!", picture: "box"),
            Sentence(text: "The hen has an egg.", picture: "egg"),
            Sentence(text: "Mom and Dad hug me.", picture: "hug"),
            Sentence(text: "I can see a fish.", picture: "fish"),
            Sentence(text: "Good night, moon.", picture: "moon"),
        ],
        [
            Sentence(text: "{name} can hop and run!", picture: "avery"),
            Sentence(text: "Coco is a big croc.", picture: "crocodile"),
            Sentence(text: "Mochi can run fast.", picture: "dog"),
            Sentence(text: "{name} has a pink bag.", picture: "purse"),
            Sentence(text: "Mochi sits on the mat.", picture: "dog"),
            Sentence(text: "Coco and {name} sing a song.", picture: "note"),
        ],
        [
            Sentence(text: "The frog can hop. Hop, frog, hop!", picture: "frog"),
            Sentence(text: "I see a fish. It is red!", picture: "fish"),
            Sentence(text: "Look at the duck! It can swim.", picture: "duck"),
            Sentence(text: "The sun is up. Get up, {name}!", picture: "sunrise"),
            Sentence(text: "A bug is on my hand. Hi, bug!", picture: "ladybug"),
            Sentence(text: "The pig is in the mud. Oh no, pig!", picture: "mud"),
        ],
    ]

    /// Every sentence, all levels.
    static var sentences: [Sentence] { levels.flatMap { $0 } }

    /// The sentence with her name in it.
    static func named(_ sentence: Sentence, _ name: String) -> Sentence {
        Sentence(text: sentence.text.replacingOccurrences(of: "{name}", with: name), picture: sentence.picture)
    }

    /// After a sentence: one she read mostly herself counts toward the next level (four move her up); one where she
    /// needed help on more than half the words counts toward an easier one (two in a row move her down).
    static func step(level: Int, easy: Int, hard: Int, helped: Int, words: Int) -> (level: Int, easy: Int, hard: Int) {
        if helped * 2 > words {
            return hard + 1 >= 2 && level > 0 ? (level - 1, 0, 0) : (level, 0, hard + 1)
        }
        return easy + 1 >= 4 && level < levels.count - 1 ? (level + 1, 0, 0) : (level, easy + 1, 0)
    }

    /// Words to know by heart: the common ones that don't sound out letter by letter.
    static let heartWords: Set<String> = ["the", "a", "i", "is", "see", "like", "to", "look", "me", "my", "we", "play", "here",
                                         "go", "you", "love", "what", "good", "night", "moon", "happy", "hi", "oh", "no"]
    /// Names are said whole, never sounded out.
    static let names: Set<String> = ["coco", "mochi", "avery"]

    static func isHeart(_ word: String, name: String) -> Bool {
        let plain = bare(word)
        return heartWords.contains(plain) || names.contains(plain) || plain == bare(name)
    }
    /// Two letters that make one sound, and that sound (IPA, recorded as "sound:" lines like the letters').
    static let digraphs: [String: String] = ["sh": "ʃ", "ch": "tʃ", "th": "θ", "ck": "k", "ll": "l", "ss": "s", "ff": "f", "ng": "ŋ"]

    /// The word without its punctuation, lowercased: how it's recorded and looked up.
    static func bare(_ word: String) -> String { word.lowercased().filter(\.isLetter) }

    /// The word split into its sounds: "fish" is f, i, sh.
    static func sounds(of word: String) -> [String] {
        var units: [String] = []
        var rest = Substring(word.filter(\.isLetter))
        while !rest.isEmpty {
            let two = String(rest.prefix(2)).lowercased()
            let take = rest.count >= 2 && digraphs[two] != nil ? 2 : 1
            units.append(String(rest.prefix(take)))
            rest = rest.dropFirst(take)
        }
        return units
    }

    /// How many of a word's sounds a finger has reached, a share `along` of the way under it. A sound plays once the
    /// finger is a little way into its letters.
    static func soundsReached(_ sounds: [String], along: CGFloat) -> Int {
        let total = CGFloat(sounds.reduce(0) { $0 + $1.count })
        var reached = 0, before = 0
        for sound in sounds {
            guard along >= (CGFloat(before) + 0.3) / total else { break }
            reached += 1
            before += sound.count
        }
        return reached
    }
}

struct ReadAlongView: View {
    @Environment(\.isWide) private var isWide
    @AppStorage("readAlongNext") private var next = 0
    /// Her level on the ladder, and how many sentences in a row went easily or needed a lot of help.
    @AppStorage("readLevel") private var level = 0
    @AppStorage("readEasy") private var easy = 0
    @AppStorage("readHard") private var hard = 0
    /// The words she needed help on in this sentence: tapped to hear, or skipped with Coco's tab.
    @State private var helped: Set<Int> = []
    @State private var sentence = ReadAlong.sentences[0]
    /// The word she's on; past the last word means she's read it all.
    @State private var at = 0
    /// Coco reads it first, lighting up the word she's reading; then it's the child's turn.
    @State private var listening = true
    @State private var reading: Int?
    /// Where each word sits in the sentence card, so sliding along finds them.
    @State private var frames: [Int: CGRect] = [:]
    /// How far her finger is along the word she's on (0 to 1), and how many of its sounds have played.
    @State private var progress: CGFloat = 0
    @State private var soundsSaid = 0
    /// Where her finger is while she slides: Coco's tab rides along under it, like a reading pointer.
    @State private var finger: CGPoint?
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

            FlowLayout(spacing: 14 * uiScale, lineSpacing: 18 * uiScale) {
                ForEach(Array(sentence.words.enumerated()), id: \.offset) { index, word in
                    wordView(word, index: index)
                }
            }
            .padding(24 * uiScale)
            .frame(maxWidth: .infinity)
            .coordinateSpace(.named("sentence"))
            .overlay(alignment: .topLeading) {
                // Coco's tab under the word she's on, riding along under her finger as she slides
                if !listening, !done, let box = frames[at] {
                    tab.position(x: max(finger?.x ?? 0, box.minX + 32 * uiScale), y: box.maxY - 24 * uiScale)
                        .animation(.interactiveSpring(response: 0.25, dampingFraction: 0.8), value: finger)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: at)
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 8, coordinateSpace: .named("sentence"))
                    .onChanged { drag in
                        finger = drag.location
                        slide(to: drag.location)
                    }
                    .onEnded { _ in finger = nil }
            )
            .cartoonCard(Color(red: 1.0, green: 0.98, blue: 0.93), cornerRadius: 30 * uiScale)

            Spacer(minLength: 0)
        }
        .padding([.horizontal, .bottom])
        .background(Scenery(.library).ignoresSafeArea())
        .celebration(wins)
        .onAppear { start(current) }
        .onDisappear { reader?.cancel() }
    }

    /// One word: its sounds light up as they're said, its bar fills under her finger, and Coco's tab sits under the
    /// word she's on.
    private func wordView(_ word: String, index: Int) -> some View {
        let read = index < at, here = index == at && !listening, said = index == reading
        let sounds = ReadAlong.sounds(of: word)
        let lit = read || said ? sounds.count : here ? soundsSaid : 0
        let fill: CGFloat = read ? 1 : here ? progress : 0
        // A word to know by heart has an orange bar from the start, so it's clear it isn't sounded out (like of in Reading.com)
        let heart = ReadAlong.isHeart(word, name: Kid.name)
        let orange = Color(red: 1.0, green: 0.62, blue: 0.22), blue = Color(red: 0.36, green: 0.4, blue: 0.75)
        return VStack(spacing: 6 * uiScale) {
            HStack(spacing: 0) {
                ForEach(Array(sounds.enumerated()), id: \.offset) { n, sound in
                    Text(sound).foregroundStyle(n < lit ? Color.outline : Color.outline.opacity(0.4))
                }
                Text(word.filter { !$0.isLetter }).foregroundStyle(read ? Color.outline : Color.outline.opacity(0.4))
            }
            .font(.kid(38))  // "I see a cat." fits on one line on a phone
            .padding(.horizontal, 6 * uiScale)
            .background(RoundedRectangle(cornerRadius: 12 * uiScale).fill(Color(red: 1.0, green: 0.85, blue: 0.4).opacity(said ? 0.8 : 0)))
            .contentShape(Rectangle())
            .onTapGesture { pokes[index, default: 0] += 1; help(with: word, at: index) }
            .boing(pokes[index, default: 0])
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(word)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { help(with: word, at: index) }
            // The bar fills under her finger as she slides along the word
            Capsule()
                .fill(heart ? orange.opacity(0.35) : Color.outline.opacity(0.12))
                .overlay(alignment: .leading) {
                    GeometryReader { bar in
                        Capsule()
                            .fill(heart ? orange : blue)
                            .frame(width: max(bar.size.height, bar.size.width * fill))
                            .opacity(fill > 0 ? 1 : 0)
                    }
                }
                .frame(height: 12 * uiScale)
            // Room for Coco's tab under every word, so the lines don't jump as it moves (the tab itself rides on top)
            tab.hidden()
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
            .onTapGesture { wordDone(tapped: true) }
            .accessibilityLabel("Next word")
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { wordDone() }
    }

    /// The sentence to read now: the next one on her level.
    private var current: ReadAlong.Sentence {
        let sentences = ReadAlong.levels[min(level, ReadAlong.levels.count - 1)]
        return ReadAlong.named(sentences[next % sentences.count], Kid.name)
    }

    private func start(_ new: ReadAlong.Sentence) {
        reader?.cancel()
        withAnimation(.spring) {
            helped = []
            sentence = new
            at = 0
            progress = 0
            soundsSaid = 0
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
        say("Your turn! Slide your finger under the words and say them with me.")
    }

    /// Her finger slides along under the word she's on: the bar follows it, each sound plays as her finger reaches its
    /// letters, and at the end of the word it's said whole. Only forward, one word at a time.
    private func slide(to point: CGPoint) {
        guard !listening, !done, let box = frames[at], point.y > box.minY - 40, point.y < box.maxY + 60 else { return }
        let along = min(max((point.x - box.minX) / box.width, 0), 1)
        guard along > progress else { return }
        progress = along
        let word = sentence.words[at], sounds = ReadAlong.sounds(of: word)
        if ReadAlong.isHeart(word, name: Kid.name) {
            // A word to know by heart is said whole as her finger starts it
            if soundsSaid == 0, along > 0.05 {
                soundsSaid = sounds.count
                Speaker.shared.say(Speaker.book + ReadAlong.bare(word))
            }
        } else {
            let reached = ReadAlong.soundsReached(sounds, along: along)
            if reached > soundsSaid {
                soundsSaid = reached
                sayLetter(sounds[reached - 1])
            }
        }
        if along > 0.95 { wordDone() }
    }

    /// The end of a word: a sounded-out word is said whole (c, a, t... cat!), and on to the next.
    private func wordDone(tapped: Bool = false) {
        guard !listening, !done else { return }
        let word = sentence.words[at]
        if tapped { helped.insert(at) }  // the tab read it for her
        Haptics.tap()
        if !ReadAlong.isHeart(word, name: Kid.name) || soundsSaid == 0 {
            Task {
                try? await Task.sleep(for: .seconds(0.35))  // after the last sound
                Speaker.shared.say(Speaker.book + ReadAlong.bare(word))
            }
        }
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            at += 1
            progress = 0
            soundsSaid = 0
        }
        if done { finish() }
    }

    private func sayLetter(_ sound: String) {
        if sound.count == 1, let letter = sound.lowercased().first, let phonics = Phonics.sounds[letter] {
            Speaker.shared.say(phonics.spelled, ipa: phonics.ipa)
        } else if let ipa = ReadAlong.digraphs[sound.lowercased()] {
            Speaker.shared.say(sound.lowercased(), ipa: ipa)  // the pair's one sound, like sh
        }
    }

    private func finish() {
        wins += 1
        Sounds.shared.play(.sparkle)
        let hooray = Hooray.random
        reader = Task {
            try? await Task.sleep(for: .seconds(0.6))  // the last word is said first
            await Speaker.shared.finishSpeaking()
            guard !Task.isCancelled else { return }
            show("\(sentence.text) \(hooray)")
            Speaker.shared.say(Speaker.book + sentence.text, then: hooray)
            try? await Task.sleep(for: .seconds(4))
            await Speaker.shared.finishSpeaking()
            guard !Task.isCancelled else { return }
            // Up or down the ladder, by how much help she needed
            let was = level
            (level, easy, hard) = ReadAlong.step(level: level, easy: easy, hard: hard, helped: helped.count, words: sentence.words.count)
            next = level == was ? next + 1 : 0
            if level != was {
                say(level > was ? "You're reading so well! Let's try longer ones!" : "Let's read some shorter ones together!")
                await Speaker.shared.finishSpeaking()
                try? await Task.sleep(for: .seconds(0.5))
                guard !Task.isCancelled else { return }
            }
            start(current)
        }
    }

    /// A word she wants to hear: before she's read it, it counts as help.
    private func help(with word: String, at index: Int) {
        if index >= at, !listening { helped.insert(index) }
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
