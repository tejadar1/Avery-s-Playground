import SwiftUI

extension Color {
    /// The dark-brown line around every cartoon shape.
    static let outline = Color(red: 0.29, green: 0.17, blue: 0.16)
}

/// Sizes are designed in iPhone points; the iPad, where Avery mostly plays, draws everything 1.6× bigger.
@MainActor let uiScale: CGFloat = UIDevice.current.userInterfaceIdiom == .pad ? 1.6 : 1

extension Font {
    /// Big, round, easy-to-read type for little readers.
    @MainActor static func kid(_ size: CGFloat) -> Font {
        .system(size: size * uiScale, weight: .heavy, design: .rounded)
    }
}

/// Buttons squish a little when pressed so kids can feel the tap.
struct SquishyButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.5), value: configuration.isPressed)
    }
}

extension View {
    /// Soft color with a light shine at the top, a thin outline, a crisp sticker edge and a soft glow beneath.
    func cartoonCard(_ color: Color, cornerRadius: CGFloat = 28 * uiScale) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return background(
            shape.fill(color)
                .overlay(shape.fill(LinearGradient(colors: [.white.opacity(0.3), .white.opacity(0)], startPoint: .top, endPoint: .center)))
                .background(shape.fill(.white))  // keeps see-through colors light over the shadow
                .overlay(shape.strokeBorder(Color.outline.opacity(0.9), lineWidth: 2.5 * uiScale))
                .background(shape.fill(Color.outline.opacity(0.18)).offset(y: 4 * uiScale))
                .shadow(color: .black.opacity(0.1), radius: 10 * uiScale, y: 6 * uiScale)
        )
    }
}

/// The home and menu screens' backdrop: sky, clouds and hills.
struct PlayfulBackground: View {
    var body: some View {
        Scenery(.outdoors).ignoresSafeArea()
    }
}

/// One of the drawings in Art/pictures, like "cat" or "apple". The word next to it says what it is, so VoiceOver skips it.
struct Picture: View {
    let name: String
    let size: CGFloat

    init(_ name: String, size: CGFloat) {
        self.name = name
        self.size = size
    }

    var body: some View {
        Image("Picture-\(name)")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }
    /// The same thing whole, for a scene: a person's or an animal's full-body picture when there is one (Art/people.py,
    /// Art/animals.py). Their plain pictures are faces: right on a card, a floating head on a table or up a tree.
    static func whole(_ name: String, size: CGFloat) -> Picture {
        let whole = "\(name)-full"
        return Picture(UIImage(named: "Picture-" + whole) == nil ? name : whole, size: size)
    }
}

/// A speech bubble with a little tail on the left, pointing at whoever is talking.
struct SpeechBubble: Shape {
    var scale: CGFloat = 1  // pass uiScale; shapes can't read it themselves

    func path(in rect: CGRect) -> Path {
        let tail = 12 * scale, r = min(20 * scale, rect.height / 2)
        let left = rect.minX + tail
        var p = Path()
        p.move(to: CGPoint(x: left + r, y: rect.minY))
        p.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.maxY), radius: r)
        p.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.maxY), tangent2End: CGPoint(x: left, y: rect.maxY), radius: r)
        p.addArc(tangent1End: CGPoint(x: left, y: rect.maxY), tangent2End: CGPoint(x: left, y: rect.minY), radius: r)
        p.addLine(to: CGPoint(x: left, y: rect.midY + 6 * scale))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.midY + 12 * scale))
        p.addLine(to: CGPoint(x: left, y: rect.midY - 6 * scale))
        p.addArc(tangent1End: CGPoint(x: left, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.minY), radius: r)
        p.closeSubpath()
        return p
    }
}

/// Coco's poses (Art/coco*.svg): waving is the usual one.
enum CocoPose {
    case wave, cheer, think, giggle

    var image: String {
        switch self {
        case .wave: "Coco"
        case .cheer: "CocoCheer"
        case .think: "CocoThink"
        case .giggle: "CocoGiggle"
        }
    }
}

/// Coco's picture. She blinks every few seconds, so she looks alive.
struct CocoFigure: View {
    let height: CGFloat
    var pose = CocoPose.wave
    @State private var isBlinking = false

