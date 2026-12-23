"""Four of the achievement pictures: runs, landings, every_companion and stood_up (logros_kit.py says how one is drawn)."""
from logros_kit import *


# ---- runs: fifteen of them, so there is a cake, and what stands on top of it is a raft

## The floors of the cake: its top's row, half its width, how tall its side is.
FLOORS = ((50, 28, 8), (40, 22, 8), (31, 16, 7))
MIDDLE = 32
## Fourteen of the fifteen candles, on the two lower floors: always from an even column, so that each is one pixel at 32.
CANDLES = ((10, 16, 22, 28, 34, 40, 46, 52), (16, 22, 28, 34, 40, 46))


def _floor(top, half, tall, keys, lid, icing, deep=3, line_key="k", middle=MIDDLE):
    """One floor of the cake, seen a little from above: its side, the band of icing that hangs over its edge, its round top.
    keys: light, base, shade. lid: the top's colour. icing: its colour and its shade. The icing hangs in long slow waves: in
    short scallops it was a row of teeth, and the candles were lost in it."""
    light, base, dark = keys
    im = layer()
    rect(im, middle - half, top, half * 2, tall, base)
    ellipse(im, middle, top + tall, half, deep, base)
    side = im.copy()
    for y in range(N):
        for x in range(N):
            if side.alpha(x, y):
                if x + 0.5 - (middle - half) < 2:
                    dot(im, x, y, light)
                elif middle + half - x - 0.5 < 4:
                    dot(im, x, y, dark)
    for x in range(middle - half, middle + half):
        edge = top + deep * math.sqrt(max(0, 1 - ((x + 0.5 - middle) / half) ** 2))
        low = round(edge) + (2, 2, 3, 3, 3, 3, 2, 2, 1, 1, 1, 1)[(x - (middle - half)) % 12]
        for y in range(top, low):
            if side.alpha(x, y):
                dot(im, x, y, icing[1] if x > middle + half - 5 else icing[0])
    ellipse(im, middle, top, half, deep, lid)
    return outline(im, line_key)


def _rim(x, top, half, deep=3, middle=MIDDLE):
    """The row of the front edge of a floor's top at column x."""
    return round(top + (deep - 0.5) * math.sqrt(max(0, 1 - ((x + 1 - middle) / (half - 1)) ** 2)))


def _candle(im, x, y, keys=("U", "i"), tall=4):
    """A candle two pixels wide that stands on row y, dark on the white icing and its flame light on the pink behind it: that
    way fourteen of them can be counted at 32 px."""
    rect(im, x, y - tall + 1, 2, tall, keys[0]); rect(im, x + 1, y - tall + 1, 1, tall, keys[1])
    rect(im, x, y - tall - 1, 2, 2, "y"); dot(im, x, y - tall - 2, "y"); dot(im, x + 1, y - tall, "o")
    return im


def _flame(im, x, y, lit_up=True):
    """The flame of the one large candle, its foot over row y; not lit, its wick."""
    if lit_up:
        stamp(im, ("..y.", ".yy.", ".yyy", "yyyy", "yooy", ".oo."), x - 1, y - 6)
    else:
        rect(im, x, y - 2, 1, 2, "n")
    return im


def _topper(burns=True, line_key="k", top=9):
    """The game's raft (structures/raft.png) from its side, a sweet for the top of a cake: a blue drum and an orange one, the
    planks, the patched sail full of wind, and for a mast the fifteenth candle. (A sail that ends in a point was a shark's fin
    or a slice of cheese, one to each side of the mast a pair of eyes, a dark tube at each end sunglasses.) Its foot is row 31."""
    im = layer()
    for x, keys in ((20, "lUi"), (33, "to3")):
        one = layer(); rect(one, x, 27, 11, 5, keys[1]); rect(one, x, 27, 11, 1, keys[0]); rect(one, x, 31, 11, 1, keys[2]); rect(one, x + 5, 27, 1, 5, keys[2])
        over(im, outline(one, line_key))
    planks = layer(); rect(planks, 17, 24, 30, 3, "t"); rect(planks, 17, 24, 30, 1, "T"); rect(planks, 17, 26, 30, 1, "B")
    for x in (20, 34, 42):
        rect(planks, x, 24, 2, 3, "W")
    over(im, outline(planks, line_key))
    sail = blob([(28, 7), (28, 7), (37, 7), (37, 7), (43, 12), (46, 18), (47, 22), (47, 22), (28, 22), (28, 22)], "W")
    lit(sail, "W", "w", "Z", 3, 2)
    for y in range(7, 22):                            # the seam between its two cloths
        if key_at(sail, 36, y) in "Ww":
            dot(sail, 36, y, "Z")
    rect(sail, 37, 15, 6, 5, "R"); rect(sail, 37, 19, 6, 1, "r")
    over(im, outline(sail, line_key))
    boom = layer(); rect(boom, 26, 21, 21, 1, "B"); over(im, boom)
    mast = layer(); rect(mast, 26, top - 1, 2, 25 - top, "w"); rect(mast, 27, top - 1, 1, 25 - top, "C")
    for y in range(top + 1, 24, 4):
        rect(mast, 26, y, 2, 2, "R")
    over(im, outline(mast, line_key))
    return _flame(im, 26, top - 1, burns)


