"""Four of the achievement pictures: endings, neighbours, dailies and album. How one is drawn: logros_kit.py."""
from logros_kit import *


# ---- endings: four picture cards held like a hand of cards

def _card(cx, cy, lean, picture, wide=18, tall=28, edge="w", line_key="k"):
    """A picture card with its middle at cx, cy. `lean` is how many px it goes to the side for each px down, so that its
    edges are clean steps (1, 1/2, 1/4). picture(u, v) gives the key at u, v from the card's own middle."""
    im = layer()
    a = math.atan(lean)
    for y in range(N):
        for x in range(N):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            u, v = dx * math.cos(a) + dy * math.sin(a), dy * math.cos(a) - dx * math.sin(a)
            if abs(u) > wide / 2 or abs(v) > tall / 2 or abs(u) + abs(v) > (wide + tall) / 2 - 1.5:
                continue
            inner = abs(u) <= wide / 2 - 2 and abs(v) <= tall / 2 - 2
            dot(im, x, y, picture(u, v) if inner else edge)
    return outline(im, line_key) if line_key else im


def _sun(u, v):
    u, v = u + 2, v + 4
    far = math.hypot(u, v)
    turn = abs(math.degrees(math.atan2(v, u)) % 45 - 22.5)      # 22.5 is the middle of a ray, 0 between two
    if far < 4.6:
        return "W" if far < 2.2 else "y"
    return "y" if far > 5.6 and 22.5 - turn < 46 - 5.6 * far and far < 8.2 else "o"


def _boat(u, v):
    u, v = u + 1, v + 3
    if 2 <= v < 6 and abs(u) < 7.4 - (v - 2) * 1.1:
        return "r"
    if -9 <= v < 2 and 0 <= u < 1 + (v + 9) * 0.55:
        return "w"
    if -6 <= v < 1 and -1 - (v + 6) * 0.6 < u < -1:
        return "C"
    if v >= 5:
        return "L"
    return "z"


def _house(u, v):
    u, v = u + 1, v + 4
    if -7 <= v < 0 and abs(u) < 2 + (v + 7) * 0.9:
        return "r"
    if 0 <= v < 7 and abs(u) < 5.6:
        return "b" if abs(u) < 1.6 and v > 2 else "1"
    return "G" if v >= 6 else "g"


def _moon(u, v):
    v += 4
    if math.hypot(u, v) < 6.4 and math.hypot(u - 3.5, v + 1.6) > 5:
        return "W"
    return "W" if 4 <= u < 6 and 9 <= v < 11 or -5 <= u < -3 and 11 <= v < 13 else "i"


def endings():
    """(Held as one holds one's own, the fingers behind and the thumb laid across, the thumb was the middle of the picture, and
    not a thumb at 32 px: now it is a fist, as round a bunch of flowers.)"""
    back = sky("rose", 55)
    front = layer()
    px, py = 32, 54
    for lean, far, picture in ((-3 / 4, 26, _sun), (-1 / 4, 28, _boat), (1 / 4, 28, _house), (3 / 4, 26, _moon)):
        a = math.atan(lean)
        over(front, _card(px + far * math.sin(a), py - far * math.cos(a), lean, picture, 19, 30))
    over(front, arm([(33, 74), (33, 58)], "negra", "fist", size="huge", wide=14))
    cuff = blob([(22, 60), (23, 58), (33, 59.6), (43, 58), (44, 60), (46, 72), (46, 72), (20, 72), (20, 72)], "w")
    lit(cuff, "w", None, "C", 3)
    over(front, outline(cuff, "k"))
    return stamped(back, cut_at(front, N - EDGE))


