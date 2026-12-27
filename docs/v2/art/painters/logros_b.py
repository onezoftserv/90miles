"""Four of the achievement pictures: by_raft, last_island, landing and companion."""
from logros_kit import *


# ---- by_raft: the raft of the game from its side, and all of it hangs on one knot

def _tie(im, x, y, tall=7, keys=("W", "6")):
    """Three turns of rope round a beam."""
    one = layer()
    rect(one, x, y, 4, tall, keys[0]); rect(one, x + 1, y, 1, tall, keys[1]); rect(one, x + 3, y, 1, tall, keys[1])
    return over(im, outline(one, "b"))


def _knot(cx, cy, left, right, wide=3, size=0.74, keys=("W", "Z"), line_key="n"):
    """The fisherman's knot of the keepsake (items/nudo_pescador.png), wide open: a loop to each side with the wood seen
    through it, crossed in the middle, and the two ends out along the beam to columns `left` and `right`, where they are made
    fast. It stands to one side of the picture: in the middle of it, under a mast, its two loops were the eyes of a face."""
    im = layer()
    path = [(-13, 7), (-7, 5), (-2, 1), (4, -4), (10, -7), (16, -4), (16, 2), (9, 4), (0, 4.4), (-9, 4), (-16, 2), (-16, -4), (-10, -7), (-4, -4), (2, 1), (7, 5), (13, 7)]
    path = [(cx + x * size, cy + y * size) for x, y in path]
    path = [(left, path[0][1])] + path + [(right, path[-1][1])]
    for a, b in ((8, 12), (0, 5), (4, 9), (11, 15), (13, 19)):       # what is drawn later goes over
        rope(im, path[a:b], keys, line_key, wide)
    return im


def _sail(mast, top, foot, keys="lUi", patches="T6Rr", line_key="k"):
    """The raft's own sail, two cloths wide and full of wind, with its two patches. Its luff is at column `mast`."""
    light, base, dark = keys
    tall = foot - top
    im = blob([(mast, top), (mast, top), (mast + 15, top + 1), (mast + 15, top + 1), (mast + 24, top + tall * 0.3), (mast + 29, top + tall * 0.66), (mast + 31, foot), (mast + 31, foot), (mast, foot), (mast, foot)], base)
    lit(im, base, light, dark, 4, 2)
    for y in range(N):                                # the seam
        if key_at(im, mast + 15, y) in (light, base):
            dot(im, mast + 15, y, dark)
    for x, y, wide, high, key, shade in ((mast + 3, top + 5, 9, 9, patches[0], patches[1]), (mast + 18, top + 15, 8, 7, patches[2], patches[3])):
        rect(im, x, y, wide, high, key)
        for d in range(0, wide, 2):
            dot(im, x + d, y, shade); dot(im, x + d + 1 if d + 1 < wide else x, y + high - 1, shade)
        for d in range(0, high, 2):
            dot(im, x, y + d, shade); dot(im, x + wide - 1, y + d, shade)
    return outline(im, line_key)


def _raft(x0, x1, top, deep, keys, line_key="k"):
    """The raft from its side: its two drums, the turquoise door and the boards seen on edge, and the broad dark beam below them
    that holds it all. keys: the beam's light, base and shade, then the drums' two ramps, then the edges of the boards."""
    (light, base, dark), one, two, boards = keys
    im = layer()
    for x, ramp in ((x0 + 3, one), (x1 - 26, two)):
        drum = layer()
        rect(drum, x, top + deep - 1, 23, 13, ramp[1]); rect(drum, x, top + deep + 1, 23, 2, ramp[0]); rect(drum, x, top + deep + 8, 23, 4, ramp[2])
        for hoop in (x + 7, x + 15):
            rect(drum, hoop, top + deep, 1, 12, ramp[2])
        over(im, outline(drum, line_key))
    beam = layer()
    rect(beam, x0 + 1, top + 3, x1 - x0 - 2, deep - 3, base); rect(beam, x0 + 1, top + deep - 2, x1 - x0 - 2, 2, dark); rect(beam, x0 + 1, top + 3, x1 - x0 - 2, 1, dark)
    over(im, outline(beam, line_key))
    edge = layer()
    rect(edge, x0, top, x1 - x0, 3, base)
    run = (x1 - x0) / len(boards)
    for n, key in enumerate(boards):
        rect(edge, round(x0 + n * run), top, round(run) - 1, 2, key)
    return over(im, outline(edge, line_key))


def by_raft():
    """The raft of the game (structures/raft.png and raft_sail.png) under full sail, tied with one knot. (Coming straight at us
    it was a chest, or a face: whatever is the same on both sides ends up with eyes.)"""
    back = sky("noon", 42)
    cloud(back, 3, 12); cloud(back, 48, 33)
    front = layer()
    mast = layer()
    rect(mast, 23, 1, 3, 38, "B"); rect(mast, 23, 1, 1, 38, "t"); rect(mast, 25, 1, 1, 38, "b")
    over(front, outline(mast, "k"))
    stroke(front, [(23, 5), (14, 20), (6, 35)], "b", 2.4); stroke(front, [(23, 5), (14, 20), (6, 35)], "W")
    over(front, _sail(27, 3, 31))
    boom = layer(); rect(boom, 21, 32, 39, 2, "B"); rect(boom, 21, 32, 39, 1, "t"); over(front, outline(boom, "k"))
    over(front, _raft(3, 60, 36, 15, ("Bbp", "lUi", "to3", "tTEXTt")))
    over(front, _knot(40, 44, 14, 60))
    _tie(front, 9, 36, 14)
    foam(front, [(0, 57), (8, 58), (24, 59), (40, 58), (50, 56), (58, 53), (64, 52)], N - EDGE, ("w", "x", ""))
    return stamped(back, cut_at(front, N - EDGE))


