"""Lists every line Coco can say, one per line, for Voice/make.py to record. Spanish lines start with "es:";
"book:" lines are Bella, who reads, names things and teaches (letters, numbers, words, colors); Coco does the silly cheering.

Run from the repo root after changing what Coco says: python3 Voice/lines.py > Voice/lines.txt
Plain strings are taken from the Swift source; lines built from data (numbers, names) are spelled out below.
Lines that don't get a recording, like hints shown only in Coco's bubble, cost a little but do no harm.
"""
import re
from pathlib import Path

app = Path(__file__).resolve().parent.parent / "AverysPlayground"
# ColoringArt.swift is drawing data (SVG paths), not words
src = {p.name: p.read_text() for p in (app / "Activities").glob("*.swift") if p.name != "ColoringArt.swift"}
theme = (app / "Support" / "Theme.swift").read_text() + (app / "Support" / "Customers.swift").read_text()
lines = set()


def literals(text):
    return re.findall(r'"((?:[^"\\]|\\.)*)"', text)


# Plain strings Coco might say in English. The Spanish ones are listed below.
english = {name: text for name, text in src.items() if name != "SpanishView.swift"}
english["StoriesView.swift"] = english["StoriesView.swift"].split("static let spanish")[0]
# Clap It's word table is beats and spellings, recorded below from the IPA, not lines to say as they are
clap_table = english["ClapView.swift"].split("static let words")[1].split("static let colors")[0]
english["ClapView.swift"] = english["ClapView.swift"].replace(clap_table, "")
for text in list(english.values()) + [theme]:
    for s in literals(text):
        if "\\(" in s or "{name}" in s or not re.search(r"[A-Za-z]", s) or s.endswith(":"):  # "spell:" and such are Practice keys
            continue
        if re.fullmatch(r"[a-z0-9]+(\.[a-z0-9]+)+|[a-z]{2}-[A-Z]{2}|(Icon|Picture)-.*", s):
            continue  # SF Symbol names, language codes, asset names
        lines.add(s)



def story_lines(stories, prefix=""):
    """Story titles, pages, and each word as the finger reaches it (with punctuation trimmed, as the app does)."""
    found = set(re.findall(r'title: "([^"]+)"', stories))
    for page in re.findall(r'text: "([^"]+)"', stories):
        found.add(page)
        found.update(w for w in (w.strip(".,!?;:'\"¿¡") for w in page.split(" ")) if w)
    return {prefix + line for line in found}


# English books are read by the storyteller ("book:"); Coco only says a book's name when its cover is tapped.
lines |= story_lines(english["StoriesView.swift"], "book:")
# Loud words in capitals (BOOM!) are read lowercase with an exclamation mark, said with gusto
lines.update("book:" + w.lower() + "!" for w in re.findall(r"\b[A-Z]{2,}\b", " ".join(re.findall(r'text: "([^"]+)"', english["StoriesView.swift"]))))
lines.update({"book:The end!", "book:That's right!"})

# Spanish, in Coco's Spanish voice: the stories, the end, and the Spanish cards with their English meanings.
lines |= story_lines(src["StoriesView.swift"].split("static let spanish")[1], "es:")
lines.add("es:¡Colorín colorado, este cuento se ha acabado!")
spanish = src["SpanishView.swift"]
# English meanings are said in Bella's voice ("book:"), right after the Spanish
for es, en in re.findall(r'SpanishWord\(spanish: "([^"]+)", english: "([^"]+)"', spanish):
    if "\\(" not in es:  # "Me llamo \(Kid.name)" is below, with the child's name
        lines.update({"es:" + es, "book:" + en})
titles = dict(re.findall(r'case \.(\w+): "([^"]+)"', spanish.split("var title")[1].split("var english")[0]))
meanings = dict(re.findall(r'case \.(\w+): "([^"]+)"', spanish.split("var english")[1].split("var picture")[0]))
for case, title in titles.items():
    lines.update({"es:" + title, "book:" + meanings[case]})

# Letter tracing: the letter's name, said before a silly cheer when it's traced
lines.update(f"book:{letter}!" for letter in "ABCDEFGHIJKLMNOPQRSTUVWXYZ")  # in Bella's voice

# Each letter's sound for Spell and Sound it out, recorded from its IPA ("sound:æ"); see make.py
lines.update("sound:" + ipa for ipa in re.findall(r'"\w": \("([^"]+)", "[^"]+"\)', src["ReadingView.swift"]))