def _face_down(cx, cy, lean, field, spots, edge, line_key="n", bent=0, light=""):
    """The same card from behind: its field and rows of small squares, each a whole pair of pixels. bent: its upper right
    corner is turned over by so many px, and shows the `light` of its other side."""
    im = _card(cx, cy, lean, lambda u, v: field, 20, 30, edge, "")
    a = math.atan(lean)
    for j in range(-3, 4):
        for i in range(-2, 3):
            if (i + j) % 2 == 0:
                u, v = i * 3, j * 3.6
                x, y = cx + u * math.cos(a) - v * math.sin(a), cy + u * math.sin(a) + v * math.cos(a)
                x, y = math.floor(x / 2) * 2, math.floor(y / 2) * 2
                if all(key_at(im, x + d, y + e) in (field, spots) for d in (-1, 0, 1, 2) for e in (-1, 0, 1, 2)):
                    rect(im, x, y, 2, 2, spots)
    if bent:
        fold = 10 + 15 - bent
        corner = layer()
        for y in range(N):
            for x in range(N):
                dx, dy = x + 0.5 - cx, y + 0.5 - cy
                u, v = dx * math.cos(a) + dy * math.sin(a), dy * math.cos(a) - dx * math.sin(a)
                if u - v > fold:
                    im.set(x, y, (0, 0, 0, 0))
                elif fold + v <= 10 and u - fold >= -15:
                    dot(corner, x, y, light)
        outline(im, line_key)
        return over(im, outline(corner, line_key))
    return outline(im, line_key)


def endings_asleep():
    """The same four face down on a table; one of them is half out of the fan, and its corner lets some light out."""
    back = canvas(N, N, "n")
    rect(back, 0, 18, N, 1, "7")
    px, py = 32, 62
    dark, warm = layer(), layer()
    for lean, far, keys in ((-1, 26, "i78"), (-1 / 4, 27, "789"), (1, 26, "i78")):
        a = math.atan(lean)
        over(dark, _face_down(px + far * math.sin(a), py - far * math.cos(a), lean, *keys))
    a = math.atan(1 / 4)
    over(warm, _face_down(px + 41 * math.sin(a), py - 41 * math.cos(a), 1 / 4, "r", "4", "W", bent=10, light="y"))
    for x, y, wide, tall in ((56, 6, 2, 4), (58, 14, 4, 2), (50, 4, 2, 2)):
        rect(warm, x, y, wide, tall, "y")
    return stamped(back, dark, warm, asleep=True, crosses=False)


def endings_small(cell):
    stamp(cell, (
        "......................",
        "......wwww..wwww......",
        ".www..wzww..wrrw..www.",
        ".wyyw.wzww..rrrr.wiWw.",
        ".wyWy.wrrw..w1bw.wWiw.",
        "..wyyw.wLw..wbw.wWiiw.",
        "..wooo.wLw..wGw.wiWw..",
        "...woow.ww..ww.wiiw...",
        "...wwow.www.ww.wiw....",
        "....www..www...ww.....",
        ".......3BBBBBB........",
        "......33BbBBBBB.......",
        "......bbbbbBBBBb......",
        "......BBBBBbBBBb......",
        ".......bbbbBBBb.......",
        "........wwwwwC........",
    ), 0, 0)


# ---- neighbours: two tins and a string, from one floating thing to the other

def _tin(x, y, long=13, tall=12, label="mRr", metal="wCsa", line_key="k"):
    """A tin with its label, lying down: its open mouth to the left, its closed end to the right, where the string comes out.
    x, y: the top left of its body."""
    shine, light, base, dark = metal
    im = layer()
    for xx in range(x, x + long):
        for yy in range(y, y + tall):
            v = (yy - y) / (tall - 1)
            rim = xx < x + 2 or xx >= x + long - 2
            if rim:
                key = shine if v < 0.25 else light if v < 0.6 else base if v < 0.85 else dark
            else:
                key = label[0] if v < 0.18 else label[1] if v < 0.7 else label[2]
            dot(im, xx, yy, key)
    cx, cy, half = x + long, y + tall / 2, tall / 2
    ellipse(im, cx, cy, half * 0.5, half, base)
    ellipse(im, cx, cy, half * 0.5 - 1, half - 1.4, light)
    return outline(im, line_key) if line_key else im


