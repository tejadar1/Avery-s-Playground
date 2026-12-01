import SwiftUI

/// Shapes: a wooden tray with shaped holes, like the Montessori geometric cabinet. Each shape is a colored piece with a
/// little knob; picking one up says its name, and it drops into its own hole with a snap. A piece let go anywhere
/// else floats back, never scolded. Two sets: circle, square, triangle, star and heart, then oval, rectangle,
/// diamond, hexagon and moon.
enum Shapes {
    enum Kind: String, CaseIterable {
        case circle, square, triangle, star, heart, oval, rectangle, diamond, hexagon, moon

        /// The piece's color, with a darker second tone.
        var colors: (Color, Color) {
            switch self {
            case .circle, .oval: (Color(red: 0.97, green: 0.55, blue: 0.45), Color(red: 0.86, green: 0.4, blue: 0.33))
            case .square, .rectangle: (Color(red: 0.45, green: 0.7, blue: 0.95), Color(red: 0.32, green: 0.56, blue: 0.84))
            case .triangle, .diamond: (Color(red: 0.6, green: 0.82, blue: 0.45), Color(red: 0.45, green: 0.68, blue: 0.33))
            case .star, .moon: (Color(red: 1.0, green: 0.8, blue: 0.35), Color(red: 0.9, green: 0.66, blue: 0.25))
            case .heart, .hexagon: (Color(red: 0.97, green: 0.6, blue: 0.75), Color(red: 0.86, green: 0.45, blue: 0.6))
            }
        }
    }

    static let sets: [[Kind]] = [[.circle, .square, .triangle, .star, .heart], [.oval, .rectangle, .diamond, .hexagon, .moon]]

    /// Close enough to a hole's middle to drop in, as a share of the tray's width. Generous for little fingers.
    static func near(_ a: CGPoint, _ b: CGPoint, width: CGFloat) -> Bool { hypot(a.x - b.x, a.y - b.y) < width * 0.1 }  // holes are a fifth of the width apart
}

/// A shape's outline, drawn in a square.
struct ShapeOutline: Shape {
    let kind: Shapes.Kind

    func path(in rect: CGRect) -> Path {
        let r = rect.width / 2, c = CGPoint(x: rect.midX, y: rect.midY)
        func polygon(_ points: [CGPoint]) -> Path {
            var p = Path()
            p.addLines(points)
            p.closeSubpath()
            return p
        }
        func around(_ n: Int, radius: (Int) -> CGFloat, turn: Double = -.pi / 2) -> [CGPoint] {
            (0..<n).map { i in
                let a = turn + Double(i) * 2 * .pi / Double(n)
                return CGPoint(x: c.x + radius(i) * cos(a), y: c.y + radius(i) * sin(a))
            }
        }
        switch kind {
        case .circle: return Path(ellipseIn: rect)
        case .square: return Path(rect.insetBy(dx: r * 0.1, dy: r * 0.1))
        case .triangle: return polygon([CGPoint(x: c.x, y: rect.minY + r * 0.05), CGPoint(x: rect.maxX, y: rect.maxY - r * 0.1), CGPoint(x: rect.minX, y: rect.maxY - r * 0.1)])
        case .star: return polygon(around(10) { $0.isMultiple(of: 2) ? r : r * 0.45 })
        case .heart:
            // Two round lobes meeting in a point, on a 0...1 square
            let pt = { (x: CGFloat, y: CGFloat) in CGPoint(x: rect.minX + x * rect.width, y: rect.minY + y * rect.height) }
            var p = Path()
            p.move(to: pt(0.5, 0.92))
            p.addCurve(to: pt(0, 0.3), control1: pt(0.2, 0.7), control2: pt(0, 0.5))
            p.addCurve(to: pt(0.3, 0.02), control1: pt(0, 0.12), control2: pt(0.15, 0.02))
            p.addCurve(to: pt(0.5, 0.2), control1: pt(0.4, 0.02), control2: pt(0.48, 0.1))
            p.addCurve(to: pt(0.7, 0.02), control1: pt(0.52, 0.1), control2: pt(0.6, 0.02))
            p.addCurve(to: pt(1, 0.3), control1: pt(0.85, 0.02), control2: pt(1, 0.12))
            p.addCurve(to: pt(0.5, 0.92), control1: pt(1, 0.5), control2: pt(0.8, 0.7))
            p.closeSubpath()
            return p
        case .oval: return Path(ellipseIn: rect.insetBy(dx: 0, dy: r * 0.35))
        case .rectangle: return Path(rect.insetBy(dx: 0, dy: r * 0.42))
        case .diamond: return polygon([CGPoint(x: c.x, y: rect.minY), CGPoint(x: c.x + r * 0.7, y: c.y), CGPoint(x: c.x, y: rect.maxY), CGPoint(x: c.x - r * 0.7, y: c.y)])
        case .hexagon: return polygon(around(6, radius: { _ in r }, turn: 0))
        case .moon:
            let bite = Path(ellipseIn: rect.offsetBy(dx: r * 0.55, dy: -r * 0.25))
            return Path(ellipseIn: rect).subtracting(bite)
        }
    }
}

struct ShapesView: View {
    @State private var set = 0
    /// Each piece's spot in the row below the tray, mixed up.
    @State private var order = Array(0..<5).shuffled()
    @State private var placed: Set<Shapes.Kind> = []
    @State private var dragging: (kind: Shapes.Kind, at: CGPoint)?
    @State private var wiggles: [Shapes.Kind: Int] = [:]
    @State private var cheer = "Pick up a shape and find its hole!"
    @State private var cheerCount = 0
    @State private var wins = 0