# Clap It: each beat of a word, recorded from its IPA like the letter sounds, and the word in Bella's voice
clap = src["ClapView.swift"]
lines.update("sound:" + ipa for beats in re.findall(r'beats: \[([^\]]+)\]', clap) for ipa in re.findall(r'"([^"]+)"', beats))
lines.update("book:" + word for word in re.findall(r'Word\(text: "(\w+)"', clap))

# Bake Shop: Bella names each frosting color as it's picked
lines.update("book:" + kind for kind in re.search(r"enum Frosting: String, CaseIterable \{ case ([\w, ]+) \}", src["BakeView.swift"]).group(1).split(", "))

numbers = range(1, 21)
lines.update(f"book:{n}" for n in numbers)  # counting, in Bella's voice
lines.update(f"Let's count to {n}!" for n in range(1, 11))

for letter, word, phrase in re.findall(r'Letter\(letter: "(\w)", word: "([^"]+)", picture: "[^"]+"(?:, phrase: "([^"]+)")?\)', src["ABCView.swift"]):
    lines.add("book:" + (phrase or f"{letter} is for {word}!"))  # in Bella's voice

for word in re.findall(r'ReadingWord\(text: "(\w+)"', src["ReadingView.swift"]):
    lines.update({f"book:{word}! You read it!", f"Hee hee, that's a {word}!", f"book:{word}! You spelled it!", "book:" + word})

# Spell's other levels and her own words; a name other than Avery's says just "You spelled it!" (Kid.unnamed)
for word in re.findall(r'ReadingWord\(text: "(\w+)"', src["SpellView.swift"]) + ["Avery"]:
    lines.update({f"book:{word}! You spelled it!", "book:" + word})
lines.add("book:You spelled it!")
# Read: Bella reads each sentence and each word, and the two-letter sounds like sh as a finger slides over them
read_along = src["ReadAlongView.swift"]
for text in re.findall(r'Sentence\(text: "([^"]+)"', read_along):
    text = text.replace("{name}", "Avery")  # recorded for Avery; another name is said by the device voice
    lines.add("book:" + text)
    lines.update("book:" + re.sub(r"[^a-z]", "", w.lower()) for w in text.split())
lines.update("sound:" + ipa for ipa in re.findall(r'"\w\w": "([^"]+)"', read_along))

# Trace's Words
lines.update(f"book:{w}{end}" for w in re.findall(r'ReadingWord\(text: "(\w+)"', src["ReadingView.swift"]) for end in ["!", "! You wrote it!"])

# Rhyme Time: Coco asks, Bella says the answer
rhyme = src["RhymeView.swift"]
groups = [re.findall(r'text: "(\w+)"', g) for g in re.findall(r'\[(\.init\(text: [^\]]+)\]', rhyme)]
for group in groups:
    for a in group:
        lines.add(f"Which one rhymes with {a}?")
        lines.update(f"book:{a} and {b} rhyme!" for b in group if b != a)
for word in re.findall(r'text: "(\w+)"', rhyme):
    lines.update({f"Hee hee, that's a {word}!", f"book:{word}!"})

# What's Next?, Sort It and Feelings: Bella names the picture; the "Hee hee" lines name the wrong one
for word in re.findall(r'text: "(\w+)"', src["PatternView.swift"]):
    lines.update({f"book:{word}!", f"Hee hee, not the {word}!"})
for word in re.findall(r'"(\w+)"', src["SortView.swift"].split("static let all")[1].split("private static")[0]):
    lines.add("book:" + ("ice cream" if word == "icecream" else word) + "!")
for sort in re.findall(r'Basket\(name: "([^"]+)"[^\n]+\n\s+right: Basket\(name: "([^"]+)"', src["SortView.swift"]):
    lines.add(f"{sort[0].capitalize()} or {sort[1]}?")
feelings = src["FeelingsView.swift"]
for name, help in re.findall(r'Feeling\(name: "(\w+)", face: "[^"]+", group: "\w+", help: "([^"]+)"', feelings):
    lines.update({f"Which one feels {name}?", f"Hee hee, that one feels {name}!", "book:" + help})
lines.update(f"{text} How would you feel?" for text in re.findall(r'FeelingMoment\(text: "([^"]+)"', feelings))

# Team Up: I Spy's clues
for clue in re.findall(r'"\w+": "([^"]+)"', src["ISpyView.swift"]):
    lines.update({f"Stars, I spy {clue}!", f"Hearts, I spy {clue}!", f"Hee hee, not that one! I spy {clue}!"})