def _bobble_hat(cx, rim, half=14, tall=17, line_key="k"):
    """A winter hat pulled down over the ears: violet and pink wool, its rim folded up (`rim` is its lowest row) and its ball."""
    ball = layer(); ellipse(ball, cx, rim - tall - 3, 5, 5, "m"); lit(ball, "m", "1", "P", 2, 2)
    im = outline(ball, line_key)
    wool = blob([(cx - half + 1, rim), (cx - half + 1, rim), (cx - half + 1, rim - tall * 0.55), (cx - half * 0.55, rim - tall * 0.92), (cx, rim - tall), (cx + half * 0.55, rim - tall * 0.92),
                 (cx + half - 1, rim - tall * 0.55), (cx + half - 1, rim), (cx + half - 1, rim)], "P")
    for y in range(rim - tall + 4, rim - 5, 6):
        for x in range(N):
            for d in (0, 1):
                if wool.alpha(x, y + d):
                    dot(wool, x, y + d, "m")
    tone(wool, [(cx + half * 0.6, rim - tall), (cx + half, rim - tall), (cx + half, rim), (cx + half * 0.72, rim), (cx + half * 0.72, rim - tall * 0.6)], "i", "P")
    over(im, outline(wool, line_key))
    fold = layer()
    rect(fold, cx - half, rim - 5, 2 * half, 6, "w"); rect(fold, cx - half, rim, 2 * half, 1, "C"); rect(fold, cx + half - 5, rim - 5, 5, 6, "C")
    for x in range(cx - half + 3, cx + half, 4):
        rect(fold, x, rim - 4, 1, 4, "s")
    return over(im, outline(fold, line_key))


## The one at the other end, sat in an inner tube, a hand round the tin at the cheek and an arm along the rubber.
FAR_ONE = (
    ".......RRRRRR.......",
    "......mRRRRRRr......",
    "......RRRRRRRr......",
    "....rrrrrrrrrr......",
    "......TTTTTTT2......",
    "sCmmmwTnnTTnn2......",
    "sCRRRwTnnTTnn2......",
    "sCRRRwTTTTTTT2......",
    "sTTTTwTbTTTbT2......",
    "sT222CTTbbbT2.......",
    ".TTTT.TTTTT2........",
    "..2TTGGGGGGGe.......",
    "....TgGGGGGGeeT.....",
    ".....GGGGGGGeTTTTTT.",
)


def neighbours():
    back = sky("turquoise", 26)
    dashes(back, ((52, 38, 8, "x"), (46, 50, 9, "x"), (54, 55, 6, "x"), (56, 44, 6, "x")))
    front = layer()
    # the one far off
    far = layer()
    ellipse(far, 54, 25, 11, 5, "D"); lit(far, "D", "a", "n", 1)
    outline(far, "k"); one = layer(); stamp(one, FAR_ONE, 44, 7); over(far, outline(one, "k"))
    rim = stroke(layer(), [(44, 23.5), (47, 26.6), (54, 28.6), (61, 26.6), (64, 23.5)], "d", 3.4)
    lit(rim, "d", "a", "D", 1)
    over(far, outline(rim, "k"))
    # him: his jersey, his face, his scarf and his hat
    body = blob([(-4, 62), (-4, 48), (3, 43), (20, 43), (27, 48), (28, 62)], "G")
    lit(body, "G", "g", "e", 2)
    over(front, outline(body, "k"))
    put(front, head("canela", "", "black", "laugh", "grin", brows="", ears=False), 12, 42)
    # his fridge, that floats on its side: the two doors, their handles, what is stuck on them, and the plug
    hull = layer()
    rect(hull, -2, 50, 46, 14, "w"); rect(hull, -2, 58, 46, 6, "C"); rect(hull, 42, 50, 2, 14, "s")
    rect(hull, 10, 50, 2, 14, "d"); rect(hull, 4, 54, 4, 2, "a"); rect(hull, 14, 54, 8, 2, "a")
    rect(hull, 34, 54, 4, 4, "o"); rect(hull, 35, 53, 2, 1, "G")
    outline(hull, "k")
    over(front, hull)
    plug = layer(); rect(plug, 49, 52, 5, 5, "d"); rect(plug, 49, 52, 5, 1, "a"); outline(plug, "k")
    rect(plug, 55, 52, 2, 2, "w"); rect(plug, 55, 55, 2, 2, "w")
    stroke(front, [(45, 54), (48, 54.5)], "k", 2); over(front, plug)
    # an elbow on it, as on a balcony; the scarf over the shoulder, the hat over the ears
    over(front, arm([(12, 47), (22, 47), (34, 49), (30, 42)], "canela", "", size="big", sleeve=("g", "G", "e"), cuff=2, wide=6))
    scarf = blob([(-2, 40), (12, 42.4), (24, 39), (27, 42), (23, 48), (12, 50), (0, 48), (-4, 45)], "P")
    lit(scarf, "P", None, "i", 2)
    for x in (0, 20):
        tone(scarf, [(x, 38), (x + 4, 38), (x + 3, 52), (x - 1, 52)], "m", "P")
    over(front, outline(scarf, "k"))
    over(front, _bobble_hat(12, 26))
    # the string, from the middle of one tin's end to the middle of the other's
    over(front, far)
    over(front, _tin(23, 24, 12, 13))
    rope(front, [(37, 30.5), (41, 32), (43.5, 28), (42, 20), (43.5, 15)], ("w", "4"), "b", 1.6)
    grip, ramp = layer(), dict(zip("ASDE", SKINS["canela"]))
    stamp(grip, ["".join("." if c == "." else ramp[c] for c in row) for row in
                 (".SD.SD.SD..", "ASDASDASDSD", "ASDASDASDSD", "ASDASDASDSD", "SSSSSSSSSSD", "SSSSSSSSSDD", ".SSSSSSSSD.", "..SSSSSDD..")], 25, 33)
    over(front, outline(grip, "k"))
    foam(front, [(0, 60), (30, 60), (40, 59), (52, 60), (64, 60)], N - EDGE, ("w", "x", "L"))
    return stamped(back, cut_at(front, N - EDGE))


