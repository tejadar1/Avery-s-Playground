import UIKit
import XCTest
@testable import AverysPlayground

final class ReadAlongTests: XCTestCase {
    func testWordsSplitIntoTheirSounds() {
        XCTAssertEqual(ReadAlong.sounds(of: "fish"), ["f", "i", "sh"])
        XCTAssertEqual(ReadAlong.sounds(of: "duck."), ["d", "u", "ck"], "the full stop isn't a sound")
        XCTAssertEqual(ReadAlong.sounds(of: "Mom"), ["M", "o", "m"])
        XCTAssertEqual(ReadAlong.bare("Dad,"), "dad")
    }

    func testEachSoundPlaysAsTheFingerReachesItsLetters() {
        let cat = ReadAlong.sounds(of: "cat")
        XCTAssertEqual(ReadAlong.soundsReached(cat, along: 0), 0, "not started")
        XCTAssertEqual(ReadAlong.soundsReached(cat, along: 0.15), 1, "c")
        XCTAssertEqual(ReadAlong.soundsReached(cat, along: 0.5), 2, "c, a")
        XCTAssertEqual(ReadAlong.soundsReached(cat, along: 1), 3, "c, a, t")
        XCTAssertEqual(ReadAlong.soundsReached(ReadAlong.sounds(of: "fish"), along: 0.7), 3, "sh is one sound over two letters")
    }

    func testEverySentenceCanBeSoundedOutAndHasItsPicture() {
        for sentence in ReadAlong.sentences.map({ ReadAlong.named($0, "Avery") }) {
            XCTAssertNotNil(UIImage(named: "Picture-" + sentence.picture), sentence.text)
            XCTAssertFalse(sentence.text.contains("{"), "the name is filled in")
            for word in sentence.words where !ReadAlong.isHeart(word, name: "Avery") {
                for sound in ReadAlong.sounds(of: word) {
                    let known = sound.count == 1 ? Phonics.sounds[Character(sound.lowercased())] != nil : ReadAlong.digraphs[sound.lowercased()] != nil
                    XCTAssertTrue(known, "\(sound) in \(word)")
                }
            }
        }
    }

    func testTheLadderGetsLongerLevelByLevel() {
        let averageLength = ReadAlong.levels.map { level in Double(level.map(\.words.count).reduce(0, +)) / Double(level.count) }
        for n in 1..<averageLength.count { XCTAssertGreaterThan(averageLength[n], averageLength[n - 1], "level \(n + 1) is longer") }
        XCTAssertTrue(ReadAlong.levels[0].allSatisfy { $0.words.count <= 4 }, "the first level is four words or fewer")
    }

    func testFourEasySentencesMoveHerUpAndTwoHardOnesDown() {
        var state = (level: 0, easy: 0, hard: 0)
        for _ in 0..<3 { state = ReadAlong.step(level: state.level, easy: state.easy, hard: state.hard, helped: 0, words: 4) }
        XCTAssertEqual(state.level, 0, "not yet")
        state = ReadAlong.step(level: state.level, easy: state.easy, hard: state.hard, helped: 1, words: 4)
        XCTAssertEqual(state.level, 1, "four read mostly herself: up a level")
        state = ReadAlong.step(level: state.level, easy: state.easy, hard: state.hard, helped: 3, words: 4)
        XCTAssertEqual(state.level, 1, "one hard one isn't enough")
        state = ReadAlong.step(level: state.level, easy: state.easy, hard: state.hard, helped: 3, words: 4)
        XCTAssertEqual(state.level, 0, "two hard ones in a row: back down")
        XCTAssertEqual(ReadAlong.step(level: 0, easy: 0, hard: 1, helped: 4, words: 4).level, 0, "never below the first level")
        let top = ReadAlong.levels.count - 1
        XCTAssertEqual(ReadAlong.step(level: top, easy: 3, hard: 0, helped: 0, words: 4).level, top, "never past the last")
    }

    func testNamesAreSaidWholeNotSoundedOut() {
        XCTAssertTrue(ReadAlong.isHeart("Coco", name: "Avery"))
        XCTAssertTrue(ReadAlong.isHeart("Liam!", name: "Liam"), "her own name, whatever it is")
        XCTAssertFalse(ReadAlong.isHeart("cat.", name: "Avery"))
    }
}
