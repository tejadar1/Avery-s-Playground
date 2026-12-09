"""Whole animals for scenes (a toy on a table, a cat on a scale, a kitty up a tree): their pictures are faces, fine on
a card but a floating head on a table. Each keeps its face (Art/pictures/<name>.svg) on a sitting body drawn here in
the house style: the body in two tones, a lighter tummy, paws and a tail. Writes Art/pictures/<name>-full.svg.

    python3 Art/animals.py && node Art/render.js
"""
import re
from pathlib import Path

PICTURES = Path(__file__).parent / "pictures"
O = "#4A2C2A"

# name: (body, its shade, tummy or None, tail: (path, width, color) or None)
ANIMALS = {
    "cat": ("#F2A04A", "#D9822E", "#FFE6C7", ("M150 250 C185 245 190 205 172 185", 16, "#F2A04A")),
    "dog": ("#D9A66C", "#B98650", "#FFF4DC", ("M156 232 C175 226 184 212 186 196", 14, "#D9A66C")),
    "bear": ("#B07A4F", "#8A5A36", "#E8B57E", None),
    "mouse": ("#B9B4C7", "#968FA8", "#E4E1EC", ("M150 255 C190 262 200 232 186 206", 6, "#F7A8C4")),
    "elephant": ("#B9B4C7", "#968FA8", None, ("M156 238 C172 248 180 252 186 262", 6, "#968FA8")),
}


def animal(name, body, shade, tummy, tail):
    out = []
    if tail:  # behind the body
        d, width, color = tail
        out.append(f'<path d="{d}" fill="none" stroke="{O}" stroke-width="{width + 7}" stroke-linecap="round"/>')
        out.append(f'<path d="{d}" fill="none" stroke="{color}" stroke-width="{width}" stroke-linecap="round"/>')
    # Hind feet out to the sides, the round sitting body, a tummy, front paws
    for cx in (52, 148):
        out.append(f'<ellipse cx="{cx}" cy="266" rx="26" ry="16" fill="{body}" stroke="{O}" stroke-width="5"/>')
    out.append(f'<clipPath id="b"><ellipse cx="100" cy="222" rx="64" ry="56"/></clipPath>'
               f'<ellipse cx="100" cy="222" rx="64" ry="56" fill="{body}"/>'
               f'<ellipse clip-path="url(#b)" cx="100" cy="290" rx="90" ry="40" fill="{shade}"/>')
    if tummy:
        out.append(f'<ellipse cx="100" cy="236" rx="34" ry="36" fill="{tummy}"/>')
    out.append(f'<ellipse cx="100" cy="222" rx="64" ry="56" fill="none" stroke="{O}" stroke-width="5"/>')
    for cx in (80, 120):
        out.append(f'<ellipse cx="{cx}" cy="272" rx="16" ry="12" fill="{body}" stroke="{O}" stroke-width="5"/>')
    # The face on top, as it is everywhere else in the app
    svg = (PICTURES / f"{name}.svg").read_text()
    inner = svg[svg.index(">", svg.index("<svg")) + 1: svg.rindex("</svg>")]
    inner = re.sub(r'id="([^"]+)"', r'id="f\1"', inner)
    inner = re.sub(r'url\(#([^)]+)\)', r'url(#f\1)', inner).replace('href="#', 'href="#f')
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 200 290">\n'
            f'  <!-- {name}, whole and sitting, for scenes: the face picture on a body drawn by Art/animals.py -->\n'
            + "\n".join(out) +
            f'\n<svg x="0" y="0" width="200" height="200" viewBox="0 0 200 200">{inner}</svg>\n</svg>\n')


if __name__ == "__main__":
    for name, parts in ANIMALS.items():
        (PICTURES / f"{name}-full.svg").write_text(animal(name, *parts))