def neighbours_asleep():
    """One end of the string, on the edge of a jetty, with nobody at it: and it is saying something. (The tin showed us its mouth
    and its bottom both; now the string comes out of the middle of the end that is not seen, and what it says are waves.)"""
    back = night(34, floor="n")
    dot(back, 22, 11, "n")
    halo(back, 34, 41, 12)
    dark = layer()
    rect(dark, 0, 53, N, 11, "n"); rect(dark, 0, 53, N, 1, "8"); rect(dark, 0, 59, N, 1, "7")
    for x, y in ((13, 54), (39, 54), (26, 60), (52, 60)):
        rect(dark, x, y, 1, 4, "7")
    warm = layer()
    rope(warm, [(45, 41), (50, 45), (56, 41), (62, 29), (67, 13)], ("W", "t"), "n", 2)
    # its body, lying down: a rim, the label, a rim, and the end that bulges a little and is turned away
    body = layer()
    shine, light, base, dark_ = "WCsa"
    for x in range(24, 50):
        far = 0 if x < 45 else round(((x - 44) / 5) ** 2 * 5)
        for y in range(29 + far, 53 - far):
            v = (y - 29) / 23
            if x in (45, 46) or x < 27 or x > 46:
                key = shine if v < 0.2 else light if v < 0.55 else base if v < 0.82 else dark_
            else:
                key = "m" if v < 0.14 else "R" if v < 0.74 else "r"
            dot(body, x, y, key)
    rect(body, 44, 29, 1, 24, "s")
    over(warm, outline(body, "n"))
    lid = blob([(27, 30), (24, 31), (17, 28), (12, 22), (12, 18), (17, 18), (23, 22)], "C")      # bent back as it was opened
    lit(lid, "C", "w", "s", 1)
    over(warm, outline(lid, "n"))
    mouth = layer()
    ellipse(mouth, 25, 41, 6.4, 12, "C"); lit(mouth, "C", "w", "s", 1); ellipse(mouth, 25, 41, 4.4, 9.8, "n")
    over(warm, outline(mouth, "n"))
    rect(warm, 33, 35, 9, 11, "W"); rect(warm, 33, 35, 9, 1, "T")
    stamp(warm, (".GeG..", ".RRRR.", "mRRRRR", "RRRRRr", "RRRRRr", ".RRrr."), 35, 37)
    for reach, high, key in ((4, 6, "y"), (10, 10, "o")):       # the waves of what it says, wider as they go
        points = [(16 - reach + abs(d) ** 2 * 5, 41 + d * high) for d in (-1, -0.5, 0, 0.5, 1)]
        stroke(warm, points, key, 2)
    return stamped(back, dark, warm, asleep=True, crosses=False)