def runs():
    back = sky("turquoise", 52)
    front = layer()
    pink = ("1", "m", "P")
    for (top, half, tall), lid, icing in zip(FLOORS, ("1", "1", "L"), (("w", "C"), ("w", "C"), ("x", "M"))):
        over(front, _floor(top, half, tall, pink, lid, icing))
    for (top, half, _), xs in reversed(tuple(zip(FLOORS, CANDLES))):
        for x in xs:
            _candle(front, x, _rim(x, top, half))
    over(front, _topper())
    for x, long in ((18, 5), (24, 6), (33, 4), (38, 6)):                              # the icing it sails on
        rect(front, x, 32, long, 1, "w"); rect(front, x + 1, 31, long - 2, 1, "w")
    return stamped(back, front)


def runs_asleep():
    """The cake waits in the dark, its sea iced and nothing on it yet, and before it on the table stands what goes on top:
    the raft, its candle not lit. (One candle burning on the cake was somebody's first birthday, and won already; fourteen
    dark ones round it were the battlements of a castle.)"""
    back = night(64, sea=False, stars=False)
    rect(back, 0, 0, N, N, "n")
    for x, y in ((9, 7), (17, 14), (54, 9), (49, 17), (8, 25), (57, 25), (30, 6)):
        dot(back, x, y, "9")
    dark = layer()
    rect(dark, 0, 53, N, 7, "7"); rect(dark, 0, 53, N, 1, "8"); rect(dark, 0, 60, N, 4, "n")                                   # a table, not the sea
    stand = layer()                                   # on its glass foot, as in a shop window: without it, it was a pyramid
    polygon(stand, [(33, 46), (43, 46), (41, 52), (46, 57), (30, 57), (35, 52)], "8"); ellipse(stand, 38, 46, 22.5, 3, "8"); rect(stand, 17, 45, 42, 1, "9")
    lit(stand, "8", "9", "7", 1)
    over(dark, outline(stand, "n"))
    for (top, half, tall), lid in zip(((35, 21, 8), (25, 15, 8), (16, 9, 7)), "999"):
        over(dark, _floor(top, half, tall, ("7", "7", "i"), lid, ("9", "8"), line_key="n", middle=38))
    warm = layer()
    stamp(warm, (
        "......w...............",
        "......RWWWW...........",
        "......RWWWWWWW........",
        "......wWWWWWWWWW......",
        "......wWWWWWRRRWZ.....",
        "......RWWWWWRRRWZ.....",
        "......RWWWWWRRRWWZ....",
        "......wWWWWWWWWWWZZ...",
        "......wWWWWWWWWWWZZ...",
        "......RBBBBBBBBBBBB...",
        "......R...............",
        "TTTTTTTTTTTTTTTTTTTTTT",
        "ttWttttttttttttttWtttt",
        "BBWBBBBBBBBBBBBBBWBBBB",
        ".lllllllll.tttttttttt.",
        ".UUUUiUUUU.oooo3ooooo.",
        ".UUUUiUUUU.oooo3ooooo.",
        ".iiiiiiiii.3333333333.",
    ), 6, 40)
    for y in range(40, 51):
        dot(warm, 13, y, {"w": "C", "R": "r"}.get(key_at(warm, 12, y), "."))
    outline(warm, "n")
    return stamped(back, dark, warm, asleep=True, crosses=1)


def runs_small(cell):
    stamp(cell, (
        "........y.............",
        "........RWWW..........",
        "........wWWWWW........",
        "........RWWRRWW.......",
        "........wWWRRWWW......",
        ".....tttttttttttt.....",
        "......UUUUU.ooooo.....",
        "....wwMwwwMMwwwMww....",
        "..y..mMMMmmMMMmmP..y..",
        "..U..mmmmmmmmmmmP..U..",
        "..U1wwwwwwwwwwwwwwCU..",
        ".1wwwwwwwwwwwwwwwwwwC.",
        ".1mwwmmwwmmwwmmwwmmPP.",
        ".1mmmmmmmmmmmmmmmmmPP.",
        ".1mmmmmmmmmmmmmmmmmPP.",
        "..wCwCwCwCwCwCwCwCwC..",
    ), 0, 0)


# ---- landings: once more on the way to work

def _grip(im, x, top, foot, line_key="k", keys=("w", "C", "B")):
    """A bus strap: a short leather down from the rail and a round grip, eight pixels wide from the even column x, its hole
    two pixels at 32. (A three-cornered one was a road sign, a coat hanger, a letter.)"""
    light, shade, leather = keys
    band = layer(); rect(band, x + 3, top, 2, foot - 7 - top, leather)
    over(im, outline(band, line_key))
    one = layer()
    stamp(one, ["".join({"w": light, "C": shade, ".": "."}[c] for c in row) for row in
                ("..wwww..", ".wwwwwC.", "www..wwC", "ww....wC", "ww....wC", "www..wCC", ".wwwwCC.", "..CCCC..")], x, foot - 7)
    return over(im, outline(one, line_key))


def _newspaper(x, y, wide=20, tall=14, line_key="k"):
    """The paper open before whoever reads it, its first and last page to us: a heading, a photo and lines that say nothing."""
    im = layer()
    half = wide // 2
    for i in range(wide):                             # it sags a little to the fold
        low = 1 if half - 3 <= i < half + 3 else 0
        rect(im, x + i, y + low, 1, tall, "w")
    rect(im, x + half, y + 1, 1, tall, "s"); rect(im, x + wide - 1, y, 1, tall, "C")
    rect(im, x + half + 1, y + 1, half - 3, 2, "r")
    rect(im, x + half + 1, y + 5, 4, 4, "9")
    rect(im, x + 2, y + 1, half - 4, 2, "s")
    for row in (5, 7):
        rect(im, x + half + 6, y + row, half - 8, 1, "s"); rect(im, x + 2, y + row, half - 4, 1, "C")
    return outline(im, line_key)


