import SwiftUI

/// Abacus: one rod of a Japanese soroban. The bead above the bar is worth five and the four below are worth one each,
/// so she sees 7 as five and two instead of counting seven things. Coco asks for a number and she taps beads to push
/// them to the bar. After a few, every other round is Make 10, the heart of how Japanese schools teach adding: a
/// ten-frame shows some beads and she fills the empty spots, counting on to ten (7 and 3 make 10).
enum Abacus {
    /// The beads at the bar for a number 0...9: the five bead, and how many one beads.
    static func beads(for n: Int) -> (five: Bool, ones: Int) { (n >= 5, n % 5) }

    static func value(five: Bool, ones: Int) -> Int { (five ? 5 : 0) + ones }

    /// Tapping one bead (0 is the one next to the bar) pushes it, and the ones between it and the bar, up to the bar;
    /// tapping one that's already there slides it, and the ones below it, back down. Like a real soroban.
    static func tap(one index: Int, ones: Int) -> Int { index < ones ? index : index + 1 }

    /// The number to make: up to 5 to start, then up to 9, never the same twice in a row.
    static func target(wins: Int, after last: Int) -> Int { (1...(wins < 3 ? 5 : 9)).filter { $0 != last }.randomElement()! }

    /// Every other round is Make 10, once she's made a few numbers.
    static func makeTen(wins: Int) -> Bool { wins >= 3 && wins % 2 == 1 }

    /// What Coco says when it's made.
    static func made(_ n: Int) -> String {
        n > 5 ? "Five and \(n - 5) make \(n)!" : n == 5 ? "Five! The top bead is five!" : "\(n)! You made \(n)!"
    }
}

struct AbacusView: View {
    @State private var five = false
    @State private var ones = 0
    @State private var target = Abacus.target(wins: 0, after: 0)
    /// Make 10: how many beads it starts with, and how many are in the frame now.
    @State private var makeTen = false
    @State private var start = 0
    @State private var filled = 0
    @State private var solved = false
    @State private var cheer = ""
    @State private var cheerCount = 0
    @State private var wins = 0

    private let fiveColor = (Color(red: 0.97, green: 0.55, blue: 0.4), Color(red: 0.85, green: 0.4, blue: 0.3))
    private let oneColor = (Color(red: 0.45, green: 0.7, blue: 0.95), Color(red: 0.32, green: 0.56, blue: 0.84))