    /// Coco's eyes in coco.svg (420 × 440): center, size, and the green of the head around each.
    private static let eyes: [(x: CGFloat, y: CGFloat, rx: CGFloat, ry: CGFloat, skin: Color)] = [
        (122, 114, 17, 20, Color(red: 0.38, green: 0.66, blue: 0.34)),
        (200, 104, 25, 29, Color(red: 0.49, green: 0.76, blue: 0.42)),
    ]

    var body: some View {
        Image(pose.image)
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .overlay {
                // Her eyes are already shut happily when she cheers or giggles
                if isBlinking && (pose == .wave || pose == .think) {
                    Canvas { context, size in
                        let s = size.width / 420
                        for eye in Self.eyes {
                            context.fill(Path(ellipseIn: CGRect(x: (eye.x - eye.rx - 3) * s, y: (eye.y - eye.ry - 3) * s,
                                                                width: (eye.rx + 3) * 2 * s, height: (eye.ry + 3) * 2 * s)), with: .color(eye.skin))
                            var lid = Path()
                            lid.move(to: CGPoint(x: (eye.x - eye.rx) * s, y: eye.y * s))
                            lid.addQuadCurve(to: CGPoint(x: (eye.x + eye.rx) * s, y: eye.y * s), control: CGPoint(x: eye.x * s, y: (eye.y + eye.ry * 0.7) * s))
                            context.stroke(lid, with: .color(.outline), style: StrokeStyle(lineWidth: 5 * s, lineCap: .round))
                        }
                    }
                }
            }
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(for: .seconds(.random(in: 2.5...5)))
                    isBlinking = true
                    try? await Task.sleep(for: .seconds(0.14))
                    isBlinking = false
                }
            }
    }
}

/// The silly things Coco shouts when something goes right, picked at random so it's never the same line twice.
/// Avery's favorite is "Holy guacamole!", so it comes up a lot.
enum Hooray {
    static let all = [
        "Holy guacamole!", "Holy guacamole, you did it!", "Holy moly, guacamole!", "Holy guacamole, look at you!",
        "Snap snap, hooray!", "Crocodile-tastic!", "Wowza bowza!", "Easy peasy, lemon squeezy!",
        "Hot diggity dog!", "Jumping jellybeans!", "Cool beans!", "Croc-tacular!", "Yippee skippy!",
        "Okey dokey, artichokey!", "Woo hoo, kangaroo!", "Super duper pooper scooper!",
        "Ha ha ha! That's funny! You did it!", "Hee hee, that's so funny! Again, again!",
        "You did it, you silly goose!", "Hee hee, you're so silly! You did it!",
        // Little sayings from her favorite shows, the Coco way
        "For real life? You did it!", "Hooray! Wackadoo!", "Paw-some!", "No job is too big, no croc is too small!",
        "Let's roll, Coco patrol!", "Yes yes yes, that's the best!", "Bingo bango bongo!", "You're a superstar, for real life!",
        "Ready, set, snap!", "That's what I call croc-tastic teamwork!", "Dance mode!", "Whoop whoop, crocodile scoop!",
        "Ta-da! You're a superstar!", "Too easy!",
    ]

    /// A silly cheer she hasn't said lately.
    static var random: String { pick() }

    /// A line from `lines` that isn't one of Coco's last few, so she doesn't repeat herself.
    static func pick(from lines: [String] = all) -> String {
        let fresh = lines.filter { !recent.contains($0) }
        let line = (fresh.isEmpty ? lines : fresh).randomElement()!
        recent.append(line)
        if recent.count > 6 { recent.removeFirst() }
        return line
    }

    private static var recent: [String] = []
}

/// What Coco says when something goes a little wrong, before the rest of the line: "Oh crumbs! Too far!"
enum Oops {
    static let all = ["Oh biscuits!", "Oh crumbs!", "Fiddlesticks!", "Oopsie noodles!", "Oh, sticky gecko!"]

    /// Says a whoops and then `rest` (after `first`, like the crow's "Caw caw!"), and returns the whole line for
    /// Coco's bubble.
    @MainActor @discardableResult static func say(_ rest: String, after first: String? = nil) -> String {
        let oops = Hooray.pick(from: all)
        if let first { Speaker.shared.say(first, then: oops, rest) } else { Speaker.shared.say(oops, then: rest) }
        return [first, oops, rest].compactMap { $0 }.joined(separator: " ")
    }
}