def by_raft_asleep():
    """The raft from its side, up on the sand with its sail set, and the rope one pulls it by lying loose: nobody has put it in
    the water yet. (From in front in the dark it was planks and a rolling pin; and the one lit thing was the rope in a ring
    with a tail, which is the last thing to leave in a dark picture.)"""
    back = night(40, floor="7", stars=False)
    rect(back, 0, 0, N, 40, "n")
    for x, y in ((7, 9), (13, 22), (56, 12), (51, 28), (8, 33)):
        dot(back, x, y, "9")
    sand = blob([(-6, 70), (-6, 52), (14, 49), (40, 48), (70, 51), (70, 70)], "n")
    moonlit(sand, "9", ((0, -1),))
    for x, y, long in ((5, 56, 5), (44, 60, 8), (52, 55, 6), (8, 61, 7)):
        rect(sand, x, y, long, 1, "7")
    over(back, sand)
    dark = layer()
    for x in (14, 34):
        drum = layer()
        rect(drum, x, 42, 17, 10, "8"); rect(drum, x, 42, 17, 2, "9"); rect(drum, x, 48, 17, 4, "7")
        for hoop in (x + 5, x + 11):
            rect(drum, hoop, 42, 1, 10, "7")
        over(dark, outline(drum, "n"))
    planks = layer(); rect(planks, 8, 37, 48, 5, "8"); rect(planks, 8, 37, 48, 1, "C"); rect(planks, 8, 40, 48, 2, "7"); over(dark, outline(planks, "n"))
    sail = blob([(28, 6), (28, 6), (43, 7), (43, 7), (52, 15), (56, 24), (57, 32), (57, 32), (28, 32), (28, 32)], "8")
    lit(sail, "8", "9", "7", 3, 2)
    rect(sail, 42, 7, 1, 25, "7")
    for x, y, key, shade in ((32, 11, "9", "7"), (45, 21, "7", "n")):
        rect(sail, x, y, 8, 7, key)
        for d in range(0, 8, 2):
            dot(sail, x + d, y, shade); dot(sail, x + d + 1, y + 6, shade)
    over(dark, outline(sail, "n"))
    mast = layer(); rect(mast, 24, 3, 3, 34, "8"); rect(mast, 24, 3, 1, 34, "9"); rect(mast, 22, 33, 36, 2, "8"); rect(mast, 22, 33, 36, 1, "9"); over(dark, outline(mast, "n"))
    warm = layer()
    rope(warm, [(11, 39), (8, 44), (7, 50), (12, 55), (22, 54), (31, 55), (37, 59), (48, 58), (55, 55)], ("W", "6"), "n", 3)
    rope(warm, [(11, 36), (13, 39), (11, 43)], ("W", "6"), "n", 2.6)
    return stamped(back, dark, warm, asleep=True, crosses=1)


def by_raft_small(cell):
    stamp(cell, (
        ".......B..............",
        ".......B.lUUUi........",
        "......WB.lTTUUUi......",
        ".....W.B.lTTUiRRi.....",
        ".....W.B.lUUUiRRUi....",
        "....W..B.lUUUiUUUi....",
        "....W..B.iiiiiiiiii...",
        "...W..BBBBBBBBBBBBB...",
        "tTTTTTEEETTTXXXTTTTTt.",
        "bbWbbbbbWWWbbWWWbbbbb.",
        "bbWbbbbWWbWWWWbWWbbbb.",
        "bbWWWWWWWWWbWWWWWWWWW.",
        ".lUUUUUUUi..tooooooo3.",
        ".iUUUUUUUi..3ooooooo3.",
        "wwwwxwwwwwwwwwwxwwwxww",
    ), 0, 1)


# ---- last_island: from the last bar of sand the other side is seen, and over there they have light

HORIZON = 34
## The other side: (left, right, top) of each tower, from the horizon up.
TOWERS = ((0, 6, 20), (6, 12, 25), (12, 28, 28), (28, 34, 22), (34, 40, 27), (40, 45, 23), (45, 50, 19), (50, 56, 13), (56, 64, 20))


def _coast(wall="n", edge="i"):
    im = layer()
    for x0, x1, top in TOWERS:
        rect(im, x0, top, x1 - x0, HORIZON - top, wall)
        rect(im, x0, top, 1, HORIZON - top, edge); rect(im, x0, top, x1 - x0, 1, edge)
    return im


def _windows(im, lit_one):
    """Two by two, on even columns and rows. lit_one(x, y) is the key of each."""
    for x0, x1, top in TOWERS:
        for y in range(top + 2 + top % 2, HORIZON - 1, 4):
            for x in range(x0 + 1 + (x0 + 1) % 2, x1 - 1, 4):
                key = lit_one(x, y)
                if key:
                    rect(im, x, y, 2, 2, key)
    return im