def _deck(top=47, x0=5, x1=60):
    """The raft from its side, on the water: planks lashed across, and the two drums that float it. (With a tube at each end it
    was a bus after all, on its wheels.)"""
    im = layer()
    for x, keys in ((x0 + 5, "lUi"), (x1 - 23, "to3")):
        one = layer(); rect(one, x, top + 3, 18, 9, keys[1]); rect(one, x, top + 3, 18, 2, keys[0]); rect(one, x, top + 9, 18, 3, keys[2])
        rect(one, x + 5, top + 3, 1, 9, keys[2]); rect(one, x + 12, top + 3, 1, 9, keys[2])
        over(im, outline(one, "k"))
    planks = layer()
    rect(planks, x0, top, x1 - x0, 3, "t"); rect(planks, x0, top, x1 - x0, 1, "T"); rect(planks, x0, top + 2, x1 - x0, 1, "B")
    for x in (x0 + 7, x0 + 27, x1 - 9):
        rect(planks, x, top, 2, 3, "W")
    return over(im, outline(planks, "k"))


def _commuter(x, y, skin):
    """Her head: half way to work, half asleep. A "mid" one of the kit with the lids and the mouth on whole pairs of rows, so
    that at 32 px she is still bored."""
    shade = SKINS[skin][2]
    im = put(layer(), head(skin, "afro", "black", "", "", size="mid", brows="", ears=False), x, y)
    for left in (x - 5, x + 3):
        rect(im, left, y - 7, 4, 1, shade); rect(im, left, y - 6, 4, 1, "n"); rect(im, left + 1, y - 5, 2, 1, "n")
    rect(im, x - 1, y - 2, 4, 1, SKINS[skin][4])
    for left in (x - 8, x + 8):                       # her earrings
        rect(im, left, y - 4, 2, 2, "y")
    return im


def landings():
    """She stands on the raft with a hand in the strap and reads the paper, as on the bus. (A dark arm bare to the shoulder and
    up at a bar could be an ape at 32 px, and a tight black bun over wide sleeves was a samurai: hence the long sleeve, the
    afro and the earrings. The paper held out to one side needed a paw to hold it: now it hides the arm.)"""
    skin = "triguena"
    back = sky("orange", 40)
    ellipse(back, 17, 40, 8, 8, "y")
    bands(back, (("9", 3), ("8", 3)), 40, N)
    dashes(back, ((12, 42, 12, "y"), (15, 44, 8, "T"), (4, 44, 3, "z"), (52, 43, 7, "z"), (29, 52, 5, "z")))
    front = layer()
    tube = layer()                                    # the bus's chrome: one pole and the rail. (With a pole to each side it was a window.)
    rect(tube, 2, 4, 60, 2, "s"); rect(tube, 2, 4, 60, 1, "w")
    rect(tube, 9, 6, 2, 41, "s"); rect(tube, 9, 6, 1, 41, "w")
    over(front, outline(tube, "k"))
    _grip(front, 16, 6, 17); _grip(front, 48, 6, 17)  # one empty and one in her hand: two empty ones side by side are eyes
    over(front, _deck())
    for x in (32, 40):                                # two legs, each in its shoe
        leg = layer(); rect(leg, x, 36, 4, 9, SKINS[skin][1]); rect(leg, x + 3, 36, 1, 9, SKINS[skin][2]); outline(leg, "k")
        shoe = layer(); rect(shoe, x - 1, 44, 6, 2, "R"); rect(shoe, x - 1, 45, 6, 1, "r")
        over(front, over(leg, outline(shoe, "k")))
    skirt = blob([(30, 32), (30, 32), (46, 32), (46, 32), (47, 40), (47, 40), (29, 40), (29, 40)], "P")
    lit(skirt, "P", "m", "i", 2)
    over(front, outline(skirt, "k"))
    # the sleeve and the blouse are one piece, parted by their own shade: with a black line across it was a loose sausage
    over(front, limb([(52, 27), (52, 20)], 6, skin))
    blouse = blob([(28, 38), (28, 30), (31, 27), (45, 27), (48, 30), (47, 38)], "N")
    stroke(blouse, [(44, 30), (50, 32), (52, 25)], "N", 7)
    lit(blouse, "N", "x", "K", 2)
    stroke(blouse, [(46, 28), (47, 31), (46, 36)], "K")
    over(front, outline(blouse, "k"))
    fist, ramp = layer(), dict(zip("ASD", SKINS[skin]))
    stamp(fist, ["".join(ramp.get(c, ".") for c in row) for row in
                 (".SSSSSS.", "AASSSSSD", "SDDDDSSD", "AASSSSSD", "SDDDDSSD", "AASSSSSD", ".DDDDSD.", "..SSSD..")], 48, 14)
    over(front, outline(fist, "k"))
    for x in range(50, 54):                           # hand and wrist are one
        dot(front, x, 22, ramp["S"])
    over(front, _commuter(38, 26, skin))
    over(front, _newspaper(20, 27, 22, 11))
    grip = layer(); rect(grip, 18, 32, 5, 4, SKINS[skin][1]); rect(grip, 18, 32, 5, 1, SKINS[skin][0]); rect(grip, 19, 34, 4, 1, SKINS[skin][2])
    over(front, outline(grip, "k"))
    foam(front, [(-1, 57), (8, 58), (18, 57), (32, 58), (46, 57), (56, 58), (65, 57)], N - EDGE, ("w", "x", "M"))
    return stamped(back, cut_at(front, N - EDGE), crosses=False)


