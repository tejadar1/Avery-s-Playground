import UIKit
import XCTest
@testable import AverysPlayground

final class ReadAlongTests: XCTestCase {
    func testAWordIsLookedUpWithoutItsPunctuation() {
        XCTAssertEqual(ReadAlong.bare("Dad,"), "dad")
        XCTAssertEqual(ReadAlong.bare("box!"), "box")
        XCTAssertEqual(ReadAlong.sentences[0].words, ["I", "see", "a", "cat."])
    }

    func testEverySentenceHasItsPicture() {
        for sentence in ReadAlong.sentences {
            XCTAssertNotNil(UIImage(named: "Picture-" + sentence.picture), sentence.text)
        }
    }
}
