import XCTest
@testable import AverysPlayground

final class MontessoriTests: XCTestCase {
    func testTheAbacusShowsEachNumberAsFiveAndSomeOnes() {
        for n in 0...9 {
            let beads = Abacus.beads(for: n)
            XCTAssertEqual(Abacus.value(five: beads.five, ones: beads.ones), n)
            XCTAssertLessThanOrEqual(beads.ones, 4, "four one beads on a rod")
        }
        XCTAssertTrue(Abacus.beads(for: 7).five, "7 is five and two")
        XCTAssertEqual(Abacus.made(7), "Five and 2 make 7!")
    }

    func testTappingAOneBeadMovesTheBeadsBetweenItAndTheBar() {
        XCTAssertEqual(Abacus.tap(one: 2, ones: 0), 3, "the third bead pushes the two above it up too")
        XCTAssertEqual(Abacus.tap(one: 0, ones: 3), 0, "the bead at the bar slides back with the ones below it")
        XCTAssertEqual(Abacus.tap(one: 1, ones: 3), 1)
        XCTAssertEqual(Abacus.tap(one: 3, ones: 3), 4)
    }

    func testAbacusRoundsStartSmallThenMakeTen() {
        for _ in 0..<100 {
            XCTAssertTrue((1...5).contains(Abacus.target(wins: 0, after: 2)))
            XCTAssertNotEqual(Abacus.target(wins: 5, after: 7), 7, "never the same twice in a row")
        }
        XCTAssertFalse(Abacus.makeTen(wins: 1), "a few numbers first")
        XCTAssertTrue(Abacus.makeTen(wins: 3))
        XCTAssertFalse(Abacus.makeTen(wins: 4), "then every other round")
    }

    func testEveryShapeSetHasFiveDifferentShapes() {
        XCTAssertEqual(Set(Shapes.sets.flatMap { $0 }), Set(Shapes.Kind.allCases))
        for set in Shapes.sets { XCTAssertEqual(set.count, 5) }
        for kind in Shapes.Kind.allCases {
            XCTAssertFalse(ShapeOutline(kind: kind).path(in: CGRect(x: 0, y: 0, width: 100, height: 100)).isEmpty, kind.rawValue)
        }
        XCTAssertTrue(Shapes.near(CGPoint(x: 100, y: 100), CGPoint(x: 120, y: 110), width: 400))
        XCTAssertFalse(Shapes.near(CGPoint(x: 100, y: 100), CGPoint(x: 200, y: 100), width: 400))
    }

    func testShadesGoFromLightToDark() {
        for step in 1..<Shades.count { XCTAssertGreaterThan(Shades.strength(step), Shades.strength(step - 1)) }
        XCTAssertEqual(Shades.strength(Shades.count - 1), 1, accuracy: 0.001, "the darkest is the full color")
        XCTAssertEqual(Shades.next(placed: 0), 0, "the lightest first")
        XCTAssertNil(Shades.next(placed: Shades.count))
    }
}