def _bench(x, y, wide=28):
    """An empty bench by the water, seen a little from above: the slats of its back, its seat, its two iron feet."""
    im = layer()
    for foot in (x + 3, x + wide - 6):
        rect(im, foot, y - 13, 2, 13, "7"); rect(im, foot, y, 2, 12, "8"); rect(im, foot + 4, y + 2, 2, 7, "7")
    for top in (y - 13, y - 7):
        rect(im, x, top, wide, 4, "8"); rect(im, x, top, wide, 1, "9")
    polygon(im, [(x + 1, y), (x + wide - 1, y), (x + wide + 3, y + 5), (x - 3, y + 5)], "9")
    rect(im, x - 3, y + 5, wide + 6, 2, "7"); rect(im, x - 1, y + 3, wide + 2, 1, "8")
    return outline(im, "n")


def landings_asleep():
    """The stop, with nobody at it: a bench on the shore, somebody's paper left on it, and on its post a round lit sign with the
    raft. (With a sail to each side of the mast and four drums it was a pumpkin with a candle in it, grinning.)"""
    back = night(41, floor="n", stars=False)
    rect(back, 0, 0, N, 38, "n"); rect(back, 0, 38, N, 4, "7")
    for x, y in ((9, 7), (21, 13), (13, 23), (24, 26), (60, 6)):
        dot(back, x, y, "9")
    dark = layer()
    rect(dark, 0, 54, N, 10, "7"); rect(dark, 0, 54, N, 1, "8"); rect(dark, 0, 58, N, 6, "n")
    over(dark, _bench(7, 45, 25))
    paper_left = layer(); polygon(paper_left, [(17, 45), (26, 45), (28, 49), (18, 49)], "s"); rect(paper_left, 20, 46, 5, 1, "8"); rect(paper_left, 21, 48, 5, 1, "8")
    over(dark, outline(paper_left, "n"))
    pole = layer(); rect(pole, 44, 30, 3, 27, "8"); rect(pole, 44, 30, 1, 27, "9"); rect(pole, 41, 55, 9, 3, "8"); rect(pole, 41, 55, 9, 1, "9")
    over(dark, outline(pole, "n"))
    warm = layer()
    ellipse(warm, 45, 20, 15, 15, "u"); ellipse(warm, 45, 20, 12.6, 12.6, "W")
    for y in range(N):                                # the light is on one side of it
        for x in range(N):
            if key_at(warm, x, y) == "W" and (x - 45) + (y - 20) > 4:
                dot(warm, x, y, "T")
    rect(warm, 40, 10, 2, 13, "n")                    # the raft: its mast, one square sail, the deck, two drums, a wave
    polygon(warm, [(42, 11), (49, 11), (52, 20), (42, 20)], "r")
    rect(warm, 36, 22, 19, 2, "n"); rect(warm, 38, 24, 6, 2, "n"); rect(warm, 47, 24, 6, 2, "n")
    rect(warm, 35, 28, 20, 2, "K")
    outline(warm, "n"); rect(warm, 44, 34, 3, 3, "8"); rect(warm, 44, 34, 1, 3, "9")
    return stamped(back, dark, warm, asleep=True, crosses=1)


def landings_small(cell):
    """The stop: its round sign, with the raft cut out of it so that the dark one has it too, and the bench."""
    stamp(cell, (
        "............uuuuu.....",
        "...........uWWWWWu....",
        "..........uWW.WWWWu...",
        ".........uWWW..WWWWu..",
        ".........uWWW...WWWu..",
        ".........uWWW....WWu..",
        ".........uWWWWWWWWTu..",
        ".........uW.......Tu..",
        "tttttttt..uW.WWW.Tu...",
        "BBBBBBBB...uTTTTTu....",
        "tttttttt....uuuuu.....",
        ".B....B.......s.......",
        "tTTTTTTTt.....s.......",
        "BBBBBBBBB.....s.......",
        ".B....B......sss......",
        "ZZZZZZZZZZZZZZZZZZZZZZ",
    ), 0, 0)


# ---- every_companion: nine of the ten, as for a team's photo

## A head for a crowd: 12 px wide, its chin on an even row and its middle on an even column, so that at 32 px its eyes are two
## dots and its smile a line. The letters are head()'s.
CROWD = ("..SSSSSSSS..", ".SASSSSSSSS.", "SSASSSSSSSSD", "SASSSSSSSSSD", "SSSSSSSSSSSD", "SSSSSSSSSSSD", "SSSSSSSSSSSD", "SSSSSSSSSSSD",
         "SSSSSSSSSSDD", "SSSSSSSSSSDD", ".SSSSSSSSDD.", ".SSSSSSSDDD.", "...DDDDDD...")