def neighbours_small(cell):
    """One tin of the two, its lid up. A clear line on each side of the label is its shine, and makes the dark one a tin too."""
    stamp(cell, (
        ".www..................",
        "wCCCw..............WW.",
        ".wCCCw............WW..",
        "..wCCw............WW..",
        "...sCw............WW..",
        "....ww.mmmmmm.wC..WW..",
        "...wnnw.RRRRRR.CC.WW..",
        "..wnnnw.RWWWWR.CC.WW..",
        "..CnnnC.RWRRWR.CCWW...",
        "..CnnnC.RWRRWR.CCW....",
        "..CnnnC.RWWWWR.Cs.....",
        "...CnnC.rrrrrr.Cs.....",
        "....CC.rrrrrr.Cs......",
    ), 0, 1)


# ---- dailies: the day's page, and the ones that are done flying off

def _page(cx, cy, wide, tall, rise, bend=0.0, line_key="k", tick=1.0):
    """A page torn off, gone with the wind: it leans by `rise` px down for each px across, and bends like paper."""
    im = layer()

    def down(u):
        return u * rise + bend * u * u
    for y in range(N):
        for x in range(N):
            u = x + 0.5 - cx
            v = y + 0.5 - cy - down(u)
            if abs(u) <= wide / 2 and abs(v) <= tall / 2:
                dot(im, x, y, "R" if v < -tall * 0.24 else "C" if u > wide / 2 - 2 or v > tall / 2 - 1 else "w")
    if tick:
        a, b, c = [(cx + u * tick, cy + v * tick + down(u * tick)) for u, v in ((-3.4, 1.6), (-1, 4), (4, -1.2))]
        stroke(im, [a, a, b, b, c, c], "G", 2)
    return outline(im, line_key)


## The sun on the day's page, up to its chin in the sea. y the sun, o its edge, W its shine, b and R its face. Eyes and
## mouth go in whole pairs of pixels: two of one row were two bars at 32 px, and the sun was cross.
SLEEPY = (
    "........oooooooo........",
    "......ooyyyyyyyyoo......",
    "....ooyyyyyyyyyyyyoo....",
    "...oyyyWWyyyyyyyyyyyo...",
    "..oyyyWWWyyyyyyyyyyyyo..",
    ".oyyyyWWyyyyyyyyyyyyyyo.",
    ".oyyyyyyyyyyyyyyyyyyyyo.",
    "oyyyyybbyyyyyyyybbyyyyyo",
    "oyyyyybbyyyyyyyybbyyyyyo",
    "oyyybbyybbyyyybbyybbyyyo",
    "oyyybbyybbyyyybbyybbyyyo",
    "oyyyyyyyyyyyyyyyyyyyyyyo",
    "oyyyyyyybbyyyybbyyyyyyyo",
    "oyyyyyyybbbbbbbbyyyyyyyo",
    "oyyyyyyyyybRRbyyyyyyyyyo",
)


def _almanac(im):
    """The block of days: its red band on top, two rings, the page on top of the pages to come."""
    rect(im, 5, 11, 34, 44, "C"); rect(im, 5, 51, 34, 1, "s"); rect(im, 5, 53, 34, 1, "s")
    rect(im, 4, 10, 34, 40, "w")
    rect(im, 4, 10, 34, 8, "R"); rect(im, 4, 10, 34, 1, "m"); rect(im, 4, 17, 34, 1, "r")
    outline(im, "k")
    for x in (10, 28):
        rect(im, x, 7, 4, 7, "k"); rect(im, x + 1, 8, 2, 5, "s"); rect(im, x + 1, 8, 1, 5, "w")
    return im