# Coco Hop: how many beans she got on the way up (one is its own line in the app)
lines.update(f"You got {n} beans! Snap snap, you climbed to the clouds!" for n in [0] + list(range(2, 10)))

colors = src["ColorsView.swift"]
for page in re.findall(r'ColoringPage\(name: "([^"]+)"|^\s+name: "([^"]+)",', colors, re.M):
    name = page[0] or page[1]
    lines.update({f"A {name}!", f"Wowza! You colored the whole {name}!"})
for name, example in re.findall(r'NamedColor\(name: "([^"]+)", color: [^,]+, exampleName: "([^"]+)"\)', colors):
    lines.add(f"book:{name}! Like {example}.")

hair = src["HairSalonView.swift"]
styles = hair.split("enum HairStyle")[1].split("\nenum ")[0]
lines.update(f"{name}! So cute!" for name in re.findall(r'case \.\w+: "([^"]+)"', styles.split("var name")[1].split("}")[0]))

dress = src["DressUpView.swift"]
cheers = literals(re.search(r"static let cheers = \[([^\]]+)\]", dress).group(1))
items = [i for enum in re.findall(r"enum \w+: String, CaseIterable \{([^}]+)\}", dress) for i in re.findall(r'\w+ = "([^"]+)"', enum)]
for item in items:
    lines.update(f"{item}! {cheer}" for cheer in cheers)

for song in re.findall(r'name: "([^"]+)", picture:', src["PianoView.swift"]):
    lines.update({f"book:{song}!", f"You played {song}! Holy guacamole, what a song!"})

# Math's four kinds of problems (MathProblem): questions in Coco's voice, solutions in Bella's
for one, many in re.findall(r'Food\(picture: "[^"]+", one: "([^"]+)", many: "([^"]+)"\)', src["MathView.swift"]):
    count = lambda n: f"{n} {one if n == 1 else many}"
    for a in range(1, 6):
        for b in range(1, 6):
            lines.add(f"Coco has {count(a)}. Mochi brings {b} more. How many now?")
    lines.update(f"Who has {which} {many}, Coco or Mochi?" for which in ["more", "fewer"])
    for whole in range(2, 7):
        for part in range(1, whole):
            lines.add(f"Coco has {count(whole)}. {part} {'is' if part == 1 else 'are'} on the plate. How many are in the box?")
            lines.add(f"Coco has {count(whole)}. Mochi eats {part}. How many are left?")
for a in range(1, 6):
    for b in range(1, 6):
        lines.add(f"book:{a} plus {b} is {a + b}!")
for whole in range(2, 7):
    for part in range(1, whole):
        lines.update({f"book:{part} and {whole - part} make {whole}!", f"book:{whole} take away {part} is {whole - part}!"})
lines.update(f"book:{who} has {which}!" for who in ["Coco", "Mochi"] for which in ["more", "fewer"])
lines.update(f"Hee hee, not {n}!" for n in range(0, 11))

bingo = re.findall(r'BingoTile\(word: "([^"]+)"', src["BingoView.swift"])
for a in bingo:
    lines.update({f"book:{a}!", f"Hee hee, the {a} isn't on your card.", f"Snap! I need the {a}!", f"Hee hee, that's not the {a}!"})
    lines.update(f"{a} and {b}!" for b in bingo)

# Coco says hi to each customer by name: the friends at the salon and in dress up, and the dentist's animals
friends = re.findall(r'Friend\(name: "([\w ]+)"', (app / "Support" / "Customers.swift").read_text())
patients = re.findall(r'case \.(?:lion|bear|bunny|kitty): "(\w+)"', src["DentistView.swift"])
lines.update(f"Hi {name}!" for name in friends + patients + ["Avery"])

# The child's name (Kid.swift): lines with it are recorded for Avery, and also without it, for any other name
lines.update({"es:Me llamo Avery", "book:My name is Avery", "All done! Sweet dreams, Avery!", "Avery! You wrote your name!",
              "Yawn! Time to rest. Goodnight, Avery!", "Yawn! Time to rest. Goodnight!"})


def unnamed(line, name="Avery"):
    out = line.replace(f"Hi {name}!", "Hi!").replace(f", {name}!", "!").replace(f"{name}! ", "")
    return out if out != line else None


