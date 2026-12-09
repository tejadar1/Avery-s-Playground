import UIKit
import XCTest
@testable import AverysPlayground

final class AgesTests: XCTestCase {
    func testEachAgeShowsTheGamesThatSuitIt() {
        let all = Activity.allCases.count
        XCTAssertEqual(all - Ages.suggestedHidden(for: "2").count, 35)
        XCTAssertEqual(all - Ages.suggestedHidden(for: "3").count, 49)
        XCTAssertTrue(Ages.suggestedHidden(for: "4").isEmpty)
        XCTAssertTrue(Ages.suggestedHidden(for: "5").isEmpty)
        XCTAssertTrue(Ages.suggestedHidden(for: "all").isEmpty, "two kids: every game")

        let two = Ages.suggestedHidden(for: "2")
        XCTAssertTrue(two.isSuperset(of: [.tracing, .maze, .race, .ispy, .rhyme, .patterns, .spelling, .math, .tictactoe]))
        XCTAssertFalse(two.contains(.memory), "Memory is for everyone")
        XCTAssertEqual(Ages.suggestedHidden(for: "3"), [.spelling, .math, .tictactoe, .code])
    }

    func testHiddenGamesAreSavedAndReadBack() {
        let hidden: Set<Activity> = [.math, .maze]
        XCTAssertEqual(Ages.hidden(Ages.store(hidden)), hidden)
        XCTAssertEqual(Ages.hidden(""), [])
        XCTAssertEqual(Ages.hidden("math,notAGame"), [.math], "an old or unknown name is skipped")
        XCTAssertEqual(HomeSection.learn.shown(hiding: "math,spelling").filter { [.math, .spelling].contains($0) }, [])
    }

    func testAYearLaterTheNextAgeIsSuggested() {
        let now = Date(timeIntervalSince1970: 1_000_000_000)
        let year = 365 * 24 * 3600.0
        let ago = { (seconds: Double) in now.timeIntervalSince1970 - seconds }
        XCTAssertNil(Ages.nextAge(after: "2", setOn: ago(year - 3600), now: now), "not yet")
        XCTAssertEqual(Ages.nextAge(after: "2", setOn: ago(year + 3600), now: now), "3")
        XCTAssertEqual(Ages.nextAge(after: "3", setOn: ago(year + 3600), now: now), "4")
        XCTAssertNil(Ages.nextAge(after: "4", setOn: ago(2 * year), now: now), "no new games after 4")
        XCTAssertNil(Ages.nextAge(after: "all", setOn: ago(2 * year), now: now))
        XCTAssertNil(Ages.nextAge(after: "", setOn: 0, now: now))
    }
}

final class GroupTests: XCTestCase {
    func testEveryGameIsOnItsSectionPageExactlyOnce() {
        for section in HomeSection.allCases {
            var games: [Activity] = []
            for item in section.layout {
                switch item {
                case .game(let game): games.append(game)
                case .group(let group): games += group.games
                }
            }
            XCTAssertEqual(games.count, Set(games).count, "\(section) lists a game twice")
            XCTAssertEqual(Set(games), Set(section.activities), "\(section) shows all its games and only its own")
        }
        XCTAssertLessThanOrEqual(HomeSection.learn.layout.count, 12, "short enough for a three-year-old")
    }

    func testAGroupWithOneGameLeftShowsJustThatGame() {
        // Hiding all of Letters but ABC leaves ABC as a plain tile
        let items = HomeSection.learn.items(hiding: "tracing,spelling")
        XCTAssertTrue(items.contains(.game(.abc)))
        XCTAssertFalse(items.contains(.group(.letters)))
        XCTAssertFalse(HomeSection.learn.items(hiding: "abc,tracing,spelling").contains(.group(.letters)), "an empty group doesn't show")
    }

    func testPlaysAreCounted() {
        let defaults = UserDefaults(suiteName: "PlayCountsTest")!
        defaults.removePersistentDomain(forName: "PlayCountsTest")
        PlayCounts.add(.abacus, defaults)
        PlayCounts.add(.abacus, defaults)
        PlayCounts.add(.shapes, defaults)
        XCTAssertEqual(PlayCounts.all(defaults), [.abacus: 2, .shapes: 1])
    }
}

final class NewStickerTests: XCTestCase {
    func testOnlyTheLatestGamesAreNewUntilPlayed() {
        let defaults = UserDefaults(suiteName: "NewGamesTest")!
        defaults.removePersistentDomain(forName: "NewGamesTest")
        XCTAssertTrue(NewGames.isNew(.abacus, defaults), "added in the latest update")
        XCTAssertFalse(NewGames.isNew(.piano, defaults), "she had it already")
        PlayCounts.add(.abacus, defaults)
        XCTAssertFalse(NewGames.isNew(.abacus, defaults), "played once: not new any more")
        XCTAssertTrue(NewGames.isNew(.shapes, defaults))
    }
}

final class AnnouncementTests: XCTestCase {
    func testCocoAnnouncesEachBatchOfNewGamesOnce() {
        let defaults = UserDefaults(suiteName: "AnnounceTest")!
        defaults.removePersistentDomain(forName: "AnnounceTest")
        XCTAssertTrue(NewGames.shouldAnnounce(hiding: "", defaults), "Abacus, Shapes and Light to Dark are new")
        XCTAssertFalse(NewGames.shouldAnnounce(hiding: "", defaults), "only once")
        defaults.removePersistentDomain(forName: "AnnounceTest")
        XCTAssertFalse(NewGames.shouldAnnounce(hiding: "abacus,shapes,shades", defaults), "nothing new she can see")
    }
}

final class PeopleTests: XCTestCase {
    func testPeopleInStoriesStandHeadToToe() {
        for name in ["girl", "boy", "mom", "mom-laugh", "dad", "grandma", "grandpa"] {
            XCTAssertNotNil(UIImage(named: "Picture-\(name)-full"), name)
        }
    }
}