def _bar(top=52):
    """The last of the sand."""
    im = blob([(-6, 70), (-6, top + 4), (8, top + 1), (24, top), (42, top + 1), (58, top + 4), (72, top + 8), (72, 70)], "S")
    tone(im, [(-6, top + 8), (20, top + 5), (44, top + 6), (72, top + 11), (72, 72), (-6, 72)], "Z")
    return im


def _shore(top, keys=("S", "Z", "w", "x")):
    """The last of the sand with the sea's edge on it."""
    sand, shade, edge, wash = keys
    im = recoloured(_bar(top), {"S": sand, "Z": shade})
    for x in range(N):
        y = next((y for y in range(N) if im.alpha(x, y)), N)
        rect(im, x, y - 1, 1, 1, wash); rect(im, x, y, 1, 1, edge)
    return im


def _fan(cx, cy, r, foot, keys="wsaqCDw", line_key="k", wires=""):
    """A house's electric fan on its foot: a cage of rings and wires, and three blades that lean one after another (round
    petals and a red hub made a flower of it)."""
    ring, shade, wire, hole, blade, blade_dark, hub = keys
    im = layer()
    rect(im, cx - 2, cy, 4, foot - cy, shade); rect(im, cx + 1, cy, 1, foot - cy, wire)
    base = blob([(cx - r * 0.62, foot + 3), (cx - r * 0.62, foot + 3), (cx - r * 0.5, foot), (cx, foot - 1.6), (cx + r * 0.5, foot), (cx + r * 0.62, foot + 3), (cx + r * 0.62, foot + 3)], ring)
    lit(base, ring, None, shade, 1)
    over(im, base); outline(im, line_key)
    cage = layer()
    ellipse(cage, cx, cy, r, r, ring); lit(cage, ring, None, shade, 1)
    ellipse(cage, cx, cy, r - 1.7, r - 1.7, hole)
    for turn in (0, 120, 240):
        def at(angle, far):
            a = math.radians(turn + angle)
            return cx + math.cos(a) * far * (r - 2.4), cy + math.sin(a) * far * (r - 2.4)
        polygon(cage, [at(-100, 0.12), at(-62, 0.6), at(-46, 1), at(-22, 1.02), at(2, 0.98), at(10, 0.5), at(20, 0.12)], blade)
        polygon(cage, [at(-20, 1.02), at(2, 0.98), at(10, 0.5), at(20, 0.12), at(-10, 0.3)], blade_dark)
    if wires:                                         # over a blade, over the dark
        for y in range(N):
            for x in range(N):
                dx, dy = math.floor(x + 0.5 - cx), math.floor(y + 0.5 - cy)
                far = math.hypot(dx, dy)
                if min(abs(far - r * 0.45), abs(far - r * 0.7)) < 0.5:
                    dot(cage, x, y, wires[1] if key_at(cage, x, y) == hole else wires[0])
    ellipse(cage, cx, cy, max(2, r * 0.2), max(2, r * 0.2), hub)
    return over(im, outline(cage, line_key))


def _fan_white(cx, cy, r, foot):
    """The same fan where it is one thing of three and small: a whole white ring, two pixels wide, and three broad blades that
    lean, nothing finer."""
    im = layer()
    rect(im, cx - 2, cy, 4, foot - cy, "s"); rect(im, cx + 1, cy, 1, foot - cy, "a")
    base = blob([(cx - r * 0.62, foot + 3), (cx - r * 0.62, foot + 3), (cx - r * 0.5, foot), (cx, foot - 1.6), (cx + r * 0.5, foot), (cx + r * 0.62, foot + 3), (cx + r * 0.62, foot + 3)], "w")
    lit(base, "w", None, "s", 1)
    over(im, base); outline(im, "k")
    cage = layer()
    ellipse(cage, cx, cy, r, r, "w"); ellipse(cage, cx, cy, r - 2, r - 2, "7")
    for turn in (-90, 30, 150):
        def at(angle, far):
            a = math.radians(turn + angle)
            return cx + math.cos(a) * far * (r - 2.6), cy + math.sin(a) * far * (r - 2.6)
        blob([at(0, 0), at(-50, 0.6), at(-38, 1), at(4, 1.05), at(26, 0.8), at(30, 0.4)], "C", cage)
    ellipse(cage, cx, cy, 2, 2, "a")
    return over(im, outline(cage, "k"))


def _plug(x, y, keys="wCCs", line_key="k", lying=False):
    """A plug with its two flat pins up, 8x12, its top left at x, y; lying: its pins to the right, 12x8. The pins are
    metal and parted from the body by a dark row: all of one white they were the ears of a rabbit."""
    body, shade, pin, dark = keys
    im = canvas(12, 16)
    for at in (2, 6):
        rect(im, at, 1, 2, 4, pin); rect(im, at + 1, 1, 1, 4, dark); rect(im, at, 5, 2, 1, "n" if line_key == "k" else dark)
    rect(im, 1, 6, 8, 5, body); rect(im, 2, 11, 6, 2, body); rect(im, 7, 7, 2, 4, shade); rect(im, 6, 11, 2, 2, shade)
    if lying:
        up, im = im, canvas(16, 12)
        for yy in range(16):
            for xx in range(12):
                if up.alpha(xx, yy):
                    im.set(13 - yy, xx, up.get(xx, yy))
    outline(im, line_key)
    return over(layer(), im, x - 1, y - 1)