def _crowd(x, y, skin, shirt, eyes="open", side=0, wide=7, foot=62):
    """Somebody of the crowd down to the hips, no hair yet: chin at x, y. eyes: open, laugh or "" (glasses go on). side: -1 or 1
    pulls the smile to one side. Nobody shows teeth, lips or a tongue: at 32 px a red mouth on a brown face is a caricature."""
    ramp = dict(zip("ASDEL", SKINS[skin]))
    light, base, dark = shirt
    body = blob([(x - wide, foot), (x - wide, foot), (x - wide, y + 6), (x - wide + 3, y + 1), (x + wide - 3, y + 1), (x + wide, y + 6), (x + wide, foot), (x + wide, foot)], base)
    lit(body, base, light, dark, 2)
    for sleeve in (x - wide + 3, x + wide - 4):       # his arms, down at his sides
        rect(body, sleeve, y + 9, 1, foot - y - 9, dark)
    outline(body, "n")
    face = layer()
    rect(face, x - 2, y, 4, 2, ramp["D"])
    stamp(face, ["".join(ramp.get(c, ".") for c in row) for row in CROWD], x - 6, y - 12)
    for left in (x - 4, x + 2):
        if eyes == "open":
            rect(face, left, y - 8, 2, 3, "n")
        elif eyes == "laugh":
            rect(face, left, y - 8, 2, 1, "n"); rect(face, left - 1, y - 7, 4, 1, "n"); dot(face, left - 1, y - 6, "n"); dot(face, left + 2, y - 6, "n")
    line_key = "n" if skin in ("negra", "canela") else "b"
    rect(face, x - 2, y - 2, 4, 1, line_key)          # its ends a pair of rows higher than its middle, or it is a flat line
    if side <= 0:
        dot(face, x - 3, y - 3, line_key)
    if side >= 0:
        dot(face, x + 2, y - 3, line_key)
    return over(body, outline(face, "k"))


def _papo(x, y):
    im = _crowd(x, y, "negra", ("9", "8", "7"), "laugh")
    for left in (x - 7, x + 5):                       # what hair he keeps, and his brows
        rect(im, left, y - 9, 2, 4, "s")
    for left in (x - 5, x + 2):
        rect(im, left, y - 10, 3, 1, "s")
    return im


def _tomas(x, y):
    im = _crowd(x, y, "canela", ("g", "e", "v"), "laugh")
    for left in (x - 6, x + 5):
        rect(im, left, y - 9, 1, 3, "w")
    return over(im, yarey(x, y - 13, 9, 8))


def _tania(x, y):
    im = layer()
    ellipse(im, x, y - 11, 9, 8, "n")
    for a in range(0, 360, 30):
        ellipse(im, x + math.cos(math.radians(a)) * 8, y - 11 + math.sin(math.radians(a)) * 7, 2, 1.8, "n")
    for dx, dy in ((-6, -16), (-2, -18), (-8, -12), (3, -17)):
        rect(im, x + dx, y + dy, 2, 1, "i")
    outline(im, "k")
    over(im, _crowd(x, y, "canela", ("s", "a", "d"), "laugh"))
    rect(im, x - 6, y - 13, 12, 2, "n"); rect(im, x - 7, y - 11, 14, 2, "y"); rect(im, x + 3, y - 11, 4, 2, "o")
    return im


def _marisol(x, y):
    im = _crowd(x, y, "negra", ("1", "m", "P"))
    wrap = blob([(x - 7, y - 10), (x - 8, y - 14), (x - 5, y - 18), (x, y - 19), (x + 5, y - 18), (x + 8, y - 14), (x + 7, y - 10), (x + 3, y - 12), (x - 3, y - 12)], "o")
    lit(wrap, "o", "t", "3", 2)
    stroke(wrap, [(x - 5, y - 15), (x, y - 14), (x + 5, y - 12)], "y", 1.6)
    knot = blob([(x + 1, y - 18), (x + 2, y - 21), (x + 6, y - 21), (x + 7, y - 18)], "o"); lit(knot, "o", "t", "3")
    return over(over(im, outline(knot, "k")), outline(wrap, "k"))


def _cap(x, y, keys, peak=1):
    """A baseball cap on one of the crowd whose chin is at x, y."""
    light, base, dark = keys
    im = blob([(x - 7, y - 10), (x - 7, y - 10), (x - 6, y - 14), (x - 3, y - 16), (x + 3, y - 16), (x + 6, y - 14), (x + 7, y - 10), (x + 7, y - 10)], base)
    lit(im, base, light, dark, 2, 2)
    if peak:
        rect(im, x - 8, y - 11, 16, 2, dark); rect(im, x - 8, y - 11, 9, 1, base)
    return outline(im, "k")


def _chino(x, y):
    im = _crowd(x, y, "canela", ("m", "P", "i"), "", 1)
    rect(im, x - 6, y - 8, 12, 1, "n"); rect(im, x - 5, y - 7, 4, 2, "n"); rect(im, x + 1, y - 7, 4, 2, "n")     # one bar of dark glass
    dot(im, x - 4, y - 7, "l"); dot(im, x + 2, y - 7, "l")
    rect(im, x, y + 3, 1, 14, "w")                    # the zip of his jacket
    return over(im, _cap(x, y, ("1", "m", "P"), 0))


def _dayana(x, y):
    im = layer()
    ellipse(im, x, y - 15.5, 3, 3, "b"); rect(im, x - 1, y - 18, 1, 1, "B"); outline(im, "k")
    over(im, _crowd(x, y, "clara", ("w", "e", "v")))
    top = blob([(x - 6, y - 8), (x - 7, y - 11), (x - 4, y - 14), (x + 4, y - 14), (x + 7, y - 11), (x + 6, y - 8), (x + 6, y - 8), (x + 4, y - 11), (x, y - 11.5), (x - 4, y - 11), (x - 6, y - 8)], "b")
    lit(top, "b", "B", "p")
    over(im, outline(top, "k"))
    rect(im, x - 2, y - 14, 4, 1, "R")                # what ties her bun
    polygon(im, [(x - 3, y + 1), (x + 3, y + 1), (x, y + 5)], "w"); polygon(im, [(x - 1, y + 1), (x + 1, y + 1), (x, y + 3)], "2")
    return im