/// Coco's goodbye when a game closes, and her hello when the app opens.
enum Bye {
    static let all = ["See you later, alligator!", "Hooroo!"]
}

enum Hello {
    /// Her name is only in a recorded line for Avery; anyone else gets a plain "Hiya!".
    static func line(for name: String) -> String { name == "Avery" ? "Hiya, Avery!" : "Hiya!" }
}

/// Coco with a speech bubble. She hops each time `hops` changes, jumps for joy when `cheers` changes,
/// wobbles with a silly "oopsie" when `oops` changes, and tap her for a spin and a joke.
struct CocoSays: View {
    let text: String
    let hops: Int
    var cheers = 0
    var oops = 0

    private static let sillyLines = [
        "Snap snap! I'm Coco, the silliest crocodile!",
        "Knock knock! Who's there? Coco. Coco who? Coco-nut! Hee hee!",
        "Did you know crocodiles can't stick out their tongues? Blehhh!",
        "I ate a crayon once. It tasted purple!",
        "Wiggle wiggle wiggle! That's my happy dance!",
        "Hee hee! That tickles!",
        "Boop! You booped my nose!",
        "I have lots and lots of teeth, and I brush every one!",
        "Holy guacamole! I sat on a banana! Squish!",
        "What do you call a crocodile in a vest? An investi-gator! Hee hee!",
        "Guacamole is my favorite food. It's green, just like me!",
        "I tried to tickle a fish, but it was too slippery! Wiggle wiggle!",
        "Why did the crocodile cross the road? To get to the snack-odile! Hee hee!",
        "My tail is so long, sometimes I forget it's mine! Hello, tail!",
        "Ha ha ha! That's funny! Do it again!",
        "Hee hee hee! You're so funny! You made me giggle!",
        "That's funny! That tickles my tummy! Hee hee!",
        "Hee hee! You're silly! You're a silly, silly goose!",
        "You're so silly! Ha ha ha! Let's be silly together!",
        "Who's silly? You're silly! Snap snap!",
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    /// Smaller on a wide screen, where height is short and the game needs it.
    @Environment(\.isWide) private var isWide
    @State private var joke: String?
    @State private var spins = 0
    /// She cheers for a win, thinks for an oops and giggles when tapped, then goes back to waving.
    @State private var pose = CocoPose.wave
    @State private var poseTask: Task<Void, Never>?

    var body: some View {
        HStack(alignment: .center, spacing: 4 * uiScale) {
            // No endless idle animation here: Coco is on every game, and a screen that never settles slows
            // everything down (and stalls the screenshot test). Her poses and blinks keep her lively.
            CocoFigure(height: (isWide ? 66 : 100) * uiScale, pose: pose)
                .phaseAnimator([CGFloat(0), -14], trigger: hops) { content, lift in
                    content.offset(y: lift)
                } animation: { _ in
                    .spring(response: 0.2, dampingFraction: 0.5)
                }
                .phaseAnimator([0.0, -14, 12, -8, 5, 0], trigger: oops) { content, tilt in
                    // A wobble and a squish, like she's going "whoopsie!", never a frown
                    content
                        .rotationEffect(.degrees(reduceMotion ? 0 : tilt), anchor: .bottom)
                        .scaleEffect(x: 1, y: reduceMotion || tilt == 0 ? 1 : 0.94, anchor: .bottom)
                } animation: { _ in
                    .spring(response: 0.16, dampingFraction: 0.5)
                }
                .phaseAnimator([CGFloat(0), -46, 0, -24, 0], trigger: cheers) { content, lift in
                    content.offset(y: reduceMotion ? 0 : lift).rotationEffect(.degrees(reduceMotion ? 0 : Double(lift) * 0.3))
                } animation: { _ in
                    .spring(response: 0.22, dampingFraction: 0.55)
                }
                .rotationEffect(.degrees(reduceMotion ? 0 : Double(spins) * 360))
                .animation(.spring(response: 0.6, dampingFraction: 0.6), value: spins)
                .onTapGesture(perform: beSilly)
                .accessibilityLabel("Coco")
                .accessibilityAddTraits(.isButton)

            Text(joke ?? text)
                .font(.kid(isWide ? 19 : 22))
                .foregroundStyle(Color.outline)
                .fixedSize(horizontal: false, vertical: true)  // never cut off with "...", even on a crowded screen
                .padding(.leading, 28 * uiScale)
                .padding(.trailing, 16 * uiScale)
                .padding(.vertical, 12 * uiScale)
                .background(
                    SpeechBubble(scale: uiScale).fill(.white)
                        .overlay(SpeechBubble(scale: uiScale).stroke(Color.outline.opacity(0.9), style: StrokeStyle(lineWidth: 2.5 * uiScale, lineJoin: .round)))
                        .shadow(color: .black.opacity(0.1), radius: 8 * uiScale, y: 4 * uiScale)
                )
                .id(joke ?? text)
                .transition(.scale.combined(with: .opacity))
            Spacer(minLength: 0)
        }
        .padding(.horizontal)
        .padding(.top, 8 * uiScale)
        .onChange(of: text) { joke = nil }
        .onChange(of: cheers) { strike(.cheer, for: 2.2) }
        .onChange(of: oops) { strike(.think, for: 1.6) }
    }

    /// Holds a pose for a moment, then back to waving.
    private func strike(_ new: CocoPose, for seconds: Double) {
        poseTask?.cancel()
        pose = new
        poseTask = Task {
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            pose = .wave
        }
    }

    private func beSilly() {
        Haptics.tap()
        strike(.giggle, for: 2.5)
        spins += 1
        let line = Self.sillyLines.filter { $0 != joke }.randomElement()!
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) { joke = line }
        Speaker.shared.say(line)
    }
}