def last_island():
    """A grandmother in her house dress, from behind, on the last of the sand. She has brought the electric fan, and holds
    its plug up to the coast of lights: over there they have where to put it."""
    back = layer()
    bands(back, (("i", 4), ("P", 6), ("m", 9), ("2", 6), ("T", 6)), 0, HORIZON)
    bands(back, (("u", 3), ("8", 4), ("9", 6)), HORIZON, N)
    # no window and no gleam behind the fan: at 32 px it was one more of the lights
    over(back, _windows(_coast(), lambda x, y: "" if x > 37 and y > 24 else ("y" if noise(x, y, 4) > 0.35 else "W") if noise(x, y, 9) > 0.18 else ""))
    gleam(back, 6, HORIZON + 2, 50, 5, ("y", "T"), salt=6)
    over(back, _shore(54))
    front = layer()
    who, x, skin = layer(), 20, "canela"
    base, shade = SKINS[skin][1], SKINS[skin][2]
    rect(back, x - 10, 60, 24, 1, "6")
    for dx in (-5, 5):                                # her legs, and her slippers from the heel
        over(who, limb([(x + dx, 44), (x + dx, 55)], 5, skin))
        shoe = layer(); rect(shoe, x + dx - 4, 56, 7, 4, "m"); rect(shoe, x + dx - 4, 58, 7, 2, "P"); rect(shoe, x + dx - 2, 55, 4, 2, base)
        over(who, outline(shoe, "k"))
    over(who, limb([(x - 7, 28), (x - 14, 35), (x - 8, 41)], 5, skin))
    over(who, _plug(35, 5, ("w", "C", "C", "a")))                           # behind her fist, and its cord comes out again below
    over(who, arm([(x + 6, 28), (x + 15, 32), (x + 18, 24)], skin, "fist", size="mid"))
    dress = blob([(x - 9, 28), (x - 6, 24), (x + 6, 24), (x + 9, 28), (x + 8, 37), (x + 12, 51), (x + 12, 51), (x - 12, 51), (x - 12, 51), (x - 8, 37)], "X")
    lit(dress, "X", "x", "L", 2)
    for dx, y in ((-4, 28), (4, 30), (0, 34), (4, 38), (-6, 42), (0, 42), (6, 44), (-8, 48), (-2, 48), (4, 48)):
        rect(dress, x + dx, y, 2, 2, "w")
    over(who, outline(dress, "k"))
    palm = layer()                                    # her hand on her hip, the thumb behind
    stamp(palm, (".SSS.", "SSSSS", "DDDSS", "SSSSS", "DDDS."), x - 9, 37)
    over(who, outline(recoloured(palm, {"S": base, "D": shade}), "k"))
    neck(who, x, 24, skin, 8, 2)
    for side in (-1, 1):                              # her ears
        ear = layer(); ellipse(ear, x + side * 7.6, 17, 2, 2.6, base if side < 0 else shade); over(who, outline(ear, "k"))
    # grey hair combed up, all of it, into a bun
    hair = blob([(x - 7.6, 16), (x - 6.4, 10), (x, 7), (x + 6.4, 10), (x + 7.6, 16), (x + 5, 21), (x, 22.4), (x - 5, 21)], "s")
    lit(hair, "s", "C", "a", 2, 2)
    for path in ([(x - 4, 20), (x - 4, 14), (x - 1, 9)], [(x, 21), (x + 0.5, 15), (x, 9)], [(x + 4, 20), (x + 4, 14), (x + 1, 9)]):
        stroke(hair, path, "a")
    over(who, outline(hair, "k"))
    bun = layer()
    ellipse(bun, x, 6, 5, 3.8, "s"); lit(bun, "s", "C", "a", 2, 2); stroke(bun, [(x - 2, 6), (x + 1, 7), (x + 3, 5)], "a")
    over(who, outline(bun, "k"))
    over(front, who)
    over(front, _fan_white(51, 38, 10, 55))
    cord = stroke(layer(), [(38, 25), (39, 34), (35, 46), (39, 56), (46, 57)], "w")
    over(front, outline(cord, "k"))
    put(front, hand("fist", skin, False, "mid", ""), x + 18, 24)
    return stamped(back, front)