for line in [l for l in lines if "Avery" in l]:
    if unnamed(line):
        lines.add(unnamed(line))
tools = re.search(r'enum DentistTool.*?\n(.*?)\n', src["DentistView.swift"]).group(1)
lines.update(f"book:{name}!" for name in re.findall(r'= "(\w+)"', tools))

# Car Wash and Dino Dig: Bella names the wash tools; Coco greets each vehicle and each dino that hatches
wash = src["CarWashView.swift"]
lines.update(f"book:{name}!" for name in re.findall(r'= "(\w+)"', re.search(r'enum WashTool.*?\n(.*?)\n', wash).group(1)))
for name in re.findall(r'case \.\w+: "([^"]+)"', wash.split("var name")[1].split("var picture")[0]):
    lines.add(f"Vroom vroom! Here comes a muddy {name}!")
dig = src["DinoDigView.swift"]
for name in re.findall(r'case \.\w+: "([^"]+)"', dig.split("var name")[1].split("}")[0] + "}"):
    lines.add(f"ROAR! It's a baby {name}! Hello, little dino!")
    lines.add(f"You dug up a {name} fossil! Dinosaurs lived long, long ago!")
# Super Coco brings the balloon back to her (recorded for Avery)
lines.add("Caught it! Give the balloon back to Avery!")

# Discover: In, On, Under asks for each toy and place; Ramps counts the floor; Bella names the life cycle stages
positions = src["PositionsView.swift"]
places = re.findall(r'case \.\w+: "([a-z ]+(?:table|box))"', positions)
toys = re.findall(r'"(\w+)"', re.search(r"static let toys = \[([^\]]+)\]", positions).group(1))
for toy in toys:
    for place in places:
        lines.update({f"Put the {toy} {place}.", f"Yes! The {toy} is {place}!"})
lines.update(f"Oops, that's {place}! Try again." for place in places)
lines.update(f"It went all the way to number {n}!" for n in range(1, 7))

# Bella says a home choice's or a group's name as it's tapped, for a child who can't read yet
for path, start in [("Activity.swift", "enum HomeSection"), ("GameGroup.swift", "enum GameGroup")]:
    titles = (app / "App" / path).read_text().split(start)[1].split("var title: String {")[1].split("}")[0]
    lines.update("book:" + t for t in re.findall(r'case \.\w+: "([^"]+)"', titles))
# Coco's home-screen line when new games come in (App/GameGroup.swift)
lines.add(re.search(r'static let announcement = "([^"]+)"', (app / "App" / "GameGroup.swift").read_text()).group(1))
# Abacus: make each number on the soroban rod, then Make 10 on the ten-frame (counting on is Bella's numbers)
for n in range(1, 10):
    lines.add(f"Make {n}!")
    lines.add(f"Five and {n - 5} make {n}!" if n > 5 else "Five! The top bead is five!" if n == 5 else f"{n}! You made {n}!")
    lines.update({f"Here are {n}. Fill it up to 10!", f"{n} and {10 - n} make 10!"})
# Shapes: Bella names each shape as it's picked up, and Coco cheers when it fits
for shape in re.search(r"case (circle[^\n]+)", src["ShapesView.swift"]).group(1).split(", "):
    lines.update({"book:" + shape, f"The {shape} fits! Snap snap!"})
# Light to Dark: one round per color
for color in re.findall(r'\("(\w+)", [\d.]+, [\d.]+, [\d.]+\)', src["ShadesView.swift"]):
    lines.update({f"Find the lightest {color}!", f"Light to dark! Beautiful {color}!"})
life = src["LifeCycleView.swift"]
lines.update("book:" + name for name in re.findall(r'name: "(\w+)"', life))
lines.update("book:" + song for song in re.findall(r'song: "([^"]+)"', life))

# Bella names things: the trays and tools in the salons and Dress Up, the crayons in Draw, and the stickers
for name in ["HairSalonView.swift", "NailSalonView.swift", "DressUpView.swift"]:
    for block in re.findall(r"var name: String \{(.*?)\n    \}", src[name], re.S):
        lines.update("book:" + n for n in re.findall(r'case \.\w+: "([^"]+)"', block))
lines.update("book:" + n for n in re.findall(r'\("(\w+)", (?:Color|\.white)', src["DrawingView.swift"]))
lines.update("book:" + n for n in literals(src["StickerBookView.swift"].split("static let all = [")[1].split("]")[0]))

print("\n".join(sorted(lines)))