/// The same win everywhere: confetti, stars and hearts fall, with the sparkle sound and a happy buzz,
/// and a new sticker for her sticker book pops up.
private struct Celebration: ViewModifier {
    let trigger: Int
    @State private var showing: Int?
    @State private var sticker: String?

    func body(content: Content) -> some View {
        content
            .overlay {
                if let showing {
                    Confetti().id(showing).ignoresSafeArea().allowsHitTesting(false)
                }
            }
            .overlay {
                if let sticker {
                    NewSticker(name: sticker)
                        .transition(.scale(scale: 0.3).combined(with: .opacity))
                        .allowsHitTesting(false)
                }
            }
            .onChange(of: trigger) { _, new in
                Haptics.success()
                Sounds.shared.play(.sparkle)
                showing = new
                let earned = StickerBook.award()
                Task {
                    try? await Task.sleep(for: .seconds(0.8))
                    if let earned {
                        Sounds.shared.play(.pop)
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) { sticker = earned }
                    }
                    try? await Task.sleep(for: .seconds(2.2))
                    withAnimation(.easeIn(duration: 0.25)) { sticker = nil }
                    if showing == new { showing = nil }
                }
            }
    }
}

/// "New sticker!": the sticker she just earned, big, with a ribbon.
private struct NewSticker: View {
    let name: String

    var body: some View {
        VStack(spacing: -14 * uiScale) {
            Picture(name, size: 130 * uiScale)
                .padding(22 * uiScale)
                .background(Circle().fill(.white))
                .overlay(Circle().strokeBorder(Color.outline, lineWidth: 4 * uiScale))
                .shadow(color: .black.opacity(0.2), radius: 0, x: 4 * uiScale, y: 6 * uiScale)
                .rotationEffect(.degrees(-6))
            Text("New sticker!")
                .font(.kid(28))
                .foregroundStyle(.white)
                .padding(.horizontal, 22 * uiScale)
                .padding(.vertical, 8 * uiScale)
                .background(Color(red: 0.95, green: 0.47, blue: 0.6), in: Capsule())
                .overlay(Capsule().strokeBorder(Color.outline, lineWidth: 3 * uiScale))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("New sticker: \(name)")
    }
}

extension View {
    /// Celebrates each time `wins` goes up.
    func celebration(_ wins: Int) -> some View {
        modifier(Celebration(trigger: wins))
    }
}

private struct Confetti: View {
    private struct Piece {
        let x = CGFloat.random(in: 0.02...0.98)
        let delay = Double.random(in: 0...0.6)
        let fall = Double.random(in: 1.4...2.3)
        let spin = Double.random(in: -600...600)
        let kind = Int.random(in: 0...5)
        let color = [Color(red: 0.91, green: 0.4, blue: 0.43), Color(red: 0.97, green: 0.79, blue: 0.27), Color(red: 0.38, green: 0.72, blue: 0.4),
                     Color(red: 0.36, green: 0.61, blue: 0.84), Color(red: 0.66, green: 0.55, blue: 0.88), Color(red: 0.97, green: 0.66, blue: 0.77)].randomElement()!
    }

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pieces = (0..<44).map { _ in Piece() }
    @State private var fallen = false