def _yunior(x, y):
    im = _crowd(x, y, "canela", ("x", "N", "K"), "laugh", 0, 6)
    top = blob([(x - 6, y - 8), (x - 7, y - 12), (x - 3, y - 15), (x + 3, y - 15), (x + 7, y - 12), (x + 6, y - 8), (x + 6, y - 8), (x + 3, y - 11), (x - 3, y - 11), (x - 6, y - 8)], "n")
    over(im, outline(top, "k"))
    rect(im, x - 4, y - 14, 8, 2, "t"); rect(im, x - 4, y - 14, 4, 1, "W"); rect(im, x + 2, y - 13, 3, 1, "h")          # bleached above, his own black below
    return im


def _yusnavy(x, y):
    im = _crowd(x, y, "clara", ("t", "o", "3"), "open", -1)
    rect(im, x - 5, y + 6, 10, 2, "w")
    return over(im, _cap(x, y, ("9", "8", "7")))


def _alfredo(x, y):
    im = _crowd(x, y, "clara", ("w", "C", "s"), "")
    for left in (x - 5, x + 1):                       # his glasses, whole round, and the eyes behind them
        rect(im, left, y - 9, 4, 5, "a"); rect(im, left + 1, y - 8, 2, 3, "n"); rect(im, left + (0 if left > x else 3), y - 8, 1, 3, "C")
    rect(im, x - 1, y - 8, 2, 1, "a")
    for seam in (x - 2, x + 1):                       # the pleats of a guayabera
        rect(im, seam, y + 3, 1, 14, "s")
    top = blob([(x - 6, y - 8), (x - 7, y - 12), (x - 3, y - 15), (x + 3, y - 15), (x + 7, y - 12), (x + 6, y - 8), (x + 6, y - 8), (x + 4, y - 11), (x - 2, y - 12), (x - 6, y - 8)], "C")
    lit(top, "C", "w", "s", 2, 2)
    return over(im, outline(top, "k"))


NINE = ((_tania, 12, 24), (_papo, 26, 24), (_marisol, 52, 24), (_tomas, 38, 24),
        (_chino, 8, 44), (_alfredo, 56, 44), (_dayana, 20, 44), (_yusnavy, 44, 44), (_yunior, 32, 46))


def _ball(cx, cy, r, line_key="k", keys=("w", "C", "R", "s")):
    """The old baseball (items/pelota.png)."""
    light, base, seam, low = keys
    im = layer()
    ellipse(im, cx, cy, r, r, base); lit(im, base, light, low, max(1, round(r / 5)), max(2, round(r * 0.7)))
    for side in (-1, 1):
        stroke(im, [(cx + side * r * 0.95, cy - r * 0.75), (cx + side * r * 0.42, cy), (cx + side * r * 0.95, cy + r * 0.75)], seam, 1 if r < 8 else 1.6)
    return outline(cut_round(im, cx, cy, r), line_key)


def cut_round(im, cx, cy, r):
    """Nothing of the picture outside a circle."""
    for y in range(im.height):
        for x in range(im.width):
            if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 > r * r + 0.1:
                im.set(x, y, (0, 0, 0, 0))
    return im


def every_companion():
    """A team's photo: four stand, the wide hat and the tall hair among them, five kneel before them, and the boy has the ball.
    Ramón is the one who has a boat to see to. (Two fingers held up behind a head, the joke of every such photo, came out
    as an animal's ears; three rows of three large heads were a pile of heads, with bodies that belonged to nobody.)"""
    back = sky("noon", 34)
    bands(back, (("W", 2), ("S", 5), ("Z", 4)), 40, N)
    front = layer()
    for who, x, y in NINE:
        over(front, who(x, y))
    over(front, _ball(32, 54, 6))
    for x in (23, 38):                                # the boy's two hands round it
        one = layer(); rect(one, x, 53, 3, 5, "3"); rect(one, x, 53, 3, 1, "t"); rect(one, x, 55, 3, 1, "B"); over(front, outline(one, "k"))
    return stamped(back, cut_at(front, N - EDGE))


def every_companion_asleep():
    """The diamond by the sea with nobody on it, and at home the ball: for a game one needs nine. (A photographer's box camera
    said "photographs" and not "bring everybody", and at 32 px it was a cannon.)"""
    back = night(20, floor="n", stars=False)
    rect(back, 0, 0, N, N, "n"); rect(back, 0, 16, N, 2, "7"); rect(back, 0, 18, N, 1, "8")
    for x, y in ((9, 7), (21, 5), (37, 9), (52, 6), (58, 11)):
        dot(back, x, y, "9")
    dark = layer()
    home, first, second, third = (32, 56), (64, 38), (32, 23), (0, 38)
    polygon(dark, [home, first, second, third], "7")
    polygon(dark, [(32, 51), (56, 38), (32, 27), (8, 38)], "n")
    for a, b in ((home, first), (home, third), (first, second), (second, third)):
        line(dark, *a, *b, "8"); line(dark, a[0], a[1] - 1, b[0], b[1] - 1, "8")
    ellipse(dark, 35, 38, 5, 2, "7")                  # the mound
    for x, y, wide in ((54, 38, 6), (32, 24, 5), (10, 38, 6)):
        one = layer(); polygon(one, [(x - wide, y), (x, y - 3), (x + wide, y), (x, y + 3)], "9"); over(dark, outline(one, "n"))
    bat = blob([(41, 59), (40, 57), (48, 54), (57, 48), (60, 48), (60, 51), (50, 57)], "8")
    over(dark, outline(moonlit(bat, "9"), "n"))
    warm = layer()
    ellipse(warm, 26, 58, 11, 3, "n")
    over(warm, _ball(24, 49, 8.4, "n", ("W", "4", "R", "6")))
    return stamped(back, dark, warm, asleep=True, crosses=1)