def dailies():
    back = sky("dawn", 47)
    dashes(back, ((42, 60, 6, "w"), (52, 57, 7, "x"), (4, 52, 5, "x"), (3, 57, 7, "w"), (30, 58, 6, "x")))
    front = layer()
    mast = layer()
    rect(mast, 15, -2, 12, 70, "B"); rect(mast, 15, -2, 3, 70, "t"); rect(mast, 23, -2, 4, 70, "b")
    over(front, outline(mast, "k"))
    # the nail in the mast, and the cord from ring to ring that hangs from it
    stroke(front, [(12, 9), (21, 4), (21, 4), (30, 9)], "k", 3); stroke(front, [(12, 9), (21, 4), (21, 4), (30, 9)], "W")
    rect(front, 19, 2, 4, 4, "k"); rect(front, 20, 3, 2, 2, "C")
    block = _almanac(layer())
    # the day's picture: the sun gets up, not quite awake
    rect(block, 6, 20, 30, 27, "z"); rect(block, 6, 20, 30, 4, "c")
    stamp(block, SLEEPY, 10, 25)
    rect(block, 6, 40, 30, 7, "L"); rect(block, 6, 43, 30, 4, "K")
    dashes(block, ((13, 41, 6, "y"), (22, 41, 7, "y"), (15, 44, 9, "y"), (25, 45, 4, "o")))
    over(front, block)
    over(front, _page(51, 43, 15, 16, -0.32, 0.03))
    over(front, _page(53, 18, 15, 15, 0.3, 0.035))
    return stamped(back, cut_at(front, N - EDGE))


def dailies_asleep():
    """A whole month on the mast at night: ten days, a box each, and only the first has had its sun."""
    back = night(50, floor="n")
    rect(back, 0, 0, N, 50, "n"); rect(back, 0, 47, N, 3, "7")
    for x, y in ((5, 9), (59, 13), (4, 27), (60, 30), (5, 40)):
        dot(back, x, y, "9")
    dark = layer()
    rect(dark, 26, -2, 12, 70, "7"); rect(dark, 26, -2, 2, 70, "8"); rect(dark, 34, -2, 4, 70, "i")
    outline(dark, "n")
    block = layer()
    rect(block, 11, 13, 44, 44, "7"); rect(block, 11, 53, 44, 1, "n"); rect(block, 11, 55, 44, 1, "n")
    rect(block, 9, 11, 44, 41, "9"); rect(block, 10, 21, 42, 30, "n")
    rect(block, 9, 11, 44, 9, "i"); rect(block, 9, 11, 44, 1, "8"); rect(block, 9, 19, 44, 1, "n")
    boxes = [(10 + 2 + i * 10, 22 + j * 10) for j in range(3) for i in range(4)]
    for x, y in boxes[1:10]:
        near = x + y <= boxes[1][0] + boxes[1][1]            # the light reaches the two beside it
        rect(block, x, y, 8, 8, "9" if near else "8"); rect(block, x + 1, y + 1, 7, 7, "8" if near else "7")
    outline(block, "n")
    for x in (18, 40):
        rect(block, x, 8, 4, 7, "n"); rect(block, x + 1, 9, 2, 5, "C"); rect(block, x + 1, 9, 1, 5, "9")
    stroke(block, [(20, 8), (31, 5), (31, 5), (42, 8)], "9"); rect(block, 30, 3, 4, 4, "n"); rect(block, 31, 4, 2, 2, "C")
    over(dark, block)
    warm = layer()
    stamp(warm, ("TTTTTTTT", "TTTTTTTT", "TTyyyyTT", "TTyyyyTT", "yyyWWyyy", "yyyyyyyy", "oooooooo", "ooTTTToo"), *boxes[0])
    return stamped(back, dark, warm, asleep=True, crosses=False)


def dailies_small(cell):
    stamp(cell, (
        "...a......a...........",
        "..RaRRRRRRaRR.........",
        "..RRRRRRRRRRR..RRRRRR.",
        "..RRRRRRRRRRR..wwwwwG.",
        "..wwwwwwwwwwwC.wGwwGw.",
        "..wzzzyyyzzzwC.wwGGww.",
        "..wzzyyyyyzzwC.wwwwwC.",
        "..wzyyyyyyyzwC........",
        "..wzyyyyyyyzwC........",
        "..wLLLLLLLLLwC..RRRRRR",
        "..wLLyyyyyLLwC..wwwwwG",
        "..wLLLLLLLLLwC..wGwwGw",
        "..wwwwwwwwwwwC..wwGGww",
        "...CCCCCCCCCCC..wwwwwC",
    ), 0, 1)


# ---- album: pleased to meet you