def last_island_asleep():
    """The fan, alone on the sand, with nowhere to put its plug; and far away over the black water, one light."""
    back = night(HORIZON, floor="n")
    rect(back, 0, 0, N, HORIZON, "n")
    for x, y in ((7, 9), (10, 22), (53, 7), (57, 18), (12, 30)):
        dot(back, x, y, "9")
    over(back, _shore(50, ("n", "n", "8", "7")))
    for x, y in ((6, 56), (15, 60), (24, 62), (47, 60), (57, 57), (37, 61)):       # grains: in dashes it was the sea still
        rect(back, x, y, 2, 1, "7")
    # the one light stands on its own bit of coast: loose over the horizon it was a letter, or a candle
    coast = blob([(46, HORIZON), (46, HORIZON), (50, HORIZON - 2), (57, HORIZON - 3), (66, HORIZON - 1), (66, HORIZON), (66, HORIZON)], "7"); over(back, coast)
    rect(back, 0, HORIZON, N, 1, "8"); rect(back, 54, HORIZON - 4, 2, 2, "y")
    dashes(back, ((54, HORIZON + 2, 2, "y"), (53, HORIZON + 5, 4, "o"), (54, HORIZON + 8, 3, "y")))
    warm = layer()
    over(warm, _fan(23, 23, 17, 44, ("W", "6", "6", "n", "8", "7", "W"), "n", "n7"))
    over(warm, outline(stroke(layer(), [(31, 47), (37, 47), (38, 51), (30, 54), (24, 57), (32, 58), (42, 55)], "W"), "n"))
    over(warm, _plug(42, 51, ("W", "Z", "s", "a"), "n", lying=True))
    return stamped(back, warm, asleep=True)


def last_island_small(cell):
    stamp(cell, (
        "....sCa...C.C.........",
        "...ssssa..C.C.........",
        "...sCsaa..www.........",
        "...sCsaa..www.....n...",
        "...sssaa...3......y...",
        "....33a....33..n..n...",
        "..3xXXL...33..ny.nyn..",
        ".3.xwXL3333...nn.nnnn.",
        ".3.xXXL......ynynnyny.",
        ".33xXwL......nnnnnnnn.",
        "...xXXXL.....yy.y.yy..",
        "..xwXXXL..............",
        "..xXXwXLL.............",
        "...3..3...............",
        "SSmmSmmSSSSSSSSSS.....",
        "ZZPPZPPZZZZZZZZZZZZZZZ",
    ), 0, 0)


# ---- landing: the first step on dry sand

def _key(cx, top, size=1.0, line_key="k", tones="Wyt6", hole=2.9, lean=0):
    """The almendrón's key (items/llave_almendron.png): a bow with its hole, a shaft, two teeth. 13x26 at size 1. It leans
    `lean` degrees round the middle of its hole, its foot to the left."""
    shine, light, base, dark = tones
    im = layer()
    c, s, mid = math.cos(math.radians(lean)), math.sin(math.radians(lean)), top + 6 * size

    def at(points):
        return [(cx + (x * c - (y - 6) * s) * size, mid + (x * s + (y - 6) * c) * size) for x, y in points]

    def bar(x0, y0, x1, y1):
        if lean:
            polygon(im, at([(x0, y0), (x1, y0), (x1, y1), (x0, y1)]), base)
        else:
            rect(im, round(cx + x0 * size), round(top + y0 * size), round((x1 - x0) * size), round((y1 - y0) * size), base)
    blob(at([(-7, 6), (-5, 1), (0, 0), (5, 1), (7, 6), (5, 11), (0, 12.6), (-5, 11)]), base, im)
    bar(-2, 11, 2, 26); bar(1, 17, 6, 20); bar(1, 22, 7, 25)
    lit(im, base, light, dark, 2, 2)
    rect(im, round(cx - 4 * size), round(top + 2 * size), round(3 * size), 1, shine)
    for y in range(N):
        for x in range(N):
            if (x + 0.5 - cx) ** 2 + (y + 0.5 - mid) ** 2 <= (hole * size) ** 2:
                im.set(x, y, (0, 0, 0, 0))
    return outline(im, line_key)


def _hanging_hand(x, y, skin):
    """An arm at somebody's side, its hand shut on a cord: the back of it to us, the fingers going under, the thumb in
    front. x, y: the middle of the wrist. The cord leaves it 12 rows below."""
    ramp = dict(zip("ASDE", SKINS[skin]))
    im = limb([(x + 4, y - 16), (x + 1, y - 5), (x, y + 1)], 6, skin, "")
    rows = ("..ASSSSD...", ".ASSSSSSS..", ".ASSSSSSSS.", "AASSSSSSEAS", "ASSSSSSSEAS", "ASSSSSSEAAS", "ASDSSDSEASS", "ASDSSDSEASS", ".SDSSDSESSD", ".SDSSDSDED.", "..DDDDDD...")
    stamp(im, ["".join("." if c == "." else ramp[c] for c in row) for row in rows], x - 5, y)
    return outline(im, "k")


