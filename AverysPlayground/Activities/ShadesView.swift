import SwiftUI

/// Light to Dark: line up five tiles of one color from the lightest to the darkest, like the Montessori color box.
/// Tap the lightest one left and it flies into the row; a darker one wiggles and Coco asks for a lighter one. Each
/// round is a new color.
enum Shades {
    static let count = 5

    /// The colors, by name, at their darkest.
    static let colors: [(name: String, red: Double, green: Double, blue: Double)] = [
        ("blue", 0.18, 0.38, 0.8), ("red", 0.82, 0.18, 0.24), ("green", 0.16, 0.55, 0.28),
        ("purple", 0.45, 0.25, 0.72), ("orange", 0.93, 0.45, 0.08),
    ]

    /// How much of the color a tile has: 0 is the lightest, mostly white, and count - 1 is the full color.
    static func strength(_ step: Int) -> Double { 0.18 + 0.82 * Double(step) / Double(count - 1) }

    static func shade(_ step: Int, of color: Int) -> Color {
        let c = colors[color % colors.count], t = strength(step)
        return Color(red: 1 - t + t * c.red, green: 1 - t + t * c.green, blue: 1 - t + t * c.blue)
    }

    /// The tile to place next: the lightest one not yet in the row.
    static func next(placed: Int) -> Int? { placed < count ? placed : nil }
}

struct ShadesView: View {
    @Namespace private var space
    /// How many are in the row, lightest first.
    @State private var placed = 0
    /// The tiles still on the table, in a jumble.
    @State private var table = Array(0..<Shades.count).shuffled()
    @State private var round = 0
    @State private var wiggles = Array(repeating: 0, count: Shades.count)
    @State private var cheer = ""
    @State private var cheerCount = 0
    @State private var wins = 0

    private var name: String { Shades.colors[round % Shades.colors.count].name }

    var body: some View {
        VStack(spacing: 12 * uiScale) {
            CocoSays(text: cheer, hops: cheerCount, cheers: wins)
            GeometryReader { geo in
                let side = min(geo.size.width / 6, geo.size.height / 3.2)
                VStack(spacing: side * 0.5) {
                    Spacer(minLength: 0)
                    // The row, light at the left end and dark at the right, with a spot for each tile
                    HStack(spacing: side * 0.12) {
                        ForEach(0..<Shades.count, id: \.self) { slot in
                            ZStack {
                                RoundedRectangle(cornerRadius: side * 0.2)
                                    .fill(.white.opacity(0.55))
                                    .overlay(RoundedRectangle(cornerRadius: side * 0.2)
                                        .strokeBorder(Color.outline.opacity(0.3), style: StrokeStyle(lineWidth: 3, dash: [8, 6])))
                                if slot < placed { tile(slot, side: side).matchedGeometryEffect(id: slot, in: space) }
                            }
                            .frame(width: side, height: side)
                        }
                    }
                    .padding(side * 0.15)
                    .overlay(alignment: .bottom) {
                        // A little light dot and dark dot under the ends, so the direction shows without words
                        HStack {
                            Circle().fill(Shades.shade(0, of: round)).overlay(Circle().strokeBorder(Color.outline, lineWidth: 2))
                            Spacer()
                            Circle().fill(Shades.shade(Shades.count - 1, of: round)).overlay(Circle().strokeBorder(Color.outline, lineWidth: 2))
                        }
                        .frame(height: side * 0.22)
                        .padding(.horizontal, side * 0.5)
                        .offset(y: side * 0.3)
                    }
                    Spacer(minLength: 0)
                    // The tiles to place, mixed up
                    HStack(spacing: side * 0.15) {
                        ForEach(table.filter { $0 >= placed }, id: \.self) { step in
                            tile(step, side: side * 0.9)
                                .matchedGeometryEffect(id: step, in: space)
                                .wiggle(wiggles[step])
                                .onTapGesture { pick(step) }
                                .accessibilityLabel("Tile \(step + 1) of \(Shades.count)")
                                .accessibilityAddTraits(.isButton)
                                .accessibilityAction { pick(step) }
                        }
                    }
                    .frame(height: side)
                    Spacer(minLength: 0)
                }
                .frame(maxWidth: .infinity)
            }
            .padding(.horizontal)
        }
        .padding(.bottom)
        .background(Scenery(.studio).ignoresSafeArea())
        .celebration(wins)
        .onAppear { say("Find the lightest \(name)!") }
    }

    /// A color tile in the house style: rounded, a soft shine, a thin outline.
    private func tile(_ step: Int, side: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: side * 0.2)
            .fill(Shades.shade(step, of: round))
            .overlay(alignment: .topLeading) {
                Capsule().fill(.white.opacity(0.4)).frame(width: side * 0.4, height: side * 0.1).padding(side * 0.14)
            }
            .overlay(RoundedRectangle(cornerRadius: side * 0.2).strokeBorder(Color.outline, lineWidth: 3))
            .frame(width: side, height: side)
    }

    private func pick(_ step: Int) {
        guard let next = Shades.next(placed: placed) else { return }
        Haptics.tap()
        guard step == next else {
            wiggles[step] += 1
            say("Hmm, find a lighter one!")
            return
        }
        Sounds.shared.play(.pop)
        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) { placed += 1 }
        guard placed == Shades.count else { return }
        wins += 1
        Sounds.shared.play(.sparkle)
        say("Light to dark! Beautiful \(name)!")
        Task {
            try? await Task.sleep(for: .seconds(3))
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                round += 1
                placed = 0
                table.shuffle()
            }
            say("Find the lightest \(name)!")
        }
    }

    private func say(_ text: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { cheer = text }
        cheerCount += 1
        Speaker.shared.say(text)
    }
}

#Preview {
    NavigationStack { ShadesView() }
}
