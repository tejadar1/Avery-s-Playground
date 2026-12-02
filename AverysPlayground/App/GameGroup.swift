import SwiftUI

/// A few games of one kind behind one tile, so a section page stays short enough for a three-year-old to choose from
/// (Learn was 25 tiles). Tapping the tile opens a page of its games.
enum GameGroup: String, CaseIterable, Identifiable, Hashable {
    case letters, sounds, numbers, shapesColors, thinking, science, salon, pretend, art, puzzles, quiet, boardGames, finding

    var id: String { rawValue }

    var title: String {
        switch self {
        case .letters: "Letters"
        case .sounds: "Sounds"
        case .numbers: "Numbers"
        case .shapesColors: "Shapes & Colors"
        case .thinking: "Brain Games"
        case .science: "Science"
        case .salon: "Salon"
        case .pretend: "Pretend"
        case .art: "Art"
        case .puzzles: "Puzzles & Mazes"
        case .quiet: "Quiet Toys"
        case .boardGames: "Board Games"
        case .finding: "Find & Hide"
        }
    }

    var games: [Activity] {
        switch self {
        case .letters: [.abc, .tracing, .spelling]
        case .sounds: [.sounds, .rhyme, .clap]
        case .numbers: [.counting, .math, .abacus]
        case .shapesColors: [.shapes, .tower, .shades]
        case .thinking: [.patterns, .sorting, .positions, .code]
        case .science: [.scale, .sinkfloat, .lifecycle, .ramp]
        case .salon: [.nails, .hair, .dressup]
        case .pretend: [.dentist, .bake, .carwash, .dinodig]
        case .art: [.colors, .drawing]
        case .puzzles: [.puzzle, .maze, .spot, .hop]
        case .quiet: [.busy, .blocks, .garden]
        case .boardGames: [.race, .bingo, .fruit, .tictactoe, .fishing]
        case .finding: [.memory, .hide, .ispy]
        }
    }

    /// The tile's color: its first game's.
    var color: Color { games[0].color }
}

/// One tile on a section page: a game, or a group of games.
enum SectionItem: Hashable, Identifiable {
    case game(Activity)
    case group(GameGroup)

    var id: String {
        switch self {
        case .game(let game): game.rawValue
        case .group(let group): "group." + group.rawValue
        }
    }
}

extension HomeSection {
    /// What the section page shows, in order: the favorites first, then the groups.
    var layout: [SectionItem] {
        switch self {
        case .learn: [.game(.reading), .game(.readalong), .group(.letters), .group(.sounds), .group(.numbers),
                      .group(.shapesColors), .group(.thinking), .group(.science), .game(.feelings), .game(.piano), .game(.spanish)]
        case .play: [.group(.salon), .game(.pet), .group(.pretend), .game(.supercoco), .group(.art), .group(.puzzles), .group(.quiet)]
        case .teamUp: [.group(.boardGames), .group(.finding), .game(.routines), .game(.chores)]
        }
    }

    /// The tiles to show once hidden games are taken out: a group left with one game shows just that game, and an
    /// empty one doesn't show.
    func items(hiding hidden: String) -> [SectionItem] {
        let shown = Set(shown(hiding: hidden))
        return layout.compactMap { item in
            switch item {
            case .game(let game): return shown.contains(game) ? item : nil
            case .group(let group):
                let games = group.games.filter(shown.contains)
                return games.count > 1 ? item : games.first.map(SectionItem.game)
            }
        }
    }
}

/// How many times each game has been opened, kept on the iPad, for the grown-ups' Most played list.
enum PlayCounts {
    static let key = "playCounts"

    static func all(_ defaults: UserDefaults = .standard) -> [Activity: Int] {
        let stored = defaults.dictionary(forKey: key) as? [String: Int] ?? [:]
        return Dictionary(uniqueKeysWithValues: stored.compactMap { name, count in Activity(rawValue: name).map { ($0, count) } })
    }

    static func add(_ game: Activity, _ defaults: UserDefaults = .standard) {
        var stored = defaults.dictionary(forKey: key) as? [String: Int] ?? [:]
        stored[game.rawValue, default: 0] += 1
        defaults.set(stored, forKey: key)
        defaults.set(defaults.integer(forKey: totalKey) + 1, forKey: totalKey)
    }

    /// Every play adds one, so the menus (watching it with @AppStorage) redraw their New! badges.
    static let totalKey = "playsTotal"
}

/// The New! badge: a game that came in an update and hasn't been opened yet. The first time this runs, the games
/// already in the app count as known, except the ones from the latest update, so only those (and later ones) get it.
enum NewGames {
    static let knownKey = "knownGames"

    /// The games the update that brought the New! sticker added, so they get it on that first launch. Games added
    /// after that are new without being listed: they aren't among the games known on that first launch.
    static let latest: Set<Activity> = [.abacus, .shapes, .shades]

    static func isNew(_ game: Activity, _ defaults: UserDefaults = .standard) -> Bool {
        known(defaults).contains(game) == false && PlayCounts.all(defaults)[game, default: 0] == 0
    }

    /// What Coco says on the home screen when new games have come in. Once per batch, so it stays exciting.
    static let announcement = "Snap snap! There's a new game! Can you find the sparkle?"
    static let announcedKey = "announcedNewGames"

    /// True once for each batch of new games she can see (not hidden for her age): the first time home opens with them.
    static func shouldAnnounce(hiding hidden: String, _ defaults: UserDefaults = .standard) -> Bool {
        let hiddenGames = Ages.hidden(hidden)
        let new = Set(Activity.allCases.filter { isNew($0, defaults) && !hiddenGames.contains($0) }.map(\.rawValue))
        let told = Set(defaults.stringArray(forKey: announcedKey) ?? [])
        guard !new.isSubset(of: told) else { return false }
        defaults.set(told.union(new).sorted(), forKey: announcedKey)
        return true
    }

    private static func known(_ defaults: UserDefaults) -> Set<Activity> {
        if let stored = defaults.stringArray(forKey: knownKey) { return Set(stored.compactMap { Activity(rawValue: $0) }) }
        let known = Set(Activity.allCases).subtracting(latest)
        defaults.set(known.map(\.rawValue).sorted(), forKey: knownKey)
        return known
    }
}