    var body: some View {
        VStack(spacing: 12 * uiScale) {
            CocoSays(text: cheer, hops: cheerCount, cheers: wins)
            GeometryReader { geo in
                Group {
                    if makeTen { tenFrame(in: geo.size) } else { rod(in: geo.size) }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .padding(.horizontal)
        }
        .padding(.bottom)
        .background(Scenery(.classroom).ignoresSafeArea())
        .celebration(wins)
        .onAppear {
            show("Make \(target)!")
            Speaker.shared.say("Push the beads up to the bar. The top bead is five!", then: "Make \(target)!")
        }
    }

    // MARK: The soroban rod

    /// A wooden frame with one rod: the five bead above the bar, four one beads below, and the number it makes beside it.
    private func rod(in size: CGSize) -> some View {
        // On a tall phone the number goes under the frame; on a wider screen, beside it. The frame is 0.55 of its height
        // wide; beside it, the number card and the gap make the whole 1.18 of its height.
        let tall = size.height > size.width * 1.3
        let h = tall ? min(size.height * 0.66, size.width * 0.8 / 0.55) : min(size.height, size.width / 1.25), w = h * 0.55
        let card = tall ? min(w * 0.9, size.height * 0.17) : w * 0.9
        let bead = CGSize(width: w * 0.8, height: h * 0.11)
        let top = h * 0.06, bar = h * 0.3, bottom = h * 0.94
        let fiveY = five ? bar - bead.height / 2 - h * 0.02 : top + bead.height / 2
        let oneY = { (i: Int) -> CGFloat in
            i < ones ? bar + h * 0.02 + bead.height * (CGFloat(i) + 0.5) : bottom - bead.height * (CGFloat(3 - i) + 0.5)
        }
        return (tall ? AnyLayout(VStackLayout(spacing: size.height * 0.03)) : AnyLayout(HStackLayout(spacing: w * 0.25))) {
            ZStack(alignment: .topLeading) {
                // The frame and the rod
                RoundedRectangle(cornerRadius: w * 0.12)
                    .strokeBorder(Color(red: 0.6, green: 0.4, blue: 0.25), lineWidth: w * 0.08)
                    .background(RoundedRectangle(cornerRadius: w * 0.12).fill(Color(red: 1.0, green: 0.96, blue: 0.88)))
                    .overlay(RoundedRectangle(cornerRadius: w * 0.12).strokeBorder(Color.outline, lineWidth: 3))
                Rectangle().fill(Color(red: 0.55, green: 0.38, blue: 0.25))
                    .frame(width: w * 0.06, height: h * 0.88)
                    .position(x: w / 2, y: h / 2)
                // The bar between the five bead and the ones
                RoundedRectangle(cornerRadius: 4).fill(Color(red: 0.6, green: 0.4, blue: 0.25))
                    .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Color.outline, lineWidth: 2.5))
                    .frame(width: w * 0.96, height: h * 0.035)
                    .position(x: w / 2, y: bar)
                beadView(fiveColor, size: bead)
                    .position(x: w / 2, y: fiveY)
                    .onTapGesture { push(five: !five, ones: ones) }
                    .accessibilityLabel("Five bead")
                    .accessibilityAddTraits(.isButton)
                    .accessibilityAction { push(five: !five, ones: ones) }
                ForEach(0..<4, id: \.self) { i in
                    beadView(oneColor, size: bead)
                        .position(x: w / 2, y: oneY(i))
                        .onTapGesture { push(five: five, ones: Abacus.tap(one: i, ones: ones)) }
                        .accessibilityLabel("One bead \(i + 1)")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityAction { push(five: five, ones: Abacus.tap(one: i, ones: ones)) }
                }
            }
            .frame(width: w, height: h)
            // The number it makes, the one to make, and how
            VStack(spacing: 8 * uiScale) {
                Text("\(Abacus.value(five: five, ones: ones))")
                    .font(.kid(90))
                    .foregroundStyle(Color.outline)
                    .contentTransition(.numericText())
                    .frame(width: card, height: card)
                    .cartoonCard(solved ? Color(red: 0.75, green: 0.92, blue: 0.7) : .white)
                Text("Make \(target)")
                    .font(.kid(24))
                    .foregroundStyle(Color.outline.opacity(0.7))
                // The recipe, for a child who doesn't know it yet: 7 is the five bead and two one beads
                HStack(spacing: 4 * uiScale) {
                    if target >= 5 { beadView(fiveColor, size: CGSize(width: card * 0.27, height: card * 0.12)) }
                    ForEach(0..<target % 5, id: \.self) { _ in beadView(oneColor, size: CGSize(width: card * 0.27, height: card * 0.12)) }
                }
                .accessibilityHidden(true)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// A soroban bead: a wide lens shape, two tones and a thin outline.
    private func beadView(_ color: (Color, Color), size: CGSize) -> some View {
        Capsule()
            .fill(LinearGradient(colors: [color.0, color.1], startPoint: .top, endPoint: .bottom))
            .overlay(Capsule().fill(.white.opacity(0.35)).frame(width: size.width * 0.5, height: size.height * 0.18).offset(y: -size.height * 0.2))
            .overlay(Capsule().strokeBorder(Color.outline, lineWidth: 3))
            .frame(width: size.width, height: size.height)
            .contentShape(Capsule())
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: five)
            .animation(.spring(response: 0.3, dampingFraction: 0.65), value: ones)
    }

    private func push(five newFive: Bool, ones newOnes: Int) {
        guard !solved else { return }
        Haptics.tap()
        Sounds.shared.play(.click)
        withAnimation(.spring(response: 0.3, dampingFraction: 0.65)) {
            five = newFive
            ones = newOnes
        }
        let value = Abacus.value(five: five, ones: ones)
        if value == target {
            win(Abacus.made(target))
        } else if value > target, newFive || newOnes > 0 {
            say("Too many! Slide one back.")
        }
    }

    // MARK: Make 10

    /// Two rows of five: the beads it starts with, then the ones she adds in another color, until it's full. The
    /// count so far sits under it.
    private func tenFrame(in size: CGSize) -> some View {
        let cell = min(size.width / 6.2, size.height / 4.4)  // five cells, their gaps and padding; two rows and the count
        return VStack(spacing: cell * 0.2) {
            VStack(spacing: cell * 0.12) {
                ForEach(0..<2, id: \.self) { row in
                    HStack(spacing: cell * 0.12) {
                        ForEach(0..<5, id: \.self) { column in
                            let spot = row * 5 + column
                            ZStack {
                                RoundedRectangle(cornerRadius: cell * 0.18).fill(.white)
                                RoundedRectangle(cornerRadius: cell * 0.18).strokeBorder(Color.outline, lineWidth: 3)
                                if spot < filled {
                                    Circle()
                                        .fill(spot < start ? oneColor.0 : Color(red: 0.55, green: 0.8, blue: 0.45))
                                        .overlay(Circle().strokeBorder(Color.outline, lineWidth: 3))
                                        .padding(cell * 0.14)
                                        .transition(.scale.combined(with: .opacity))
                                }
                            }
                            .frame(width: cell, height: cell)
                            .contentShape(Rectangle())
                            .onTapGesture(perform: fill)
                        }
                    }
                }
            }
            .padding(cell * 0.18)
            .cartoonCard(Color(red: 1.0, green: 0.93, blue: 0.75))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(filled) of 10")
            .accessibilityAddTraits(.isButton)
            .accessibilityIdentifier("Ten frame")
            .accessibilityAction { fill() }
            // Counting on, out loud and here
            Text("\(filled)")
                .font(.kid(60))
                .foregroundStyle(Color.outline)
                .contentTransition(.numericText())
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// Adds the next bead, counting on.
    private func fill() {
        guard !solved, filled < 10 else { return }
        Haptics.tap()
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { filled += 1 }
        Speaker.shared.say(Speaker.book + "\(filled)")
        if filled == 10 { win("\(start) and \(10 - start) make 10!") }
    }

    // MARK: Rounds

    private func win(_ words: String) {
        solved = true
        wins += 1
        Haptics.success()
        Sounds.shared.play(.sparkle)
        let hooray = Hooray.random
        Task {
            try? await Task.sleep(for: .seconds(0.5))
            show("\(words) \(hooray)")
            Speaker.shared.say(words, then: hooray)
            try? await Task.sleep(for: .seconds(3))
            await Speaker.shared.finishSpeaking()
            next()
        }
    }

    private func next() {
        withAnimation(.spring) {
            solved = false
            makeTen = Abacus.makeTen(wins: wins)
            five = false
            ones = 0
            target = Abacus.target(wins: wins, after: target)
            start = Int.random(in: 1...9)
            filled = start
        }
        say(makeTen ? "Here are \(start). Fill it up to 10!" : "Make \(target)!")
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
    NavigationStack { AbacusView() }
}
