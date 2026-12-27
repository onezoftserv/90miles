"""Paints the coffee window, one of the four places to land (donde-caimos): the shopfront, the street and the sidewalk
it stands on, the lady inside, the three who argue in front, a cat on yesterday's papers; its data file and boards.

Everything is seen from the front and a little from above, light from the top left. The shopfront, the ground and the
window's light on it are flat pieces. The people are stills: a head and a body of the game's kind (people_caimos_b.json)
with the arms drawn on, and one drawn whole.

Usage: python3 -I docs/v2/art/painters/caimos_ventanita.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, mirrored, noise, outline, over, polygon, rect  # noqa: E402
from paint import soft_noise, stamp  # noqa: E402

NAME = "landfall_ventanita"
WIDE = 320
FACADE_H, STREET_H = 60, 106
# The window: its opening, the awning over it and the counter under it.
OPEN_L, OPEN_R, OPEN_T, OPEN_B = 48, 150, 21, 43
WALL = "eNYxC"  # mint limewash: line, shade, foot, body, light
# The bulbs under the awning, burning over the tint (EndingArtData.lights), and the two lanterns.
# The window's light: where it lies on the street, and its cell.
LIGHT_AT, LIGHT_SIZE = (26, 0), (146, 40)
BULBS = ((60, 23), (108, 23), (125, 23), (142, 23))
LANTERNS = ((15, 18), (211, 22))
# The sidewalk's slab, its lit edge and its joint: in the hour before sunrise, and where the window lights it.
SLAB = {"slab": "F", "edge": "E", "joint": "a"}
LIT = {"F": "S", "E": "W", "a": "Z"}
WARM = {"F": "Z", "E": "S", "a": "t"}


# ---- the shopfront

def wall(image):
    seam, shade, foot, body, light = WALL
    for y in range(FACADE_H):
        for x in range(WIDE):
            key = body
            if y > 50 and noise(x // 3, y // 2, 4) < 0.2 + 0.08 * (y - 50):
                key = foot
            dot(image, x, y, key)
    # A cornice and two lines run along the whole street front.
    rect(image, 0, 0, WIDE, 2, "W")
    rect(image, 0, 2, WIDE, 1, "E")
    rect(image, 0, 3, WIDE, 1, seam)
    rect(image, 0, 4, WIDE, 1, shade)
    for y in (8, 10):
        rect(image, 0, y, WIDE, 1, foot)
    # The foot of the wall: a painted band, then the line it stands on.
    rect(image, 0, FACADE_H - 7, WIDE, 1, light)
    rect(image, 0, FACADE_H - 6, WIDE, 4, shade)
    for x in range(WIDE):
        if noise(x // 4, 9) < 0.3:
            dot(image, x, FACADE_H - 4, seam)
    rect(image, 0, FACADE_H - 2, WIDE, 1, seam)
    rect(image, 0, FACADE_H - 1, WIDE, 1, "n")


def pilaster(image, x):
    """A flat cream column between two shops, fluted."""
    rect(image, x - 1, 3, 1, FACADE_H - 4, "e")
    for col, key in enumerate("WW1E1E1EF"):
        rect(image, x + col, 3, 1, FACADE_H - 5, key)
    rect(image, x + 9, 3, 1, FACADE_H - 4, "q")
    rect(image, x, 3, 9, 1, "F")
    rect(image, x - 1, FACADE_H - 8, 11, 1, "q")
    rect(image, x - 1, FACADE_H - 7, 11, 5, "E")
    rect(image, x - 1, FACADE_H - 7, 11, 1, "1")
    rect(image, x + 8, FACADE_H - 7, 2, 5, "F")
    rect(image, x - 1, FACADE_H - 2, 11, 1, "D")


def awning(image, x, y, width, deep, stripes="o1", skirt=4, stripe=8):
    """Striped cloth on a frame: it falls toward us, wider at its foot, and ends in a skirt of round tongues."""
    for row in range(deep):
        t = row / max(deep - 1, 1)
        left, right = round(x + 4 - 4 * t), round(x + width - 4 + 4 * t)
        for xx in range(left, right):
            col = int((xx - left) * width / max(right - left, 1))
            key = stripes[(col // stripe) % 2]
            if row == 0:
                key = {"o": "t", "1": "w"}[key]
            elif row >= deep - 2:
                key = {"o": "B", "1": "5"}[key]
            elif xx >= right - 3:
                key = {"o": "B", "1": "5"}[key]
            dot(image, xx, y + row, key)
        dot(image, left - 1, y + row, "p")
        dot(image, right, y + row, "p")
    rect(image, x + 4, y - 1, width - 8, 1, "p")
    top = y + deep
    for xx in range(x, x + width):
        at, key = (xx - x) % stripe, stripes[((xx - x) // stripe) % 2]
        long = skirt if 1 < at < stripe - 2 else (skirt - 1 if at in (1, stripe - 2) else skirt - 2)
        for row in range(long):
            dot(image, xx, top + row, ({"o": "o", "1": "1"} if row == 0 else {"o": "B", "1": "5"})[key]
                if row < long - 1 or row == 0 else {"o": "B", "1": "5"}[key])
        dot(image, xx, top + long, "p")
    dot(image, x - 1, top, "p")
    dot(image, x + width, top, "p")
    dot(image, x - 1, top + 1, "p")
    dot(image, x + width, top + 1, "p")


def inside(image):
    """What the window shows: a lit wall, a shelf of tins and jars, and the bulbs' glow under the awning."""
    left, right, top, foot = OPEN_L, OPEN_R, OPEN_T, OPEN_B
    for y in range(top, foot):
        for x in range(left, right):
            key = "S" if y < top + 6 else "Z"
            if y > top + 4 and ((y - top) % 4 == 3 or (x + (y - top) // 4 * 3) % 6 == 0):
                key = "t"  # little tiles, their joints warm
            dot(image, x, y, key)
    for x, _y in BULBS:
        ellipse(image, x + 0.5, top + 3, 9, 7, "4")
        ellipse(image, x + 0.5, top + 2.5, 6, 5, "W")
        ellipse(image, x + 0.5, top + 1.5, 3, 3.4, "y")
    # The shelf on the back wall and what stands on it.
    shelf = top + 11
    rect(image, left + 1, shelf, right - left - 2, 1, "6")
    rect(image, left + 1, shelf + 1, right - left - 2, 1, "B")
    tins = "orRoGorRGo"
    x = left + 3
    index = 0
    while x < right - 6:
        if left + 22 < x < left + 50:  # behind her head nothing competes with it
            x += 1
            continue
        key = tins[index % len(tins)]
        tall = 5 + index % 2
        if index % 4 == 3:  # a glass jar of sugar
            stamp(image, ["6666", "wCCs", "w11s", "w11s", "w11s"], x, shelf - 5)
        else:
            rect(image, x, shelf - tall, 4, tall, key)
            rect(image, x, shelf - tall, 1, tall, {"o": "t", "r": "R", "R": "T", "G": "g"}[key])
            rect(image, x + 3, shelf - tall, 1, tall, {"o": "3", "r": "p", "R": "r", "G": "e"}[key])
            rect(image, x, shelf - tall, 4, 1, "W")
            rect(image, x + 1, shelf - tall + 2, 2, 2, "W")
        x += 6
        index += 1


def machine(image, x, y):
    """The espresso machine, all steel: a rounded top with cups warming on it, a dial, two taps and its tray."""
    rows = [
        "...........nyn..............",
        "..........nytyn.............",
        ".......nnnnnnnnnnn..........",
        ".....nnwwwwwwwCCCsnn........",
        "...nnwwwCCCCCCCCsssann......",
        "nnnnnnnnnnnnnnnnnnnnnnnnnnn.",
        "nCwwwwwwwwwwwwwwCCCCCCCsssan",
        "nCwCCCCCCCwwwCCCCCsssssssaan",
        "nCCssCCCCsssaaaassCssssaaaan",
        "nCssrsosyswawwkwawssnnnnaadn",
        "nCssssssssCawwkwaCssnyynaadn",
        "nssssssssssawwwwasssnnnnaadn",
        "nsssssssssssaaaassssaaaaaadn",
        "naaaaaaaaaaaaaaaaaaaaaadddDn",
        "nnnnnnnnnnnnnnnnnnnnnnnnnnnn",
        ".nDsnbbbnnnnnnDsnbbbnnnnDDn.",
        ".nqqnnnnqqqqqqqqnnnnqqqqqqn.",
        ".nqqqwqqqqqqqqqqqwqqqqqqqqn.",
        ".nqqqCqqqqqqqqqqqCqqqqqqqqn.",
        ".nssssssssssssssssssssssssn.",
    ]
    stamp(image, rows, x, y)


def pastry(image, x, y):
    """A small glass case of guava pastries and croquettes, lit from inside."""
    rows = [
        "nnnnnnnnnnnnnnnnnnnn",
        "nwCCCCCCCCCCCCCCCCsn",
        "nwyyyyyyyyyyyyyyyysn",
        "nw4t446tt446tt446tsn",
        "nwttB6ttBttBttB6tBsn",
        "ns6666666666666666sn",
        "nwyyyyyyyyyyyyyyyyan",
        "nw44oo44oo44oo44oosn",
        "nwoo33oo33oo33oo33sn",
        "ns6666666666666666an",
        "nnnnnnnnnnnnnnnnnnnn",
    ]
    stamp(image, rows, x, y)


def cups(image, x, y, count, gap=9):
    """Tiny cups in a row, black coffee to the brim, each with its line and its ear."""
    rows = [".nnnnn..", "nwpbpCn.", "nwwwwCnn", "nwwwCsan", "nwwwCsnn", ".nwCsn..", ".nnnnn.."]
    for index in range(count):
        stamp(image, rows, x + gap * index, y)


def counter(image):
    """The marble shelf in the window, and the wall of patterned tiles under it."""
    left, right = OPEN_L - 5, OPEN_R + 5
    top = OPEN_B
    rect(image, left - 1, top - 1, right - left + 2, 1, "n")
    rect(image, left, top, right - left, 1, "w")
    rect(image, left, top + 1, right - left, 2, "C")
    for x in range(left, right):
        if noise(x // 3, 31) < 0.3:
            dot(image, x, top + 1 + (x // 3) % 2, "s")
    rect(image, left, top + 3, right - left, 1, "s")
    rect(image, left, top + 4, right - left, 1, "n")
    rect(image, left - 1, top, 1, 4, "n")
    rect(image, right, top, 1, 4, "n")
    # Old floor tiles, cream and rust, set in the wall: a diamond in each.
    tile = ["4444o444", "444ooo44", "44ooeoo4", "4ooeYeoo", "44ooeoo4", "444ooo44"]
    foot = FACADE_H - 7
    for y in range(top + 5, foot):
        for x in range(OPEN_L - 2, OPEN_R + 2):
            key = tile[(y - top - 5 + 1) % 6][(x - OPEN_L) % 8]
            if y == top + 5:
                key = {"4": "6", "o": "B", "e": "v", "Y": "v"}[key]
            dot(image, x, y, key)
    rect(image, OPEN_L - 3, top + 5, 1, foot - top - 5, "e")
    rect(image, OPEN_R + 2, top + 5, 1, foot - top - 5, "e")


def lantern(image, x, y):
    """A wall lamp with its iron arm; the game's own light burns in it."""
    stamp(image, [
        "..nnn..",
        ".nqqqn.",
        "nqqqqqn",
        "nWyyyon",
        "nWywyon",
        "nWyyyon",
        ".noyon.",
        "..nnn..",
    ], x, y)


def door(image, x, y, width, height):
    """A closed door of slats with a pane over it, and its step."""
    rect(image, x - 2, y - 2, width + 4, height + 2, "e")
    rect(image, x - 2, y - 2, width + 3, 1, "C")
    rect(image, x - 2, y - 2, 1, height + 1, "C")
    rect(image, x - 1, y - 1, width + 2, height + 1, "n")
    for row in range(height):
        for col in range(width):
            key = "R" if (row % 3) else "r"
            if col in (0, width // 2):
                key = "T" if row % 3 else "R"
            if col in (width // 2 - 1, width - 1):
                key = "p"
            dot(image, x + col, y + row, key)
    rect(image, x, y, width, 6, "u")
    rect(image, x, y, width, 1, "n")
    line(image, x + 2, y + 5, x + 6, y + 1, "9")
    line(image, x + 3, y + 5, x + 7, y + 1, "9")
    rect(image, x, y + 6, width, 1, "b")
    dot(image, x + width // 2 + 2, y + 17, "y")
    dot(image, x + width // 2 + 2, y + 18, "y")
    rect(image, x - 3, y + height, width + 6, 2, "E")
    rect(image, x - 3, y + height, width + 6, 1, "1")
    rect(image, x - 3, y + height + 2, width + 6, 1, "n")


def shutter(image, x, y, width, height):
    """The shop next door, asleep behind its roll-down blind."""
    rect(image, x - 2, y - 2, width + 4, height + 2, "F")
    rect(image, x - 2, y - 2, width + 4, 1, "W")
    rect(image, x + width + 1, y - 1, 1, height + 1, "a")
    rect(image, x - 1, y - 1, width + 2, height + 1, "n")
    for row in range(height):
        key = "CsaD"[row % 4] if row > 4 else "asad"[row % 4]
        rect(image, x, y + row, width, 1, key)
    rect(image, x, y, width, 4, "s")
    rect(image, x, y, width, 1, "C")
    rect(image, x, y + 4, width, 1, "n")
    for col in (width // 3, 2 * width // 3):
        for row in range(5, height):
            dot(image, x + col, y + row, "d")
    rect(image, x + width // 2 - 3, y + height - 3, 6, 2, "D")
    rect(image, x + width // 2 - 2, y + height - 3, 4, 1, "s")


def facade():
    image = canvas(WIDE, FACADE_H)
    wall(image)
    inside(image)
    # The opening's own frame, in the wall's shade.
    for x in (OPEN_L - 3, OPEN_R):
        rect(image, x, OPEN_T - 2, 3, OPEN_B - OPEN_T + 2, "W" if x < OPEN_R else "F")
        rect(image, x + (2 if x < OPEN_R else 0), OPEN_T - 2, 1, OPEN_B - OPEN_T + 2, "n")
    counter(image)
    pastry(image, OPEN_L + 1, OPEN_B - 11)
    machine(image, OPEN_R - 30, OPEN_B - 19)
    cups(image, OPEN_L + 54, OPEN_B - 4, 5)
    # The smell of it, going up.
    for x, y in ((OPEN_L + 57, OPEN_B - 7), (OPEN_L + 67, OPEN_B - 8)):
        stamp(image, ["..w", "..w", ".w.", ".w.", "..w"], x, y - 3)
    awning(image, OPEN_L - 7, 4, OPEN_R - OPEN_L + 14, 13)
    pilaster(image, 26)
    pilaster(image, 164)
    lantern(image, 12, 14)
    door(image, 184, 25, 18, 31)
    lantern(image, 208, 18)
    shutter(image, 226, 17, 74, 36)
    pilaster(image, 306)
    return image


# ---- the ground

def street():
    """Sidewalk, kerb and street in one flat piece; its foot is the sand the wind has brought over the asphalt."""
    image = canvas(WIDE, STREET_H)
    walk, kerb = 46, 6
    # Slabs 26 wide and 15 deep, their joints a tone darker and one edge a tone lighter.
    for y in range(walk):
        for x in range(WIDE):
            row = y // 15
            at = (x + 13 * (row % 2) + 8) % 26
            key = SLAB["slab"]
            if at == 0 or y % 15 == 14:
                key = SLAB["joint"]
            elif at == 1 or y % 15 == 0:
                key = SLAB["edge"]
            elif noise(x, y, 43) < 0.012:
                key = SLAB["joint"]
            dot(image, x, y, key)
    # A shade under the wall.
    rect(image, 0, 0, WIDE, 2, "a")
    # The kerb: its top lit, its face in shade, cut every 40 px.
    for x in range(WIDE):
        joint = (x + 9) % 40 == 0
        for row, key in enumerate("WEaadn"):
            dot(image, x, walk + row, "a" if joint and row < 5 else key)
    road = walk + kerb
    for y in range(road, STREET_H):
        for x in range(WIDE):
            key = "a"
            grain = noise(x, y, 51)
            if soft_noise(x, y * 2, 24, 52) > 0.62:
                key = "d"
            if grain < 0.012:
                key = "F"
            elif grain > 0.98:
                key = "D"
            if y < road + 2:
                key = "d"
            dot(image, x, y, key)
    # One worn yellow line down the middle, and an old crack.
    for x in range(WIDE):
        if (x + 14) % 44 < 24 and noise(x // 2, 61) > 0.06:
            dot(image, x, road + 22, "t")
            dot(image, x, road + 23, "t" if noise(x, 62) > 0.2 else "6")
    y = road + 9
    for x in range(270, WIDE):
        y += (noise(x // 3, 71) < 0.3) - (noise(x // 3, 72) < 0.28)
        dot(image, x, y, "D")
    # Sand over the asphalt's edge, in tongues.
    for x in range(WIDE):
        reach = 7 + 5 * noise(x // 24, 81) + 3 * noise(x // 9, 82) + noise(x // 2, 83)
        for y in range(STREET_H - round(reach), STREET_H):
            dot(image, x, y, "S")
        if noise(x // 2, 84) < 0.7:
            dot(image, x, STREET_H - round(reach) - 1, "Z")
    for i in range(70):
        x, y = int(noise(i, 85) * WIDE), STREET_H - 12 - int(noise(i, 86) ** 2 * 26)
        dot(image, x, y, "Z")
    return image


def light():
    """What falls out of the window: the same slabs, bright, wider at their foot, with 4 px of half light round them. A
    piece of its own, so the sidewalk can be laid again where there is no window."""
    source, image = street(), canvas(WIDE, STREET_H)
    for reach, table in ((4, WARM), (0, LIT)):
        shape = canvas(image.width, image.height)
        polygon(shape, [(OPEN_L - 5 - reach * 0.5, 0), (OPEN_R + 5 + reach * 0.5, 0), (OPEN_R + 18 + reach, 26),
                        (OPEN_L - 18 - reach, 26)], "w")
        middle = (OPEN_L + OPEN_R) / 2
        ellipse(shape, middle, 25, (OPEN_R - OPEN_L) / 2 + 19 + reach, 11 + reach * 0.75, "w")
        for y in range(46):
            for x in range(image.width):
                if shape.alpha(x, y):
                    dot(image, x, y, table[key_at(source, x, y)])
    return kit.cut(image, *LIGHT_AT, *LIGHT_SIZE)


def puddle():
    """What the party brought: the lady knows by it who lands for the first time. Wet prints lead to it."""
    image = canvas(46, 38)
    for x, y, rx, ry in ((23, 8, 17, 5.2), (12, 10, 9, 3.4), (34, 6, 10, 3.4)):
        ellipse(image, x, y, rx, ry, "a")
    for x, y, rx, ry in ((23, 8, 14.5, 3.8), (12, 10, 6.5, 2), (34, 6, 7.5, 2)):
        ellipse(image, x, y, rx, ry, "s")
    stamp(image, ["....CCCCCC", "CCCC......"], 12, 6)
    stamp(image, [".wwCC", "CC..."], 27, 4)
    stamp(image, ["CCCC.CC"], 22, 10)
    stamp(image, ["999.9999", ".9999..."], 9, 10)
    stamp(image, ["99999", "..999"], 33, 7)
    for x, y in ((1, 6), (2, 6), (44, 9), (43, 10), (39, 12), (4, 14), (5, 14)):
        dot(image, x, y, "a")
    for x, y in ((19, 17), (26, 21), (19, 25), (26, 29), (20, 33)):
        stamp(image, ["a", "a"], x, y - 1)
        stamp(image, ["aa", "aa", "aa"], x, y)
        dot(image, x + (0 if x < 23 else 1), y + 1, "s")
    return image


# ---- the people

# Whom the stills are cut from: a body and clothes of the game with a head of people_caimos_b.json.
LOOKS = {
    "ventanera": dict(body="body_woman", skin=1, outfit="outfit_delantal", hair="hair_ventanera", cloth="xYeq"),
    "dedo": dict(body="body_man", skin=0, outfit="outfit_guayabera", hair="hair_dedo", cloth="w4Z6"),
    "manos": dict(body="body_man", skin=1, outfit="outfit_hawaiana", hair="hair_manos", cloth="mPpn"),
}


def look(name):
    return stage.dressed(LOOKS[name])


def still_ventanera():
    """She leans on the marble with both forearms, in no hurry. Her neckline is cut low: with the white of the blouse on
    the row under her eyes, eyes and blouse are one white shape."""
    head = stage.rows_of(kit.pose(look("ventanera"), "down"), 0, 17)
    return kit.cut(stage.patched(head, [
        "........kkkkY333333Ykkkk........",
        ".......kxxYYww3333wwYYYYk.......",
        "......kxxYYewww33wwweYYYek......",
        "......kxYYekkkwwwwkkkeYYek......",
        "......kYYek3ttkkkktt3keYek......",
        "......kkekB33tttttt33Bkekk......",
        ".......kkkkB33333333Bkkkk.......",
        "..........kkkkkkkkkkkk..........",
    ], 18), 0, 0, 32, 26)


def still_dedo():
    """The one with a finger up: he has just remembered the year, the inning and the wind. A moustache and no mouth, and
    sand between his brim and his hand: at this size a face holds two things. The finger is the index: two px wide, in
    one line with the outer edge of the fist, whose closed fingers and thumb are all on the side of his face; a tone
    darker than the sleeve, or it is a longer arm."""
    base = kit.pose(look("dedo"), "side")
    return stage.patched(base, [
        ".............................kk.",
        "............................k1Tk",
        "............................kT2k",
        "............................kT2k",
        "......................k-....kT2k",
        ".......................k-kkkkT2k",
        ".......................--kT2TT2k",
        ".........................k2BBT2k",
        ".........................kTTT23k",
        "..........................k333k.",
        ".........................kwZZk..",
        "..................TT.....kw46k..",
        ".................aas.....kw46k..",
        "....................---.kw446k..",
        ".............k44wwwkkkkkw446k...",
        ".............k4444wwwwwww46k....",
        "............k64444444444466k....",
        "............k6466666666666k.....",
        "............k644kkkkkkkkkk......",
        "............kk6446k-............",
        ".............k6666k.............",
        ".............kqDqDk.............",
        "............kqDkkqDk............",
        "...........kbbbk.kbbk...........",
        "...........kbbbk.kbbbk..........",
        "............kkk...kkk...........",
    ], 5)


def still_manos():
    """The one with both hands open: nobody has ever said anything so wrong before breakfast."""
    sheet = look("manos")
    head = mirrored(stage.rows_of(kit.pose(sheet, "side"), 0, 17))
    body = stage.rows_of(kit.pose(sheet, "down"), 25, 31)
    over(body, head)
    return stage.patched(body, [
        ".kk.kk....................kk.kk.",
        "kTTktk....................ktkTTk",
        "kTtttkk..................kktttTk",
        ".k3tttkk..kkmppppmkk....kkttt3k.",
        "..kB33ttkkmPyPnnPPwPkk.ktt33Bk..",
        "...kkB333mPPPPnwPPPPPmk333Bkk...",
        ".....kkkB3PwPPPnnPyPPP3Bkkk.....",
        ".......kkppPPPynnPPPPppkk.......",
        ".........kppkPPnCPwPkppk........",
        "..........kkkpnnnnppkkk.........",
        "...........kkZWWWWZkk...........",
    ], 15)


def still_risa():
    """The one who turned his back to laugh: a hand on his belly, his thumb over his shoulder at the other two. What
    hair he has goes from ear to nape and keeps to the skull."""
    return stage.patched(canvas(32, 32), [
        "............kkkkkkk.............",
        "..........kkttttttTkk...........",
        ".........k3tttttttttTk..........",
        "........k333tttttttttk..........",
        "........kCs333ttttttttk.........",
        "........kCCs3333333333k.........",
        "........kCsaB3B333kk33k.........",
        ".........ksaBB333k33k3kk........",
        ".........kasaB33tt3333Bk........",
        "..........kaaB333DDDDkk.........",
        "...........kkB333bwwbk..........",
        "............kkBB33bbbk..........",
        "..kkkk........kBB333kk..........",
        ".kttttkkk.....kgGB33Ggk.........",
        "..kkktt33k...kgGGoGGGGgk........",
        "....k3333kkkkgGGGoGGGGGgk.......",
        "....kkB3kvGGGGGGGoGGGGGGk.......",
        "......kkvvGGGGGvGoGkkkkGgk......",
        "........kvvGGGvkvGoGG333kk......",
        ".........kkkkkkkvvGoGG3tk.......",
        "..............kkvvvGrkkkk.......",
        "..............kbbrrrrBk.........",
        ".............kbbBkkbBBk.........",
        ".............kbBk.kbBk..........",
        "............kbbk..kbbk..........",
        "............kkkkk.kkkkk.........",
        "............kkkkk.kkkkk.........",
    ], 4)


# ---- small things

def news_box():
    """A box that sells yesterday's paper, on four thin legs. The front page is one photo from side to side, the sun
    over the sea and a beach, and two whole grey lines: nothing to read, and nobody's four coloured squares."""
    return outline_of([
        ".uuuuuuuuuuuu.",
        "u99999999988uu",
        "u8nnnnnnnnnn77",
        "u8nzzzzzzzxn77",
        "u8nzzzzyyzxn77",
        "u8n9999yy98n77",
        "u8nSSSSSSSZn77",
        "u8nwwwwwwwCn77",
        "u8nwaaaaaaCn77",
        "u8nwwwwwwwCn77",
        "u8nwaaaaaaCn77",
        "u8nnnnnnnnnn77",
        "u8888888888877",
        "u88DssD8888877",
        "u8887778888877",
        "u7777777777777",
        "..dD......Dq..",
        "..dD......Dq..",
        "..dD......Dq..",
        "..dD......Dq..",
        ".ddDD....DDqq.",
    ], "n")


def crate():
    """Their table: a crate with the cups they have emptied, one ring of coffee a round. They are on their fourth."""
    return outline_of([
        "....wwwCs.........",
        "....wwwCss........",
        "....pbbps.........",
        "....nnnnn.........",
        "....wwwCs.........",
        "....wwwCss........",
        "....nnnnn.wwwCs...",
        "6TTTwwwCsTwwwCssT6",
        "TttnwwwCsnnwwCsntB",
        "Ttttnnnnnttnnnntt6",
        "666666666666666666",
        "33333333333333333b",
        "bBpppBbpppbBpppBbp",
        "33333333333333333b",
        "bBpppBbpppbBpppBbp",
        "BBBBBBBBBBBBBBBBBb",
    ], "n")


def potted():
    """A plant with big leaves in an old oil tin, where somebody waters it with what is left in the cups."""
    return outline_of([
        "......GG........",
        "..GG.GggG..GG...",
        ".GggGGgGG.GggG..",
        ".GgGgeGGeGggGe..",
        "..GGeGeGeGGGe...",
        ".GGeGGGegGeeGG..",
        "GggGeGGeGggGggG.",
        "GgGGe.GeGgGeGgGe",
        ".GGe..eeGGe.GGe.",
        "..e.e.v..e.vee..",
        ".....ev.vv......",
        "...ttttttttt....",
        "...oooooooBB....",
        "...4444444ZZ....",
        "...oyyoyyoBB....",
        "...oooooooBB....",
        "...4444444ZZ....",
        "...oooooooBB....",
        "...BBBBBBBbb....",
    ], "n")


def papers():
    """Yesterday's papers, tied with string and left at the closed shop's blind, and the cat who found them warm."""
    image = canvas(20, 16)
    stamp(image, [
        "wwwwwwbwwwwwwbwwww",
        "ssssssbssssssbsssa",
        "wCwwwwbwwwwCwbwwCs",
        "ssssssbssssssbsssa",
        "wwwCwwbCwwwwwbwwws",
        "aaaaaabaaaaaabaaad",
    ], 1, 9)
    outline(image, "n")
    cat = canvas(20, 16)
    stamp(cat, [
        "..o...o...........",
        "..to.ot.oooooo....",
        "..toooooooBooBoo..",
        ".ttttttoooBooBooo.",
        ".tbbtbbtooooooooo.",
        ".tttmtttooooooBooo",
        "..1111oooooooooooB",
        "...ttttttttooooBB.",
    ], 1, 1)
    return over(image, outline(cat, "k"))


def outline_of(rows, key):
    image = canvas(len(rows[0]) + 2, len(rows) + 2)
    stamp(image, rows, 1, 1)
    return outline(image, key)


# ---- the picture

PARTY = {"at": (208, 74), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"}
SHEET, SHADOW = f"endings/{NAME}.png", "shadows/shadow_12x7.png"
ROWS = ["." * 20] * 12
GLYPHS = {".": 3}
# Whose feet stand where, as a person's (EndingPicture.figure): their still ends 5 px lower than that point.
# Who each still shows (EndingPropData.host).
HOSTS = {"ventanera": "ventanera", "dedo": "cafe_dedo", "manos": "cafe_manos", "risa": "cafe_risa"}
FEET = {"dedo": (62, 76), "manos": (95, 78), "risa": (128, 80)}


def props():
    """(node, texture, region, at, flat, flip), in the order the flat ones are laid."""
    found = [("facade", SHEET, "facade", (160, FACADE_H), True, False),
             ("street", SHEET, "street", (160, FACADE_H + STREET_H), True, False),
             ("light", SHEET, "light", (LIGHT_AT[0] + LIGHT_SIZE[0] // 2, FACADE_H + LIGHT_SIZE[1]), True, False),
             ("puddle", SHEET, "puddle", (208, 108), True, False)]
    found += [(f"shadow_{who}", SHADOW, None, (x, y + stage.SHADOW_AT), True, False) for who, (x, y) in FEET.items()]
    found.append(("ventanera", SHEET, "ventanera", (86, 47), False, False))
    found += [(who, SHEET, who, (x, y + stage.STILL_AT), False, False) for who, (x, y) in FEET.items()]
    found += [("crate", SHEET, "crate", (111, 95), False, False),
              ("papers", SHEET, "papers", (271, 67), False, False),
              ("news_box", SHEET, "news_box", (296, 72), False, False),
              ("potted", SHEET, "potted", (14, 68), False, False)]
    return found


def built():
    """The finished sheet and where each piece lies on it."""
    return stage.sheet_of({
        "facade": (facade(), 0, 0), "street": (street(), 0, FACADE_H),
        "ventanera": (still_ventanera(), 0, 166), "dedo": (still_dedo(), 32, 166), "manos": (still_manos(), 64, 166),
        "risa": (still_risa(), 96, 166), "puddle": (puddle(), 128, 166), "news_box": (news_box(), 184, 166),
        "potted": (potted(), 204, 166), "crate": (crate(), 226, 166), "papers": (papers(), 248, 166),
        "light": (light(), 0, 204)}, WIDE)


def check(made):
    """Stops at the first pixel that breaks docs/ART_RULES.md. The shopfront and the street run out of the picture and
    the puddle is water on the ground: they have no line round them on purpose."""
    sheet, regions = made
    for name, where in regions.items():
        loose = name in ("facade", "street", "light", "puddle")
        found = kit.problems(kit.cut(sheet, *where), () if loose else ("k", "n"), name)
        if found:
            raise SystemExit("\n".join(found))


def composed(count, made=None):
    """The picture with `count` people arrived."""
    sheet, regions = made or built()
    return stage.picture(NAME, props(), {SHEET: sheet}, regions, PARTY, count, BULBS + LANTERNS)


## What the card says in the board of the whole screen: the first page and the first of its first scene (lines.md).
SAID = (
    "Todos.",
    "Cruzando la calle hay una ventana que huele a café, y delante de la ventana, gente discutiendo. "
    "Ya uno se siente en su casa.",
    "La señora de la ventana no coge el dinero: «Primero dime quién gana la pelota este año».")


def boards(made):
    """The picture with 1, 4 and 9 people and the box of the words; a whole screen with the game's landing card; the
    sheet; everything close."""
    for count in (1, 4, 9):
        kit.write(kit.scaled(stage.with_words(composed(count, made)), 4), f"caimos_ventanita_{count}", kit.BOARDS)
    screen = kit.scaled(composed(4, made), 2)
    over(screen, png.read_png(kit.CAPTURES / f"{caimos_a.CARD}.png"))
    caimos_a.words(screen, SAID[0], SAID[1:])
    kit.write(kit.scaled(screen, 2), "caimos_ventanita_pantalla", kit.BOARDS)
    sheet, regions = made
    back = canvas(sheet.width, sheet.height, "e")
    over(back, sheet)
    kit.write(kit.scaled(back, 4), "caimos_ventanita_hoja", kit.BOARDS)
    slabs = kit.cut(sheet, 206, FACADE_H + 15, 104, 30)
    part = {name: kit.cut(sheet, *where) for name, where in regions.items()}
    player = kit.pose(kit.person(hair="hair_1"), "down")
    things = [part[name] for name in ("dedo", "manos", "risa", "crate", "potted", "papers", "news_box", "puddle")]
    kit.write(kit.scaled(stage.on_ground(slabs, [player] + things, 6), 5), "caimos_ventanita_cerca", kit.BOARDS)


def main():
    made = built()
    check(made)
    kit.write(made[0], NAME)
    stage.write_data(NAME, ROWS, GLYPHS, props(), made[1], PARTY, BULBS + LANTERNS, HOSTS)
    if (stage.DATA / f"{NAME}_ground.png").is_file():
        boards(made)
    return 0


if __name__ == "__main__":
    sys.exit(main())