def every_companion_small(cell):
    # a hat or a head of hair, a face, a shirt: four behind, five in front of them, and the ball in the middle
    stamp(cell, (
        "..nnn.......WW........",
        ".nnnnn..BBB.WWWW.oooo.",
        ".yyyyy.sBBBWWWWWWoyyo.",
        "..333..sBBB.3333.BBBB.",
        "..333...BBB.3333.BBBB.",
        ".aaaaa.8888eeeee.mmmm.",
        ".mmmabRb8ennne888mCCC.",
        ".nnn.TTT..333.888.TTT.",
        ".333.TTT..333.TTT.TTT.",
        ".333.TTT..333.TTT.TTT.",
        ".PPP.eee..NNN.ooo.CCC.",
        "PPPPneeeenNNNnooonCCCC",
        "PPwPneeeenRwwnwwwnCCCC",
        "PPwPneeeenwwwnooonCCCC",
        "PPwPneeeenwwRnooonCCCC",
        "PPwPneeeenNNNnooonCCCC",
    ), 0, 0)


# ---- stood_up: up again, with sand on it

## A small red crab (creatures/beach_crab.png), sat down, its claws at rest before it: raised, they cheered.
CRAB = (
    ".....w...w......",
    ".....k...k......",
    ".....r...r......",
    "...mRRRRRRRR....",
    "..mRRRRRRRRRr...",
    "r.RRRRRRRRRRr.r.",
    ".rRRRRRRRRRrrr..",
    "oo.rRRRRRRrr.oo.",
    "ooo.r.r.r.r.ooo3",
    ".o.r..r..r..r.o.",
)


def _medal(im, cx, cy, line_key="k", keys="Wyo"):
    """The keepsake (items/medalla_caridad.png) larger, 14 px across, cx and cy even: a gold round, and in it the Virgin, a
    crown on her, her blue cloak over a white gown and round below it, over the sea. (With no crown she was a tent, a penguin
    or a rocket; with the cloak open down to the hem, a letter A.)"""
    shine, light, low = keys
    one = layer()
    ellipse(one, cx, cy, 7.2, 7.2, "t"); lit(one, "t", light, low, 2, 2)
    ellipse(one, cx, cy, 5.4, 5.4, "4")
    stamp(one, ("...oo...", "..o33o..", "..U33i..", ".UUwwii.", ".UUwwii.", "UUUwwiii", "UUUUiiii", "LLxLLxLL", ".LLLLLL."), cx - 4, cy - 5)
    dot(one, cx - 4, cy - 6, shine); dot(one, cx - 6, cy - 4, shine); dot(one, cx - 5, cy - 5, shine)
    return over(im, outline(one, line_key))


def _dazed(x, y, skin="canela"):
    """A big head that is not all there yet: both eyes go up to what walks on it, both brows with them, half a smile. (With
    eyes of its own, two white blocks, it was a skull at 32 px, and with sand beside one of them it was crying.)"""
    im = put(layer(), recoloured(head(skin, "short", "black", "up", "half", brows="up"), {SKINS[skin][0]: SKINS[skin][1]}), x, y)
    tufts = layer()
    for left, top, lean in ((-12, -20, -3), (-9, -23, -3), (9, -23, 2), (12, -19, 3)):     # his hair dried as it liked
        blob([(x + left - 3, y + top + 5), (x + left + lean, y + top - 1), (x + left + lean, y + top - 1), (x + left + 4, y + top + 5)], "n", tufts)
    return over(outline(tufts, "k"), im)


def stood_up():
    """He sits up on the beach with sand all over him, a crab on his head, and round his neck what he had dropped. (On his bare
    chest, on a brown cord, the medal was a hole in it.)"""
    back = sky("cream", 30)
    bands(back, SKIES["cream"][1], 30, 42)
    bands(back, (("w", 1), ("S", 5), ("Z", 6), ("5", 3)), 42, N)
    front = layer()
    skin, x, y = "canela", 32, 38
    neck(front, x, y, skin, 13, 9)
    shirt = blob([(x - 23, 70), (x - 22, 53), (x - 16, 46), (x - 7, 43), (x - 7, 43), (x - 4, 46), (x, 47), (x + 4, 46), (x + 7, 43), (x + 7, 43), (x + 16, 46), (x + 22, 53), (x + 23, 70)], "l")
    lit(shirt, "l", "C", "U", 3, 2)
    for side in (-1, 1):                              # his sleeves
        stroke(shirt, [(x + side * 13, 54), (x + side * 14, 64)], "U")
    over(front, outline(shirt, "k"))
    for side in (-1, 1):                              # the cord, over the shirt and down to the ring of the medal
        stroke(front, [(x - 0.5 + side * 8, 44), (x - 0.5 + side * 5, 47), (x - 0.5 + side * 1, 49)], "p", 1.6)
    over(front, _dazed(x, y, skin))
    crab = layer(); stamp(crab, CRAB, x - 8, 3); outline(crab, "k")
    over(front, crab)
    _medal(front, x, 54)
    for gx, gy, key in ((23, 32, "W"), (24, 32, "W"), (22, 30, "S"), (24, 34, "S"), (26, 33, "W"), (25, 31, "W"),
                        (24, 17, "W"), (29, 16, "S"), (41, 17, "W"), (44, 20, "S"), (20, 21, "W"),
                        (13, 53, "W"), (14, 53, "W"), (16, 57, "W"), (12, 59, "w"), (47, 52, "W"), (49, 56, "W"), (50, 56, "W"), (46, 59, "w")):
        dot(front, gx, gy, key)
    return stamped(back, cut_at(front, N - EDGE))


