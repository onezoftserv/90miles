"""Paints the almendrón as it sails (la-balsa-de-verdad): a red 1950s sedan with its roof sawn off, lashed
between four oil drums, its bow north like every other vessel's, so its tail fins and its bumper face us and
the crew rides on its two benches. car.png is the same car seen from the side, on its spot ashore.

The deck the rules know, 64x32 px, lies in the middle of each 96x80 frame. No maker's mark, no plate number.
Colours are the letters of paint.KEYS; no packs, standard library only, the same bytes every run.

Usage: python -I tools/art/almendron.py [names] [--out tools/art/fixes]
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

from paint import canvas, dot, ellipse, key_at, line, noise, outline, rect, stamp  # noqa: E402
from rafts import PINE, crack, lashing, painter, plank  # noqa: E402
from vessels import flaked  # noqa: E402

MIDDLE = 48
# Half the car's width at a row: narrow at the nose, full from the windscreen back.
NOSE, SCREEN, TRUNK, TAIL = 11, 24, 47, 58
BLUE_DRUM, RUST_DRUM = "zlUUi", "To3Bb"
CHIPPED = {"R": "3", "r": "B", "m": "3"}


def half(y):
    if y < NOSE:
        return 0.0
    if y < SCREEN:
        t = (SCREEN - y) / (SCREEN - NOSE)
        return 27.0 - 7.0 * t * t - (5.0 if y == NOSE else 2.0 if y == NOSE + 1 else 0.0)
    return 27.0


def drum(image, x, y, ramp, salt, rust=0.0):
    """An oil drum lying along the car, seen from above and behind: 12 wide, its end facing us."""
    high, light, base, shade, dark = ramp
    for row in range(23):
        for col in range(12):
            key = high if col == 3 else light if col < 6 else base if col < 9 else shade
            if row in (6, 14):
                key = {high: light, light: base, base: shade, shade: dark}[key]
            elif rust and noise(col // 3, row // 3, salt) < rust and noise(col, row, salt) < 0.8:
                key = "3" if col < 6 else "B"
            dot(image, x + col, y + row, key)
    # its end: a disc with a rim and the bung
    ellipse(image, x + 5.5, y + 22.5, 6.2, 4.6, base)
    ellipse(image, x + 5.5, y + 23, 5, 3.6, shade)
    ellipse(image, x + 6, y + 23.4, 4, 2.6, dark)
    stamp(image, (light + base,), x + 6, y + 22)


def body(image):
    """The car's red skin: the bonnet, the doors' sills and the fins, lit from the top left."""
    for y in range(NOSE, TAIL):
        wide = half(y)
        for x in range(96):
            off = x + 0.5 - MIDDLE
            if abs(off) >= wide:
                continue
            side = off / wide
            key = "R" if side < 0.45 else "r"
            if off < -wide + 1:
                key = "m"
            elif off > wide - 2:
                key = "p" if off > wide - 1 else "b"
            dot(image, x, y, key)
    # the bonnet: two wings, the hump between them and its chrome spear
    for y in range(NOSE + 1, SCREEN):
        for edge, light, shade in ((-15, "r", "m"), (14, "p", "R")):
            dot(image, MIDDLE + edge, y, light)
            dot(image, MIDDLE + edge + 1, y, shade)
        dot(image, MIDDLE - 1, y, "w" if y < NOSE + 8 else "C")
        dot(image, MIDDLE, y, "a")
    for x in range(MIDDLE - 12, MIDDLE - 2):
        dot(image, x, NOSE + 2, "m")


def cabin(image, state):
    """The open inside: the screen, the wheel, two benches of cream leather."""
    rect(image, 25, 24, 46, 28, "p")
    rect(image, 25, 24, 46, 1, "n")
    # the windscreen, leaning toward us, in a chrome frame
    for row, inset in enumerate((3, 2, 2, 1, 1, 0)):
        left, right = 25 + inset, 70 - inset
        for x in range(left, right + 1):
            t = (x - left) / (right - left)
            key = "x" if (x + row) % 17 in (3, 4, 5, 9) else ("z" if t < 0.55 else "M")
            dot(image, x, 18 + row, key)
        dot(image, left, 18 + row, "w")
        dot(image, right, 18 + row, "s")
        dot(image, MIDDLE, 18 + row, "C")
    line(image, 28, 17, 67, 17, "w")
    line(image, 25, 24, 70, 24, "C")
    # the dashboard and the wheel
    rect(image, 25, 25, 46, 3, "r")
    line(image, 25, 25, 70, 25, "R")
    for x in (50, 54, 58):
        rect(image, x, 26, 2, 1, "4")
    stamp(image, ("..kkkkk..", ".k.....k.", "k...C...k", "k.CCsCC.k", ".k..C..k.", "..kkkkk.."), 30, 25)
    for top in (33, 43):
        for y in range(8):
            for x in range(26, 70):
                t = (x - 26) / 43
                key = "W" if t < 0.35 else "4" if t < 0.8 else "S"
                if y >= 6:
                    key = "6" if t > 0.7 else "t"
                elif (x - 26) % 7 == 6:
                    key = "t"
                elif y == 0:
                    key = "1"
                dot(image, x, top + y, key)
    if state:
        crack(image, [(33, 44), (36, 46), (35, 48)], "b")
        rect(image, 58, 35, 5, 3, "a")
        crack(image, [(60, 18), (57, 20), (58, 22)], "w")
    if state:
        bilge(image, ((29, 32), (41, 42)) if state == 1 else ((29, 32), (37, 42), (45, 51)))


def bilge(image, bands):
    """The sea on the car's floor, in the same blues as in the other hulls: what the benches leave of it."""
    for top, bottom in bands:
        for x in range(26, 70):
            brim = top + (noise(x // 5, top, 8) < 0.4 and bottom > top + 1)
            for y in range(brim, bottom + 1):
                key = "x" if y == brim else "Q" if noise((x + y) // 6, y // 3, 9) > 0.72 else "N"
                dot(image, x, y, key)
        for x in (33 + top % 5, 55 - top % 7):
            line(image, x, bottom - 1, x + 3, bottom - 1, "w")
            dot(image, x - 1, bottom, "x")
            dot(image, x + 4, bottom, "x")


def tail(image, state):
    """The boot under its boards, the fins and their lamps, the bumper, and the propeller on the shaft."""
    for index, y in enumerate((52, 55)):
        for x in range(27, 69):
            dot(image, x, y, "T" if x < 50 else "t")
            dot(image, x, y + 1, "t" if (x * 7 + index) % 11 else "6")
            dot(image, x, y + 2, "B")
        for x in (30, 65):
            dot(image, x, y + 1, "D")
    if state:
        rect(image, 52, 55, 9, 3, "p")
        dot(image, 51, 56, "4")
    # the back of the car
    rect(image, 22, 58, 52, 6, "r")
    line(image, 22, 58, 73, 58, "R")
    rect(image, 60, 59, 14, 5, "b" if state else "r")
    line(image, 22, 63, 73, 63, "p")
    rect(image, 42, 59, 12, 4, "E")
    line(image, 42, 62, 53, 62, "a")
    # the fins: two ridges that grow toward us and end in a red bullet of a lamp
    for y in range(34, 62):
        wide = 2 + (y > 40) + (y > 47)
        for left, keys in ((21, "mRRr"), (75 - wide, "RRrp")):
            for col in range(wide):
                dot(image, left + col, y, keys[col])
            dot(image, left + (wide if left < 48 else -1), y, "p" if left < 48 else "b")
    for x in (23, 73):
        stamp(image, (".www.", "woooC", "woyoC", "wRoRs", "wRRRs", "CrRrs", "Crrrs", ".sss."), x - 2, 54)
    if state == 2:
        rect(image, 72, 55, 3, 6, "n")
    # the bumper with its two bullets
    rect(image, 20, 64, 56, 1, "w")
    rect(image, 20, 65, 56, 2, "s")
    rect(image, 20, 67, 56, 1, "d")
    for x in (32, 60):
        stamp(image, (".wC.", "wwCs", "wCss", ".sd."), x, 63)
    if state == 2:
        rect(image, 62, 64, 14, 4, ".")
        stamp(image, ("sd..", "ssd.", ".ssd", "..sd", "...d"), 61, 65)


def car(state):
    image = canvas(96, 80)
    rust = 0.06 + 0.12 * state
    for x, y, ramp, salt in ((9, 13, BLUE_DRUM, 1), (75, 13, RUST_DRUM, 2), (9, 40, RUST_DRUM, 3), (75, 40, BLUE_DRUM, 4)):
        if state == 2 and salt == 4:
            continue
        drum(image, x, y, ramp, salt, rust)
    body(image)
    cabin(image, state)
    tail(image, state)
    # two poles under the car hold the drums; their lashings show over the sills
    for y in (18, 29, 43, 50):
        for left in (17, 72):
            if state == 2 and left == 72 and y > 40:
                continue
            stamp(image, (".TT..TT", "T66TT66", "6bb66bb"), left, y)
    if state:
        flaked(image, 20, 11, 56, 53, 31, 0.1 * state, CHIPPED)
        for x, y in ((36, 13), (58, 19)):
            stamp(image, (".aa.", "aada", ".dd."), x, y)
    if state == 2:
        stamp(image, ("T..", ".t.", ".t6", "..6"), 73, 46)
    # the propeller, on the shaft that was the car's
    stamp(image, ("...dd...", ".33dd33.", "36.dd.63", "...dd..."), 44, 68)
    return outline(image, "n")


SHEETS = {"structures/car_deck": (lambda: car(0), lambda: car(1), lambda: car(2))}


if __name__ == "__main__":
    sys.exit(painter(SHEETS, "almendron.py", __doc__))