def landing():
    """From the knees down: one foot leaves the foam in its flip-flop, the other, bare, is on dry sand. And the key."""
    back = sky("early", 14)
    bands(back, (("9", 1), ("M", 3), ("X", 5), ("Y", 5)), 14, N)
    dashes(back, ((3, 19, 7, "C"), (29, 20, 5, "C"), (3, 28, 5, "x"), (27, 33, 5, "x"), (3, 38, 4, "x")))
    # the wave ends here: foam, wet sand, dry sand
    polygon(back, [(64, 34), (46, 37), (26, 45), (10, 64), (64, 64)], "w")
    polygon(back, [(64, 37), (48, 40), (31, 48), (21, 64), (64, 64)], "E")
    polygon(back, [(64, 40), (50, 43), (36, 50), (28, 64), (64, 64)], "W")
    front = layer()
    skin = "negra"
    light, base, dark, deep = SKINS[skin][:4]
    # the leg behind: its heel is up, the flip-flop goes with it. The other flip-flop stayed at sea
    sole = blob([(2, 49), (4, 47.6), (12, 52), (20, 56), (29, 57), (31, 58.6), (29, 61), (19, 60.4), (10, 56.6), (3, 52)], "y")
    lit(sole, "y", "W", "t", 2)
    over(front, outline(sole, "k"))
    leg = blob([(16, 12), (28, 12), (25, 24), (20, 34), (18.6, 40), (21, 45), (27, 50), (30, 54), (28.4, 57), (22, 57), (14, 53.4), (6, 50), (4.6, 46), (8, 42), (10.4, 35), (12.6, 24)], base)
    lit(leg, base, light, dark, 2)
    over(front, outline(leg, "k"))
    strap = stroke(layer(), [(27, 51.6), (22, 49), (16, 50), (12, 53)], "y", 2.2)
    over(front, outline(strap, "p"))
    for x, y in ((23, 55), (26, 55)):                 # its toes, before the strap
        rect(front, x, y, 1, 2, deep)
    rect(front, 28, 54, 2, 1, "2")
    over(front, limb([(28, -6), (22, 9)], 17, "ClU"))
    over(front, limb([(12.6, 13.6), (27, 18)], 6, "wCl"))
    # the leg in front, bare, flat on the sand that is dry
    rect(back, 33, 56, 28, 2, "S")
    leg = blob([(33, 14), (44, 14), (44.6, 26), (42.8, 37), (43.6, 41.6), (48, 45.4), (54, 47.6), (58, 50.6), (57.4, 55), (50, 55.6), (43, 54), (37, 55.6), (32.4, 53.6), (31.8, 47), (34, 40), (33, 28)], base)
    lit(leg, base, light, dark, 2)
    over(front, outline(leg, "k"))
    for x, y in ((45, 53), (47, 53), (49, 52), (52, 51)):       # its toes, the big one last and the only one with a nail to be seen
        rect(front, x, y, 1, 55 - y, deep); dot(front, x, 55, "k")
    rect(front, 55, 51, 2, 2, "2")
    dot(front, 36, 42, light); dot(front, 37, 43, dark)
    over(front, limb([(39, -6), (39, 13)], 17, "ClU"))
    over(front, limb([(32, 16.6), (46, 16.6)], 6, "wCl"))
    foam(front, [(0, 56), (8, 59), (16, 62), (24, 65)], N - EDGE, ("w", "x", "w"))
    over(front, _key(54, 24, 0.82, hole=3.2))
    cord = layer(); rect(cord, 54, 18, 1, 6, "W"); rect(cord, 53, 23, 2, 3, "W"); dot(cord, 55, 23, "Z")
    over(front, outline(cord, "b"))
    over(front, _hanging_hand(55, 9, skin))
    return stamped(back, front)


def landing_asleep():
    """The key on the shore, stood in the dry sand with its cord still tied to it, and nobody has come by yet. (Its foot in a
    heap as blue as the water, with a point to each side, it was stuck in a wave or in the back of a ray.)"""
    back = canvas(N, N, "n"); rect(back, 0, 14, N, 1, "7")
    dashes(back, ((7, 18, 6, "7"), (50, 19, 7, "7"), (12, 25, 5, "7"), (53, 27, 5, "7"), (7, 33, 7, "7"), (50, 35, 8, "7")))
    for x, y in ((9, 6), (19, 10), (54, 5), (59, 11)):
        dot(back, x, y, "9")
    # the last wave ends in its own white edge, and from there on it is all sand
    sand = blob([(-6, 70), (-6, 40), (8, 41), (22, 45), (38, 47), (52, 44), (70, 39), (70, 70)], "7")
    for x in range(N):
        y = next(y for y in range(N) if sand.alpha(x, y))
        rect(sand, x, y, 1, 2, "9"); rect(sand, x, y + 2, 1, 2, "n")
    for x, y in ((7, 46), (13, 50), (55, 45), (58, 50), (52, 51), (7, 54), (49, 56), (24, 59)):
        rect(sand, x, y, 2, 1, "8")                        # its grains
    over(back, sand)
    over(back, blob([(-6, 70), (-6, 59), (10, 59), (30, 61), (48, 59), (70, 55), (70, 70)], "n"))
    ellipse(back, 40, 49, 11, 2.4, "n")                  # its shade, and the hole it has made
    warm = cut_at(_key(36, 9, 1.55, line_key="n", hole=3.2), 50)
    cord = layer()
    stroke(cord, [(31, 14), (25, 22), (21, 34), (17, 46), (12, 52), (16, 57), (26, 54), (34, 56), (42, 55)], "W", 1.6)
    outline(cord, "n")
    for x in range(30, 34):                           # it goes in through the ring: no line there, that would cut the key
        for y in range(12, 17):
            if key_at(cord, x, y) == "n" and warm.alpha(x, y):
                cord.set(x, y, (0, 0, 0, 0))
    return stamped(back, warm, cord, asleep=True)