    var body: some View {
        if reduceMotion {
            Sparkles()
        } else {
            GeometryReader { geo in
                ForEach(pieces.indices, id: \.self) { index in
                    let piece = pieces[index]
                    shape(piece)
                        .rotationEffect(.degrees(fallen ? piece.spin : 0))
                        .position(x: piece.x * geo.size.width, y: fallen ? geo.size.height + 40 : -40)
                        .animation(.easeIn(duration: piece.fall).delay(piece.delay), value: fallen)
                }
            }
            .onAppear { fallen = true }
        }
    }

    @ViewBuilder private func shape(_ piece: Piece) -> some View {
        switch piece.kind {
        case 0: Picture("star", size: 26 * uiScale)
        case 1: Picture("heart", size: 22 * uiScale)
        case 2: Circle().fill(piece.color).frame(width: 11 * uiScale, height: 11 * uiScale)
        default: RoundedRectangle(cornerRadius: 2 * uiScale).fill(piece.color).frame(width: 10 * uiScale, height: 17 * uiScale)
        }
    }
}

/// Sizes a grid of same-size cards to fill a space, as big as they can be (Memory, Feelings).
enum CardGrid {
    /// How many columns (each dividing the cards evenly) give the widest cards in `size`, and that width.
    /// `aspect` is a card's width over its height.
    static func fit(count: Int, in size: CGSize, gap: CGFloat, aspect: CGFloat) -> (columns: Int, width: CGFloat) {
        (1...count).filter { count % $0 == 0 }
            .map { columns -> (columns: Int, width: CGFloat) in
                let rows = CGFloat(count / columns), cols = CGFloat(columns)
                let width = min((size.width - gap * (cols - 1)) / cols, (size.height - gap * (rows - 1)) / rows * aspect)
                return (columns, max(width, 0))
            }
            .max { $0.width < $1.width }!
    }
}

/// Whether the game is on a screen much wider than tall (an iPad on its side). Set for every game in HomeView.
private struct WideKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    var isWide: Bool {
        get { self[WideKey.self] }
        set { self[WideKey.self] = newValue }
    }
}

/// A row of tools, or a column on a wide screen, where the tools go beside the picture so it can be the full height.
struct ToolLine<Content: View>: View {
    @Environment(\.isWide) private var isWide
    var spacing: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        (isWide ? AnyLayout(VStackLayout(spacing: spacing)) : AnyLayout(HStackLayout(spacing: spacing))) { content }
    }
}

/// Rows of tools stacked (one above the other), or side by side as columns on a wide screen.
struct ToolCross<Content: View>: View {
    @Environment(\.isWide) private var isWide
    var spacing: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        (isWide ? AnyLayout(HStackLayout(alignment: .top, spacing: spacing)) : AnyLayout(VStackLayout(spacing: spacing))) { content }
    }
}

/// A scrolling row of tools, or a scrolling column on a wide screen.
struct ToolScroll<Content: View>: View {
    @Environment(\.isWide) private var isWide
    var spacing: CGFloat
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView(isWide ? .vertical : .horizontal, showsIndicators: false) {
            ToolLine(spacing: spacing) { content }
                .padding(isWide ? .vertical : .horizontal)
                .padding(isWide ? .horizontal : .vertical, 14 * uiScale)
        }
    }
}

/// A game's picture with its tools under it, or beside it on a wide screen, so the picture gets the height.
struct SceneWithTools<Scene: View, Tools: View>: View {
    @Environment(\.isWide) private var isWide
    @ViewBuilder var scene: Scene
    @ViewBuilder var tools: Tools

    var body: some View {
        if isWide {
            HStack(spacing: 12 * uiScale) {
                scene
                tools.padding(.trailing)
            }
        } else {
            VStack(spacing: 0) {
                scene
                tools
            }
        }
    }
}

/// How much bigger a game's main cards and choices are drawn: more on an iPad held upright, where there's room
/// above and below, a little on its side, where height is short.
@MainActor func roomy(_ isWide: Bool) -> CGFloat { uiScale == 1 ? 1 : isWide ? 1.2 : 1.5 }