def _crab():
    """The beach's own crab (creatures/beach_crab.png), close: red, orange at the claws, its eyes on two stalks, one claw up
    to say hello."""
    im = layer()
    for points in ([(45, 34), (50, 34), (55, 43), (52, 55), (52, 55), (50.6, 45)], [(54, 32), (59, 30), (64, 41), (60, 53), (60, 53), (59.4, 42)]):
        leg = blob(points, "R")
        lit(leg, "R", "m", "r", 2, 1)
        over(im, outline(leg, "k"))
    # the arm that goes down to the hand
    over(im, limb([(44, 32), (50, 39), (44, 46)], 6, ("m", "R", "r")))
    # the claw that waves: an arm, and two pincers open to the sky
    over(im, limb([(57, 27), (62, 24), (59, 17)], 4.4, ("m", "R", "r")))
    up = blob([(58, 19), (53, 15), (52, 8), (55, 3), (55, 3), (57, 8), (58, 11), (58, 11), (60, 8), (62, 3), (62, 3), (64, 9), (63, 16)], "o")
    tone(up, [(48, 13), (57, 15), (68, 12), (68, 24), (48, 24)], "R")
    lit(up, "o", "t", "3", 2); lit(up, "R", "m", "r", 2)
    over(im, outline(up, "k"))
    for x in (35, 45):
        over(im, limb([(x + 2, 24), (x, 15)], 4, ("", "R", "r")))
    body = blob([(29, 28), (31, 22), (38, 18), (48, 18), (57, 21), (61, 28), (57, 35), (47, 38), (35, 36)], "R")
    lit(body, "R", "m", "r", 3, 2)
    over(im, outline(body, "k"))
    for x in (35, 45):
        eye = layer()
        ellipse(eye, x, 11, 5, 5, "w"); lit(eye, "w", None, "C", 1)
        rect(eye, x - 3, 10, 4, 4, "k"); rect(eye, x - 3, 10, 1, 1, "w")
        over(im, outline(eye, "k"))
    stroke(im, [(41, 24), (44, 28), (50, 28), (53, 24)], "p", 2)
    rect(im, 36, 25, 3, 2, "m"); rect(im, 55, 25, 3, 2, "m")
    return im


def album():
    back = sky("noon", 34)
    rect(back, 0, 44, N, 20, "S"); rect(back, 0, 43, N, 1, "w"); rect(back, 0, 55, N, 9, "Z")
    front = layer()
    over(front, _crab())
    # the claw at the end of its other arm: a round palm, one pincer over the hand and one under it
    claw = blob([(41, 36), (46, 44), (44, 53), (36, 60), (24, 62), (13, 59), (9, 54), (9, 54), (18, 56), (26, 54), (31, 49), (31, 43), (26, 37), (19, 34), (10, 36), (10, 36), (13, 29), (21, 25), (30, 25), (37, 29)], "o")
    tone(claw, [(26, 20), (34, 24), (40, 26), (54, 36), (54, 56), (40, 66), (30, 66), (34, 54), (34, 40)], "R")
    lit(claw, "o", "t", "3", 2, 2); lit(claw, "R", "m", "r", 2, 2)
    stroke(claw, [(45, 45), (40, 46), (35, 45)], "r", 2)
    over(front, outline(claw, "k"))
    light, base, dark, deep = SKINS["clara"][:4]
    hand_ = layer()
    blob([(-4, 42), (5, 42), (12, 41), (20, 42), (23, 46), (20, 53), (11, 53), (5, 52), (-4, 52), (-4, 52)], base, hand_)
    for i in range(4):
        stroke(hand_, [(16, 43 + i * 3), (23, 43 + i * 3), (30 - (i == 3) * 3 - (i == 0), 43.6 + i * 3)], base, 3.6)
    lit(hand_, base, light, dark, 2)
    for i in range(3):
        rect(hand_, 20, 45 + i * 3, 9, 1, deep)
    over(front, outline(hand_, "k"))
    thumb = stroke(layer(), [(9, 45), (15, 41), (22, 34.5)], base, 6)
    lit(thumb, base, light, dark, 1)
    ellipse(thumb, 22.4, 33.4, 1.8, 1.6, "1")
    over(front, outline(thumb, "k"))
    blob([(4, 43), (10, 42), (16, 43), (15, 49), (4, 49)], base, front)         # thumb and hand are one
    sleeve = blob([(-4, 39), (5, 39), (7, 40), (7, 54), (5, 55), (-4, 55), (-4, 55)], "y")
    lit(sleeve, "y", "W", "t", 2)
    over(front, outline(sleeve, "k"))
    return stamped(back, cut_at(front, N - EDGE))