def landing_small(cell):
    stamp(cell, (
        "..CllllU........W.....",
        "..CllllU........W.....",
        "..wCCCCCl.......W.....",
        "...3BBb.......yyyyt...",
        "...3BBb......yytttt6..",
        "...3BBb......yt...t6..",
        "...3BBb......yt...t6..",
        "...3BBb......yttttt6..",
        "...3BBb.......ytt66...",
        "...3BBBb.......yt.....",
        "..3BBBBBBb.....ytt6...",
        "..3BBBBBBBBb...yt.....",
        "..BBBBBBBBBBb..yttt6..",
        "..bBBb.bbbbbb.........",
        "wwSSSSSSSSSSSSSSSSSSSS",
        "wwxZZZZZZZZZZZZZZZZZZZ",
    ), 0, 0)


# ---- companion: one towel and one coffee, and two to them

def _cup(cx, top, tones="wCs", line_key="k", size=1.0, upside=False):
    """The little cup of the coffee at home, its handle to the right: 14x9 at size 1. upside: put away, mouth down."""
    light, base, dark = tones
    im = layer()

    def at(points):
        return [(cx + x * size, top + (9 - y if upside else y) * size) for x, y in points]
    stroke(im, at([(4.6, 2), (8.4, 1.8), (8, 5), (3.6, 6)]), base, max(1.6, 1.6 * size))
    polygon(im, at([(-6, 0), (6, 0), (4.6, 7), (3, 9), (-3, 9), (-4.6, 7)]), light)
    tone(im, at([(2, 0), (7, 0), (5, 9), (0, 9), (2, 6)]), base, light)
    tone(im, at([(4.4, 0), (7, 0), (5, 9), (2, 9), (4, 6)]), dark, base)
    if upside:
        rect(im, round(cx - 2.6 * size), round(top - 1), round(5.2 * size), 2, base)              # its foot, and its lip below
        rect(im, round(cx - 6.6 * size), round(top + 8 * size), round(13.2 * size), 2, light)
        rect(im, round(cx + 2 * size), round(top + 8 * size), round(4.6 * size), 2, base)
    else:
        ellipse(im, cx, top, 6 * size, 1.9 * size, light); ellipse(im, cx, top + 0.3, 4.6 * size, 1.1 * size, "b")
    return outline(im, line_key)


def _towel(necks=(16, 48)):
    """One towel round two people: over his shoulder, across both and over hers, with a dip at each neck. Its stripes hang
    in one curve across the two, so that it is one towel and not two shawls."""
    a, b = necks
    im = blob([(-2, 72), (-2, 72), (-2, 51), (3, 45), (a - 7, 40), (a - 5, 40), (a, 43.6), (a + 5, 40), (a + 7, 40), (28, 42.6), (32, 43.6), (36, 42.6),
               (b - 7, 40), (b - 5, 40), (b, 43.6), (b + 5, 40), (b + 7, 40), (61, 45), (66, 51), (66, 72), (66, 72)], "R")
    for x in range(N):
        low = 45 + ((x - 32) / 32) ** 2 * 7
        for y in range(N):
            if im.alpha(x, y) and (0 <= y - low < 4 or 9 <= y - low < 13):
                dot(im, x, y, "W")
    for path in ([(5, 42), (4, 50), (5, 70)], [(12, 44), (10, 52), (11, 70)], [(59, 42), (60, 50), (59, 70)], [(52, 44), (54, 52), (53, 70)]):
        fold = stroke(layer(), path, "k", 1.6)
        for y in range(N):
            for x in range(N):
                if fold.alpha(x, y) and im.alpha(x, y):
                    dot(im, x, y, "r" if key_at(im, x, y) in "Rr" else "T")
    lit(im, "R", None, "r", 2); lit(im, "W", None, "T", 2)
    return outline(im, "k")


def _cupped(x, y, skin):
    """A hand round the left side of a cup: the back of the hand, and four fingers one over another to the right."""
    ramp = dict(zip("ASDE", SKINS[skin]))
    im = layer()
    stamp(im, ["".join("." if c == "." else ramp[c] for c in row) for row in (
        "..SSSSS....", ".ASSSSSSS..", "ASSSSDDDDD.", "ASSSSASSSSS", "ASSSSDDDDDD", "ASSSSASSSSS", "ASSSSDDDDDD", "SSSSSASSSS.", ".SSSSDDDD..", ".SSSSASSS..", "..SSDDDD...")], x, y)
    return outline(im, "k")


def _pinch(x, y, skin):
    """A hand that has a cup by its handle: the thumb on top, the fingers shut through it."""
    ramp = dict(zip("ASDE", SKINS[skin]))
    im = layer()
    stamp(im, ["".join("." if c == "." else ramp[c] for c in row) for row in (
        "..SSSS.....", ".ASSSSSS...", ".DDDSSSSS..", ".ASSSDSSSS.", "ASSSSDSSSS.", "DDDDDDSSSSD", "ASSSSDSSSSD", "DDDDDSSSSSD", ".ASSSDSSSD.", ".DDDDSSSDD.", "...SSSDDD..")], x, y)
    return outline(im, "k")


def _steam(points, key, wide=1.6):
    return stroke(layer(), points, key, wide)