    private var kinds: [Shapes.Kind] { Shapes.sets[set % Shapes.sets.count] }

    var body: some View {
        VStack(spacing: 12 * uiScale) {
            CocoSays(text: cheer, hops: cheerCount, cheers: wins)
            GeometryReader { geo in
                let w = geo.size.width, h = geo.size.height
                let size = min(w / 6.2, h / 3.6)
                let hole = { (i: Int) in CGPoint(x: w * (CGFloat(i) + 0.5) / 5, y: h * 0.27) }
                let home = { (i: Int) in CGPoint(x: w * (CGFloat(order[i]) + 0.5) / 5, y: h * 0.75) }
                ZStack(alignment: .topLeading) {
                    // The wooden tray with its holes
                    RoundedRectangle(cornerRadius: 24 * uiScale)
                        .fill(LinearGradient(colors: [Color(red: 0.87, green: 0.68, blue: 0.47), Color(red: 0.76, green: 0.55, blue: 0.35)], startPoint: .top, endPoint: .bottom))
                        .overlay(RoundedRectangle(cornerRadius: 24 * uiScale).strokeBorder(Color.outline, lineWidth: 3))
                        .frame(width: w, height: size * 1.7)
                        .position(x: w / 2, y: h * 0.27)
                    ForEach(Array(kinds.enumerated()), id: \.element) { i, kind in
                        ShapeOutline(kind: kind)
                            .fill(Color(red: 0.5, green: 0.33, blue: 0.2))
                            .overlay(ShapeOutline(kind: kind).stroke(Color.outline, lineWidth: 3))
                            .frame(width: size, height: size)
                            .position(hole(i))
                            .accessibilityElement()
                            .accessibilityLabel("\(kind.rawValue) hole")
                            .accessibilityIdentifier("Hole \(kind.rawValue)")
                    }
                    // The pieces: in their holes, being carried, or waiting below
                    ForEach(Array(kinds.enumerated()), id: \.element) { i, kind in
                        let carried = dragging?.kind == kind
                        piece(kind, size: size)
                            .scaleEffect(carried ? 1.12 : 1)
                            .shadow(color: Color.outline.opacity(carried ? 0.3 : 0.15), radius: carried ? 8 : 3, y: carried ? 8 : 3)
                            .wiggle(wiggles[kind, default: 0])
                            .position(carried ? dragging!.at : placed.contains(kind) ? hole(i) : home(i))
                            .zIndex(carried ? 2 : 1)
                            .gesture(
                                DragGesture(minimumDistance: 0, coordinateSpace: .named("tray"))
                                    .onChanged { drag in
                                        guard !placed.contains(kind) else { return }
                                        if !carried { pickUp(kind) }
                                        dragging = (kind, drag.location)
                                    }
                                    .onEnded { drag in drop(kind, at: drag.location, holes: kinds.indices.map(hole), width: w) }
                            )
                            .accessibilityLabel(kind.rawValue)
                            .accessibilityIdentifier("Shape \(kind.rawValue)")
                            .accessibilityAction { drop(kind, at: hole(i), holes: kinds.indices.map(hole), width: w) }
                    }
                }
                .coordinateSpace(.named("tray"))
            }
            .padding(.horizontal)
        }
        .padding(.bottom)
        .background(Scenery(.classroom).ignoresSafeArea())
        .celebration(wins)
        .onAppear { Speaker.shared.say(cheer) }
    }

    /// A colored piece with a little wooden knob to hold, like the Montessori insets.
    private func piece(_ kind: Shapes.Kind, size: CGFloat) -> some View {
        ShapeOutline(kind: kind)
            .fill(LinearGradient(colors: [kind.colors.0, kind.colors.1], startPoint: .top, endPoint: .bottom))
            .overlay(ShapeOutline(kind: kind).stroke(Color.outline, lineWidth: 3))
            .overlay {
                Circle()
                    .fill(Color(red: 0.87, green: 0.68, blue: 0.47))
                    .overlay(Circle().strokeBorder(Color.outline, lineWidth: 2.5))
                    .frame(width: size * 0.2, height: size * 0.2)
            }
            .frame(width: size, height: size)
            .contentShape(Rectangle())
    }

    /// Picking a piece up says its name.
    private func pickUp(_ kind: Shapes.Kind) {
        Haptics.tap()
        Speaker.shared.say(Speaker.book + kind.rawValue)
    }

    private func drop(_ kind: Shapes.Kind, at point: CGPoint, holes: [CGPoint], width: CGFloat) {
        guard !placed.contains(kind), let mine = kinds.firstIndex(of: kind) else { return }
        withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) { dragging = nil }
        if Shapes.near(point, holes[mine], width: width) {
            Sounds.shared.play(.clunk)
            Haptics.success()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.65)) { _ = placed.insert(kind) }
            guard placed.count == kinds.count else { return say("The \(kind.rawValue) fits! Snap snap!") }
            wins += 1
            Sounds.shared.play(.sparkle)
            say("You did it! Every shape is home!")
            Task {
                try? await Task.sleep(for: .seconds(3))
                withAnimation(.spring) {
                    set += 1
                    placed = []
                    order.shuffle()
                }
                say("New shapes! Pick one up and find its hole!")
            }
        } else if holes.contains(where: { Shapes.near(point, $0, width: width) }) {
            // Over another shape's hole: it floats back
            wiggles[kind, default: 0] += 1
            say("Hmm, it doesn't fit there. Try another hole!")
        }
    }

    private func say(_ text: String) {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { cheer = text }
        cheerCount += 1
        Speaker.shared.say(text)
    }
}

#Preview {
    NavigationStack { ShapesView() }
}