## Who came out in the other photos: two eyes each, whole, with their pupils in whole pairs of pixels, so that at 32 px they
## still look back (in rings of one pixel they were an "0 0" and an "n n"): one half asleep, one with a cat's pupils, and one
## who hardly reaches the edge.
SOMEBODY = (
    (".777777.", "77777777", "77777777", "99nnn999", "99nnn999", ".999999.", "..9999.."),
    ("..9999..", ".99nn99.", "999nn999", "999nn999", "999nn999", "999nn999", ".99nn99.", "..9999.."),
    ("..9999..", ".999999.", "99nnn999", "99nnn999", "99999999"),
)


def _mounted(im, x, y, edge, corner):
    """A photo on the album's page, 24x20, a mount on each corner, and under it the line for a name."""
    rect(im, x, y, 24, 20, edge); rect(im, x + 2, y + 2, 20, 16, "n")
    outline(im, "n")
    for cx, cy, dx, dy in ((x - 1, y - 1, 1, 1), (x + 24, y - 1, -1, 1), (x - 1, y + 20, 1, -1), (x + 24, y + 20, -1, -1)):
        for i in range(4):
            for j in range(4 - i):
                dot(im, cx + dx * i, cy + dy * j, corner)
    rect(im, x + 4, y + 23, 16, 1, edge)


def album_asleep():
    """The album's page: whoever it was, they came out with nothing but eyes, and there is no name under any of them yet."""
    back = canvas(N, N, "n")
    dark = layer()
    for x, y, who, dy in ((6, 6, 0, 6), (6, 34, 1, 6), (34, 34, 2, 13)):
        one = layer()
        _mounted(one, x, y, "8", "9")
        for dx in (3, 13):
            stamp(one, SOMEBODY[who], x + dx, y + dy)
        over(dark, one)
    warm = layer()
    _mounted(warm, 34, 6, "W", "o")
    rect(warm, 36, 8, 20, 16, "7"); rect(warm, 36, 8, 20, 1, "n"); rect(warm, 36, 8, 1, 16, "n")
    for x in (41, 51):                                # the round eyes of the crab that shakes hands, before anybody knew whose
        ellipse(warm, x, 16, 5, 6, "n"); rect(warm, 34 if x < 45 else 56, 8, 2, 16, "W")     # a line round each, inside the frame
        eye = layer()
        ellipse(eye, x, 16, 4, 5, "w"); lit(eye, "w", None, "C", 1)
        rect(eye, x - 3, 14, 4, 4, "n"); rect(eye, x - 3, 14, 1, 1, "w")
        over(warm, eye)
    return stamped(back, dark, warm, asleep=True, crosses=False)


def album_small(cell):
    stamp(cell, (
        "............ww..ww.o.o",
        "...........wwwwwwwwo.o",
        "...........wkwwwkwwRRR",
        "............ww..ww.RR.",
        "....ooooo....R..R..r..",
        "..oooooooR.RRRRRRRrr..",
        ".oo3...oRRRRRRRRRRRr..",
        ".....TT.3RRRpRRRpRRr..",
        "....TTT..rRRRpppRRRr..",
        "yTTTTT...rRRRRRRRRr...",
        "yTTTTTTTTrRRrRRRrr....",
        "yTTT2222TrRR.r..r.r...",
        "yTTTTTTT.rRR.rr.rr.rr.",
        "y22222..oRRr..r..r..r.",
        ".oo...oooRR...........",
        "..oooooooo............",
    ), 0, 0)


LOGROS = {
    "endings": Logro("rose", endings, endings_asleep, "rose", endings_small),
    "neighbours": Logro("turquoise", neighbours, neighbours_asleep, "lagoon", neighbours_small),
    "dailies": Logro("dawn", dailies, dailies_asleep, "dawn", dailies_small),
    "album": Logro("noon", album, album_asleep, "sand", album_small),
}