def companion():
    """An old man and a young woman in one towel, in the drizzle, a hand of each on the one cup."""
    back = sky("grey", 32)
    rect(back, 0, 0, N, 9, "s")
    for x, wide, deep in ((3, 9, 5), (17, 8, 8), (31, 9, 4), (43, 6, 7), (58, 9, 6)):      # a cloud, and not a roof
        ellipse(back, x, 3, wide, deep, "a")
    for x, y in ((8, 13), (31, 4), (37, 14), (60, 12), (5, 24), (33, 30), (28, 19), (61, 27)):
        rect(back, x, y, 1, 2, "w"); rect(back, x - 1, y + 2, 1, 2, "w")
    front = layer()
    for x, skin in ((16, "negra"), (48, "clara")):
        rect(front, x - 9, 37, 18, 8, "r")            # the towel behind the neck
        neck(front, x, 37, skin, 10, 10)
    over(front, _towel())
    put(front, recoloured(head("negra", "short", "grey", "laugh", "smile", nose="large"), {"n": "p"}), 16, 38)
    for y in range(23, 27):                           # brows a tone darker than his hair: pale ones on dark skin are eyes at 32 px
        for x in range(6, 27):
            if key_at(front, x, y) == "s":
                dot(front, x, y, "a")
    put(front, recoloured(head("clara", "bun", "red", "laugh", "smile"), {"1": "T"}), 48, 38)
    # where the towel parts, and an arm of each comes out to the one cup
    gap = blob([(9, 70), (9, 70), (13, 59), (21, 51), (32, 49), (43, 51), (51, 59), (55, 70), (55, 70)], "p")
    over(front, outline(gap, "k"))
    over(front, limb([(14, 68), (20, 58)], 9, "Csa"))
    over(front, limb([(51, 68), (46, 58)], 9, "gGe"))
    # its steam in two wisps with air between them: one white line from the cup to the clouds was lightning
    over(front, _steam([(29, 45), (27.6, 43), (30, 40), (28.6, 37)], "C", 1.6)); over(front, _steam([(34, 44), (32.4, 40), (34.6, 36), (33, 32)], "C", 1.6))
    over(front, _cup(30, 47, size=1.1))
    rect(front, 36, 50, 2, 3, "a")                    # what is seen through its handle: black there was a hole in the cup
    over(front, _cupped(16, 48, "negra")); over(front, _pinch(40, 48, "clara"))
    return stamped(back, cut_at(front, N - EDGE))


def companion_asleep():
    """Two cups on a plank ashore: one is served, and the other waits, mouth down, for whoever comes."""
    back = night(22, floor="n")
    rect(back, 0, 0, N, 22, "n")
    front = layer()
    plank = layer()                                   # an old board on two blocks, its nails and its end to us
    for x in (9, 48):
        rect(plank, x, 57, 8, 7, "7"); rect(plank, x + 6, 57, 2, 7, "n")
    rect(plank, 1, 49, 62, 5, "7"); rect(plank, 1, 49, 62, 1, "9"); rect(plank, 1, 54, 62, 4, "7"); rect(plank, 1, 54, 62, 1, "n")
    for x in (5, 57):
        rect(plank, x, 51, 2, 1, "n"); rect(plank, x, 55, 2, 2, "9")
    over(front, outline(plank, "n"))
    ellipse(front, 24, 51, 13, 1.6, "n"); ellipse(front, 50, 51, 11, 1.4, "n")
    over(front, _cup(48, 38, "987", "n", 1.4, upside=True))
    warm = _cup(20, 32, "WT6", "n", 1.9)
    rect(front, 43, 42, 2, 5, "C"); rect(front, 41, 49, 8, 1, "C")
    for points, wide in (([(17, 28), (14, 23), (18, 17), (15, 11)], 2), ([(24, 28), (26, 24), (23, 20), (25, 16)], 1.6)):
        over(front, _steam(points, "9", wide))
    dot(front, 15, 9, "9"); dot(front, 26, 14, "9")
    return stamped(back, front, warm, asleep=True, crosses=1)


def companion_small(cell):
    stamp(cell, (
        "..............33......",
        "....CCss......33......",
        "...CCssssa..o33333b...",
        "...sBBBBBa..33TTT33...",
        "...3BBBBBb..3TTTTT2...",
        "...3BBBBBb..1TTTTT2...",
        "...3BBBBBb..1TTTTT2...",
        "....BBBBb....TTTT2....",
        "..RRRRRRRRRRRRRRRRRr..",
        ".RWWWWWWWWWWWWWWWWWWr.",
        ".RRRRRRRwwwwwRRRRRRRr.",
        "RWWWWWBBwwwwCTTWWWWWWr",
        "RRRRRRBBbwwC2TTRRRRRrr",
        "RWWWWWBBbnnn2TTWWWWWWr",
        "RRRRRRRpnnnnnpRRRRRRrr",
        "RRRRRRRpnnnnnpRRRRRRrr",
    ), 0, 0)


LOGROS = {
    "by_raft": Logro("noon", by_raft, by_raft_asleep, "day", by_raft_small),
    "last_island": Logro("dusk", last_island, last_island_asleep, "lights", last_island_small),
    "landing": Logro("early", landing, landing_asleep, "dawn", landing_small),
    "companion": Logro("grey", companion, companion_asleep, "storm", companion_small),
}
