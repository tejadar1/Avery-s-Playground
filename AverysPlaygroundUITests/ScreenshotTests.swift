import XCTest

/// Opens every game, plays a little, and saves screenshots to $SCREENSHOTS_DIR (set by CI).
final class ScreenshotTests: XCTestCase {
    private let app = XCUIApplication()

    func testScreenshots() throws {
        guard let dir = ProcessInfo.processInfo.environment["SCREENSHOTS_DIR"] else {
            throw XCTSkip("Set TEST_RUNNER_SCREENSHOTS_DIR to save screenshots")
        }
        let isPad = UIDevice.current.userInterfaceIdiom == .pad
        // iPad is where the app is mostly played, so it's checked both ways up.
        for orientation in isPad ? [UIDeviceOrientation.portrait, .landscapeLeft] : [.portrait] {
            XCUIDevice.shared.orientation = orientation
            let device = !isPad ? "iPhone" : orientation == .portrait ? "iPad" : "iPad landscape"
            try playEveryGame(saving: URL(fileURLWithPath: dir), as: device)
        }
    }

    private func playEveryGame(saving dir: URL, as device: String) throws {
        app.launchArguments = ["-kidName", "Avery", "-kidAge", "all"]  // skip the first-time name and age screens, show every game
        app.launch()
        try snap("00a-Getting ready", device, dir)
        XCTAssertTrue(app.descendants(matching: .any)["Getting ready"].waitForNonExistence(timeout: 5))
        try snap("00-home", device, dir)

        let games: [(title: String, play: () -> Void)] = [
            ("Nail Salon", {
                // The first tap after launch is sometimes missed on iPad: tap again until the big nail opens.
                for _ in 0..<3 where !self.app.descendants(matching: .any)["Big nail"].waitForExistence(timeout: 3) {
                    self.tap(self.app.buttons["Nail 3"])
                }
                let nail = self.find("Big nail")
                for (from, to) in [((0.2, 0.05), (0.25, 0.95)), ((0.5, 0.05), (0.5, 0.95)), ((0.8, 0.05), (0.7, 0.9))] {
                    nail.coordinate(withNormalizedOffset: CGVector(dx: from.0, dy: from.1))
                        .press(forDuration: 0.05, thenDragTo: nail.coordinate(withNormalizedOffset: CGVector(dx: to.0, dy: to.1)))
                }
            }),
            ("Hair Salon", {
                let hair = self.find("Hair")
                hair.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.3))
                    .press(forDuration: 0.05, thenDragTo: hair.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.35)))
                self.tap(self.app.buttons["Scissors"])
                hair.coordinate(withNormalizedOffset: CGVector(dx: 0.15, dy: 0.7))
                    .press(forDuration: 0.05, thenDragTo: hair.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.62)))
            }),
            ("Mochi", {
                self.tap(self.app.buttons["Feed"])
                sleep(2)
                let mochi = self.find("Puppy")
                mochi.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: 0.35))
                    .press(forDuration: 0.05, thenDragTo: mochi.coordinate(withNormalizedOffset: CGVector(dx: 0.65, dy: 0.4)))
            }),
            ("Maze", {
                let maze = self.find("Maze board")
                maze.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.1))
                    .press(forDuration: 0.05, thenDragTo: maze.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.6)))
            }),
            ("Stories", {
                self.tap(self.button("Three Little Pigs"))
                sleep(1)
                let words = self.find("Words")
                words.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.3))
                    .press(forDuration: 0.05, thenDragTo: words.coordinate(withNormalizedOffset: CGVector(dx: 0.45, dy: 0.3)))
            }),
            ("Dentist", {
                let mouth = self.find("Mouth")
                // Across the top teeth, which sit in the lion's mouth in the lower half of the picture
                mouth.coordinate(withNormalizedOffset: CGVector(dx: 0.3, dy: 0.6))
                    .press(forDuration: 0.05, thenDragTo: mouth.coordinate(withNormalizedOffset: CGVector(dx: 0.7, dy: 0.6)))
            }),
            ("Dress Up", {
                for item in ["Gown", "Hats", "Crown", "Extras", "Wand"] { self.tap(self.app.buttons[item]) }
            }),
            ("Piano", {
                self.tap(self.button("Twinkle Twinkle"))
                for key in ["C", "C", "G", "G"] { self.tap(self.app.buttons[key]) }
            }),
            ("Math", {
                self.tap(self.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Answer'")).firstMatch)
            }),
            ("Español", { self.tap(self.button("Gracias")) }),
            ("ABC", {}),
            ("1 2 3", {
                for _ in 0..<2 { self.tap(self.app.buttons["star"].firstMatch) }
            }),
            ("Trace", {
                let board = self.find("Trace board")
                for (from, to) in [((0.5, 0.15), (0.2, 0.85)), ((0.5, 0.15), (0.8, 0.85)), ((0.32, 0.58), (0.68, 0.58))] {
                    board.coordinate(withNormalizedOffset: CGVector(dx: from.0, dy: from.1))
                        .press(forDuration: 0.05, thenDragTo: board.coordinate(withNormalizedOffset: CGVector(dx: to.0, dy: to.1)))
                }
            }),
            ("Read", {
                // Coco reads the sentence first; the tab comes once it's her turn
                _ = self.app.buttons["Next word"].waitForExistence(timeout: 30)
                for _ in 0..<3 { self.tap(self.app.buttons["Next word"]) }
            }),
            ("Spell", {
                self.tap(self.app.buttons["Free spelling"])
                for letter in "cat" { self.tap(self.app.buttons["Letter \(letter)"]) }
            }),
            ("Rhyme Time", {}),
            ("What's Next?", {}),
            ("Sort It", {
                self.tap(self.button("Fruit"))
                self.tap(self.button("Animals"))
            }),
            ("Feelings", {}),
            ("Coco Hop", {
                for _ in 0..<2 {
                    self.find("Next leaf").tap()
                    sleep(1)
                }
            }),
            ("Find It", {
                self.tap(self.button("Easy"))
                sleep(1)
                self.find("First picture").coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
            }),
            ("Coloring", {
                let picture = self.find("Picture")
                for (crayon, x, y) in [("Red", 0.56, 0.2), ("Yellow", 0.5, 0.3), ("Green", 0.4, 0.6), ("Orange", 0.5, 0.85)] {
                    self.tap(self.app.buttons[crayon])
                    picture.coordinate(withNormalizedOffset: CGVector(dx: x, dy: y)).tap()
                }
                self.tap(self.app.buttons["Purple"])
                picture.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: 0.88))
                    .press(forDuration: 0.05, thenDragTo: picture.coordinate(withNormalizedOffset: CGVector(dx: 0.6, dy: 0.95)))
            }),
            ("Draw", {
                let canvas = self.find("Canvas")
                for (crayon, from, to) in [("Coral", (0.2, 0.3), (0.8, 0.35)), ("Navy", (0.3, 0.6), (0.7, 0.8)), ("Teal", (0.15, 0.85), (0.85, 0.15))] {
                    self.tap(self.app.buttons[crayon])
                    canvas.coordinate(withNormalizedOffset: CGVector(dx: from.0, dy: from.1))
                        .press(forDuration: 0.05, thenDragTo: canvas.coordinate(withNormalizedOffset: CGVector(dx: to.0, dy: to.1)))
                }
            }),
            ("Bingo", {
                self.tap(self.app.buttons["Slide!"])
                sleep(1)
                self.tap(self.app.buttons["Slide!"])
            }),
            ("Tic-Tac-Toe", {
                // Stars take the top row while hearts go in the middle.
                for square in [1, 4, 2, 5, 3] { self.tap(self.button("Square \(square)")) }
            }),
            ("Memory", {
                self.tap(self.button("Card 1"))
                self.tap(self.button("Card 2"))
            }),
            ("Number Race", {
                self.tap(self.button("Spin"))
                self.tap(self.app.buttons["Square 1"])  // not "Square 10"
            }),
            ("Hide Coco", {
                // Drag Coco onto something in the middle of the room to hide her.
                let picture = self.find("Picture")
                self.find("Drag Coco").coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 0.3, thenDragTo: picture.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6)))
            }),
            ("I Spy", {}),
            ("Sound Spy", {}),
            ("Clap It", { self.tap(self.find("Clap")) }),
            ("Bake Shop", {
                // Pink frosting, spread on with the knife in swipes back and forth, then a strawberry dragged on.
                self.tap(self.app.buttons["Pink frosting"])
                let cake = self.find("Cupcake")
                for _ in 0..<5 {
                    cake.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.4))
                        .press(forDuration: 0.05, thenDragTo: cake.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.45)))
                    cake.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.35))
                        .press(forDuration: 0.05, thenDragTo: cake.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.4)))
                }
                self.find("Add a strawberry").coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                    .press(forDuration: 0.1, thenDragTo: cake.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4)))
                self.find("Sprinkles").coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                    .press(forDuration: 0.1, thenDragTo: cake.coordinate(withNormalizedOffset: CGVector(dx: 0.4, dy: 0.45)))
            }),
            ("Go Fishing", {}),
            ("Fruit Picking", {
                self.tap(self.button("Spin"))
            }),
            ("Puzzles", {}),
            ("Day & Night", {
                self.tap(self.button("Morning"))
                for step in ["Wake up", "Take vitamins", "Get dressed"] { self.tap(self.button(step)) }
            }),
            ("Helper", {
                for step in ["Make your bed", "Put toys away"] { self.tap(self.button(step)) }
            }),
            ("Busy Board", {
                for part in ["Light switch", "Door", "Big button"] { self.tap(self.button(part)) }
            }),
            ("Blocks", {
                // A square, then a plank on top of it, then a roof.
                let middle = self.app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.45))
                for block in ["Block 1", "Block 2", "Block 5"] {
                    self.find(block).coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).press(forDuration: 0.1, thenDragTo: middle)
                }
            }),
            ("Car Wash", {
                let car = self.find("Vehicle")
                for y in [0.45, 0.6, 0.7] {
                    car.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: y))
                        .press(forDuration: 0.05, thenDragTo: car.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: y)))
                }
            }),
            ("Dino Dig", {
                let pit = self.find("Dig pit")
                for y in [0.2, 0.3, 0.4] {
                    pit.coordinate(withNormalizedOffset: CGVector(dx: 0.1, dy: y))
                        .press(forDuration: 0.05, thenDragTo: pit.coordinate(withNormalizedOffset: CGVector(dx: 0.9, dy: y)))
                }
            }),
            ("Balance Scale", {
                // A thing from each end of the shelf, so one lands on each pan
                let things = self.app.buttons.matching(NSPredicate(format: "label IN %@", ["mouse", "balloon", "bee", "apple", "ball", "cat", "dog", "bricks", "bear", "elephant"]))
                self.tap(things.element(boundBy: 0))
                self.tap(things.element(boundBy: 5))
            }),
            ("Sink or Float", {
                self.tap(self.app.buttons["Float"])
                sleep(2)
            }),
            ("Coco Code", {
                for arrow in ["Right", "Right", "Down"] { self.tap(self.app.buttons[arrow]) }
                self.tap(self.app.buttons["Go"])
                sleep(2)
            }),
            ("Big to Small", {
                self.tap(self.button("Block 1 of 5"))
                self.tap(self.button("Block 2 of 5"))
            }),
            ("Life Cycles", {}),
            ("Ramps", {
                self.tap(self.app.buttons["High Ramp"])
                self.tap(self.app.buttons["Go"])
                sleep(3)
            }),
            ("In, On, Under", {
                let toy = self.find("Toy")
                toy.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                    .press(forDuration: 0.05, thenDragTo: self.app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: 0.72)))
            }),
            ("Abacus", {
                // 7 is five and two
                self.tap(self.button("Five bead"))
                self.tap(self.button("One bead 2"))
            }),
            ("Shapes", {
                let piece = self.find("Shape circle"), hole = self.find("Hole circle")
                piece.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
                    .press(forDuration: 0.1, thenDragTo: hole.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)))
            }),
            ("Light to Dark", {
                self.tap(self.button("Tile 1 of 5"))
                self.tap(self.button("Tile 2 of 5"))
            }),
            ("Super Coco", {
                let sky = self.find("Super Coco sky")
                sky.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3))
                    .press(forDuration: 0.05, thenDragTo: sky.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.45)))
            }),
            ("Garden", {
                for spot in ["Spot 1", "Spot 3", "Spot 5"] { self.tap(self.find(spot)) }
            }),
        ]

        // Which home-screen choice each game is under (Activity.section in the app).
        let learn = ["Stories", "Read", "Rhyme Time", "What's Next?", "Sort It", "Feelings", "Math", "Español", "ABC", "Trace", "Spell", "1 2 3", "Sound Spy", "Clap It", "Piano", "Balance Scale", "Sink or Float", "Coco Code", "Big to Small", "Life Cycles", "Ramps", "In, On, Under", "Abacus", "Shapes", "Light to Dark"], teamUp = ["Bingo", "Number Race", "Fruit Picking", "Tic-Tac-Toe", "Memory", "Hide Coco", "I Spy", "Go Fishing", "Day & Night", "Helper"]
        // Which group tile a game sits behind on its section page (GameGroup in the app); the rest are on the page itself.
        let groups: [String: [String]] = [
            "Letters": ["ABC", "Trace", "Spell"], "Sounds": ["Sound Spy", "Rhyme Time", "Clap It"], "Numbers": ["1 2 3", "Math", "Abacus"],
            "Shapes & Colors": ["Shapes", "Big to Small", "Light to Dark"], "Brain Games": ["What's Next?", "Sort It", "In, On, Under", "Coco Code"],
            "Science": ["Balance Scale", "Sink or Float", "Life Cycles", "Ramps"], "Salon": ["Nail Salon", "Hair Salon", "Dress Up"],
            "Pretend": ["Dentist", "Bake Shop", "Car Wash", "Dino Dig"], "Art": ["Coloring", "Draw"], "Puzzles & Mazes": ["Puzzles", "Maze", "Find It", "Coco Hop"],
            "Quiet Toys": ["Busy Board", "Blocks", "Garden"], "Board Games": ["Number Race", "Bingo", "Fruit Picking", "Tic-Tac-Toe", "Go Fishing"],
            "Find & Hide": ["Memory", "Hide Coco", "I Spy"],
        ]
        var missing: [String] = []
        for (index, game) in games.enumerated() {
            let choice = learn.contains(game.title) ? "Learn" : teamUp.contains(game.title) ? "Team Up" : "Play"
            let section = app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", choice)).firstMatch
            // Back home first if the last game didn't let go (it happened once on a sideways iPad)
            for _ in 0..<2 where !section.waitForExistence(timeout: 3) { goHome() }
            // A game that won't let go (Car Wash and Ramps have stuck here): start the app again and carry on
            if !section.exists {
                app.terminate()
                app.launch()
                _ = section.waitForExistence(timeout: 20)
            }
            let group = groups.first { $0.value.contains(game.title) }?.key
            // The section page, then the game's group (it pops up as a card) if it has one
            // A slow moment (the app busy for a few seconds) isn't a failure: these taps wait longer and don't fail the
            // test; a game that really can't be reached is pictured and counted below.
            let openPage = {
                guard section.waitForExistence(timeout: 10) else { return }
                section.tap()
                sleep(1)
                guard let group else { return }
                let groupTile = self.app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", group)).firstMatch
                for _ in 0..<6 where !groupTile.waitForExistence(timeout: 2) { self.app.swipeUp() }
                guard groupTile.exists else { return }
                groupTile.tap()
                sleep(1)
            }
            openPage()
            // In a group's pop-up card, look only on the card: "Shapes" would also match the Shapes & Colors tile behind it
            let tile = group == nil ? button(game.title)
                : app.descendants(matching: .any)["Group card"].buttons.matching(NSPredicate(format: "label CONTAINS %@", game.title)).firstMatch
            // The grid only makes tiles as they come into view: scroll down to the later ones
            // A page has at most a dozen tiles now, but swipe generously
            for _ in 0..<14 where !tile.waitForExistence(timeout: 1) { app.swipeUp() }
            // A tap during the trip home can be missed (it was once, on iPad landscape): go home and open the section again.
            for attempt in 0..<2 where !tile.waitForExistence(timeout: 3) {
                // Home and try again; the second time, start the app again in case something got stuck
                if attempt == 0 { goHome() } else {
                    app.terminate()
                    app.launch()
                    _ = section.waitForExistence(timeout: 20)
                }
                openPage()
                for _ in 0..<14 where !tile.waitForExistence(timeout: 1) { app.swipeUp() }
            }
            // Still not there: a picture of what's on screen instead, and on to the next game
            guard tile.exists else {
                try snap("zz-missing \(game.title)", device, dir)
                missing.append(game.title)
                goHome()
                continue
            }
            tap(tile)
            // A tap can be missed (the Stories tile once didn't open on iPad): tap again if the game isn't showing.
            if !app.navigationBars[game.title].waitForExistence(timeout: 3), tile.exists { tap(tile) }
            sleep(1)
            game.play()
            sleep(1)
            try snap(String(format: "%02d-%@", index + 1, game.title), device, dir)
            if game.title == "Stories" {
                app.navigationBars.buttons.element(boundBy: 0).tap()
                // The Spanish shelf is further down, and the shelf only makes books as they come into view
                for _ in 0..<4 where !button("Cucarachita").exists { app.swipeUp() }
                tap(button("Cucarachita"))
                sleep(1)
                let words = find("Words")
                words.coordinate(withNormalizedOffset: CGVector(dx: 0.02, dy: 0.3))
                    .press(forDuration: 0.05, thenDragTo: words.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.3)))
                try snap(String(format: "%02db-Stories en español", index + 1), device, dir)
            }
            if game.title == "Hair Salon" {
                tap(app.buttons["Styles"])
                tap(app.buttons["Pigtails"])
                tap(app.buttons["Bows"])
                tap(app.buttons["bow"])
                sleep(1)
                try snap("02b-Hair Salon styled", device, dir)
            }
            if game.title == "Nail Salon" {
                tap(app.buttons["Stickers"])
                tap(find("Big nail"))
                tap(app.buttons["All nails"])
                sleep(1)
                tap(app.buttons["Done!"])
                sleep(1)
                try snap("01b-Nail Salon done", device, dir)
            }
            goHome()
        }
        XCTAssertTrue(missing.isEmpty, "Couldn't find the tiles for \(missing); see the zz-missing screenshots")

        // By now the games have earned some stickers. On a phone the tile is below the others, and the grid only
        // makes tiles as they come into view.
        for _ in 0..<4 where !button("Stickers").exists { app.swipeUp() }
        tap(button("Stickers"))
        sleep(1)
        try snap("19-Stickers", device, dir)
        goHome()

        // The grown-ups' pages, from the pencil: age 2's suggested games. Last, so they can't upset the games.
        tap(app.buttons["For grown-ups"])
        sleep(1)
        try snap("31-For grown-ups", device, dir)
        tap(button("Age and games"))
        // The tap can land while the page is still sliding in: tap again if the age page didn't open
        if !app.buttons["Age 2"].waitForExistence(timeout: 3) { tap(button("Age and games")) }
        tap(app.buttons["Age 2"])
        sleep(1)
        try snap("32-Age and games", device, dir)
    }

    /// Waits for an element, scrolls it into view if it's off screen, then taps it.
    /// Off the bottom scrolls the page; off the side scrolls the row of tools or crayons it sits in.
    private func tap(_ element: XCUIElement, file: StaticString = #filePath, line: UInt = #line) {
        guard element.waitForExistence(timeout: 5) else {
            return XCTFail("Couldn't find \(element.description)", file: file, line: line)
        }
        let screen = app.windows.firstMatch.frame
        // Judged by its frame, not isHittable: asking an off-screen element if it's hittable can fail the test
        for _ in 0..<6 {
            let frame = element.frame
            if frame.isEmpty { sleep(1); continue }  // still being laid out
            let rows = app.scrollViews.containing(NSPredicate(format: "label == %@", element.label))
            let row = rows.element(boundBy: max(0, rows.count - 1))
            if frame.midY > screen.maxY { app.swipeUp() }
            else if frame.midY < screen.minY { app.swipeDown() }
            else if frame.midX > screen.maxX { row.swipeLeft() }
            else if frame.midX < screen.minX { row.swipeRight() }
            else { break }
        }
        element.tap()
    }

    /// An element found by its accessibility identifier, once it has appeared.
    private func find(_ identifier: String, file: StaticString = #filePath, line: UInt = #line) -> XCUIElement {
        let element = app.descendants(matching: .any)[identifier]
        if !element.waitForExistence(timeout: 5) {
            XCTFail("Couldn't find \(identifier)", file: file, line: line)
        }
        return element
    }

    private func button(_ text: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    private func goHome() {
        for _ in 0..<4 where !app.staticTexts["Avery's World"].exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
            // A game asks before leaving.
            let leave = app.alerts.buttons["Leave"]
            if leave.waitForExistence(timeout: 2) { leave.tap() }
        }
    }

    private func snap(_ name: String, _ device: String, _ dir: URL) throws {
        // The artifact upload refuses file names with a "?" (What's Next?)
        let file = "\(device) \(name).png".replacingOccurrences(of: "?", with: "")
        try XCUIScreen.main.screenshot().pngRepresentation.write(to: dir.appendingPathComponent(file))
    }
}
