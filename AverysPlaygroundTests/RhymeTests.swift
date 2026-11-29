import UIKit
import XCTest
@testable import AverysPlayground

final class RhymeTests: XCTestCase {
    func testRoundsHaveOneRightAnswerAmongThreePictures() {
        for _ in 0..<200 {
            let rhyme = RhymeRound.random()
            XCTAssertEqual(Set(rhyme.choices.map(\.text)).count, 3)
            XCTAssertTrue(rhyme.choices.contains(rhyme.answer))
            XCTAssertNotEqual(rhyme.answer, rhyme.target, "it rhymes with another word, not itself")
            let group = RhymeRound.rhymes.first { $0.contains(rhyme.target) }!
            XCTAssertEqual(rhyme.choices.filter(group.contains), [rhyme.answer], "only one choice rhymes")
        }
    }

    func testEveryPictureExists() {
        for word in RhymeRound.rhymes.flatMap({ $0 }) {
            XCTAssertNotNil(UIImage(named: "Picture-\(word.picture)"), word.text)
        }
    }
}