def stood_up_asleep():
    """The medal on the night sand, its cord thrown down in a loop, and the small crab of the won picture that has come to
    look, one claw on the cord. (A big crab that smiled and held it up was laughing at whoever had dropped it.)"""
    back = canvas(N, N, "n")
    sand = blob([(-6, 70), (-6, 14), (10, 13), (26, 9), (42, 10), (56, 14), (70, 12), (70, 70)], "7")
    for x in range(N):                                # the last of the water ends in an edge, and the rest is sand
        y = next(y for y in range(N) if sand.alpha(x, y))
        rect(sand, x, y, 1, 1, "9"); rect(sand, x, y + 1, 1, 1, "n")
    for x, y in ((8, 44), (13, 53), (22, 58), (47, 52), (55, 46), (40, 58), (57, 57), (6, 33), (28, 14), (44, 16), (9, 58), (50, 40)):
        rect(sand, x, y, 2, 1, "8")
    over(back, sand)
    for x, y in ((49, 33), (52, 36), (54, 33), (57, 37), (58, 33)):       # it came along here: its feet, two and two
        rect(back, x, y, 1, 2, "n")
    ellipse(back, 34, 54, 14, 3, "n")
    hollow = blob([(-6, 70), (-6, 55), (8, 56), (22, 60), (44, 59), (58, 53), (70, 51), (70, 70)], "n"); over(back, hollow)
    warm = layer()
    cord = stroke(layer(), [(30, 28), (25, 23), (17, 25), (10, 31), (7, 25), (11, 18), (20, 18), (29, 16), (38, 19), (37, 25), (31, 28)], "W", 1.6)
    over(warm, outline(cord, "n"))
    one = layer()
    ellipse(one, 30, 42, 12.2, 12.2, "t"); lit(one, "t", "W", "o", 2, 2)
    ellipse(one, 30, 42, 9.4, 9.4, "6"); ellipse(one, 30.5, 42.5, 8.9, 8.9, "4")
    figure = layer()                                  # as on the small one: her crown, her face, the cloak round the gown, the sea
    stamp(figure, (
        ".....o.oo.o.....",
        ".....oooooo.....",
        "....Uo3333oi....",
        "....UU3333ii....",
        "....UU3333ii....",
        "...UUUU33iiii...",
        "...UUUUwwiiii...",
        "..UUUUwwwwiiii..",
        "..UUUUwwwwiiii..",
        "..UUUUwwwwiiii..",
        ".UUUUUwwwwiiiii.",
        ".UUUUUUwwiiiiii.",
        ".UUUUUUUiiiiiii.",
        "LLLxxLLLLLxxLLLL",
        "LLLLLLxxxLLLLLLL",
        "LLLLLLLLLLLLLLLL",
        "LLLLLLLLLLLLLLLL",
    ), 22, 34)
    disc = layer(); ellipse(disc, 30.5, 42.5, 8.9, 8.9, "4"); over(one, inside(disc, figure))
    over(warm, outline(one, "n"))
    ring = layer(); ellipse(ring, 30, 29, 2.4, 2.4, "t"); rect(ring, 29, 28, 2, 2, "n"); over(warm, outline(ring, "n"))
    crab = layer()                                    # one claw up and open, with the cord between its two tips
    stamp(crab, (
        "...........W...W....",
        "...........9...9....",
        "99..9......8...8....",
        "9...99...99888888...",
        "9...89..998888888887",
        "98.888.9988888888887",
        ".8888..9888888888877",
        "..888.8888888888877.",
        "...8888888888888777.",
        "......788888888777..",
        "........77777777....",
    ), 37, 16)
    outline(crab, "n")
    stamp(crab, ("8..8.....8..8", "8..8.....8..8", ".8..8...8..8.", ".8..8...8..8."), 43, 27)
    over(warm, crab)
    return stamped(back, warm, asleep=True, crosses=False)


def stood_up_small(cell):
    stamp(cell, (
        "....bbbbbbbb..........",
        "..bb........bb........",
        ".b............b.......",
        ".b............b.......",
        "..bb...yy...bb........",
        "....byyyyyob..........",
        "....yyWUUWoo..........",
        "...yyWUTTUWoo..R...R..",
        "...yyWUTTUWoo.RR..RR..",
        "...yyUUwwUUoo.R.w.w.RR",
        "...yyUUwwUUoo.RRkRkRR.",
        "....yUUUUUUo...RRRRR..",
        "SSSS.ooooooSSSrRrrrRr.",
        "SSSSSS6666SSSSr.r.r.r.",
    ), 0, 1)


LOGROS = {
    "runs": Logro("turquoise", runs, runs_asleep, "day", runs_small),
    "landings": Logro("orange", landings, landings_asleep, "dawn", landings_small),
    "every_companion": Logro("noon", every_companion, every_companion_asleep, "day", every_companion_small),
    "stood_up": Logro("cream", stood_up, stood_up_asleep, "sand", stood_up_small),
}
