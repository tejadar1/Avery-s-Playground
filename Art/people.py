"""Full-body people for scenes (Stories pages stand their pictures on the ground, where a face alone looks like a
floating head). Each keeps its face picture (Art/pictures/<name>.svg) on top of a body drawn here in Avery's style:
one thick outline round the figure, clothes in two tones, hands and shoes. Writes Art/pictures/<name>-full.svg.

    python3 Art/people.py && node Art/render.js
"""
import re
from pathlib import Path

PICTURES = Path(__file__).parent / "pictures"
O = "#4A2C2A"
SKIN, SKIN_SHADE = "#F6CFA8", "#E8B184"

# name: (face, adult, top and its shade, bottom and its shade or None for a dress, shoes)
PEOPLE = {
    "girl": ("girl", False, ("#F49AC1", "#E07DA6"), None, "#F7A8C4"),
    "boy": ("boy", False, ("#73B3F2", "#528FD6"), ("#5C6BC0", "#4A57A8"), "#F39A5B"),
    "mom": ("mom", True, ("#B9A6E8", "#9A85D6"), None, "#F49AC1"),
    "mom-laugh": ("mom-laugh", True, ("#B9A6E8", "#9A85D6"), None, "#F49AC1"),
    "dad": ("dad", True, ("#7FCB8E", "#5FAE72"), ("#5C6BC0", "#4A57A8"), "#7A4A2E"),
    "grandma": ("grandma", True, ("#F7A8C4", "#E388AB"), None, "#968FA8"),
    "grandpa": ("grandpa", True, ("#C99561", "#A87444"), ("#968FA8", "#7D7690"), "#7A4A2E"),
}


def limb(points, width, color):
    """A rounded arm or leg: an outline stroke, then the color inside it."""
    d = "M" + " L".join(f"{x} {y}" for x, y in points)
    return (f'<path d="{d}" fill="none" stroke="{O}" stroke-width="{width + 7}" stroke-linecap="round" stroke-linejoin="round"/>'
            f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round" stroke-linejoin="round"/>')


def shaded(d, fill, shade, cid, cx, cy, rx, ry):
    return (f'<clipPath id="{cid}"><path d="{d}"/></clipPath><path d="{d}" fill="{fill}"/>'
            f'<ellipse clip-path="url(#{cid})" cx="{cx}" cy="{cy}" rx="{rx}" ry="{ry}" fill="{shade}"/>'
            f'<path d="{d}" fill="none" stroke="{O}" stroke-width="5" stroke-linejoin="round"/>')


def person(face, adult, top, bottom, shoes):
    tall = 1.0 if adult else 0.8          # a child's body is shorter
    hem = 190 + 120 * tall                # where the top or dress ends
    feet = hem + (80 if adult else 62)    # where the legs end
    out = []
    # Legs (in trousers or bare), then shoes
    leg = bottom[0] if bottom else SKIN
    for x in (102, 138):
        out.append(limb([(x, hem - 30), (x, feet)], 24, leg))
        out.append(f'<ellipse cx="{x + (-6 if x < 120 else 6)}" cy="{feet + 8}" rx="20" ry="11" fill="{shoes}" stroke="{O}" stroke-width="4.5"/>')
    if bottom:  # trousers: one shape over the tops of the legs
        out.append(shaded(f"M88 {hem - 40} L152 {hem - 40} L152 {hem + 18} L88 {hem + 18} Z", bottom[0], bottom[1], "b", 120, hem + 30, 60, 20))
    # Arms down at the sides, sleeves in the top's color, hands at the ends
    for side in (-1, 1):
        sx, hx = 120 + side * 44, 120 + side * 58
        out.append(limb([(sx, 200), (hx, 200 + 70 * tall)], 20, top[0]))
        out.append(f'<circle cx="{hx}" cy="{200 + 70 * tall + 14}" r="12" fill="{SKIN}" stroke="{O}" stroke-width="4.5"/>')
    # The top, or a dress flaring out to its hem
    flare = 30 if bottom is None else 6
    d = (f"M86 192 Q120 178 154 192 L{154 + flare} {hem} Q120 {hem + 12} {86 - flare} {hem} Z")
    out.append(shaded(d, top[0], top[1], "t", 120, hem + 14, 90, 38))
    out.append(f'<path d="M104 190 Q120 200 136 190" fill="none" stroke="{top[1]}" stroke-width="4" stroke-linecap="round"/>')  # a collar line
    # The face on top, as it is everywhere else in the app
    svg = (PICTURES / f"{face}.svg").read_text()
    inner = svg[svg.index(">", svg.index("<svg")) + 1: svg.rindex("</svg>")]
    inner = re.sub(r'id="([^"]+)"', r'id="f\1"', inner)
    inner = re.sub(r'url\(#([^)]+)\)', r'url(#f\1)', inner).replace('href="#', 'href="#f')
    height = feet + 24
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 240 {height:.0f}">\n'
            f'  <!-- {face}, full body for scenes: the face picture on a body drawn by Art/people.py -->\n'
            + "\n".join(out) +
            f'\n<svg x="20" y="0" width="200" height="200" viewBox="0 0 200 200">{inner}</svg>\n</svg>\n')


if __name__ == "__main__":
    for name, (face, adult, top, bottom, shoes) in PEOPLE.items():
        (PICTURES / f"{name}-full.svg").write_text(person(face, adult, top, bottom, shoes))
