"""Four of the achievement pictures: scenes, every_cay, ways_off and never_caught, in the hand of logros_a.py; the kit
(logros_kit.py) says how one is drawn."""
from logros_kit import *


# ---- scenes: somebody with a bag of popcorn, all eyes, and the light of a feast that is not seen

## The string of bulbs of both pictures, and each bulb on it.
STRING = ((0, 4), (16, 9), (34, 10), (52, 7), (66, 2))
BULBS = ((8, 7, "y"), (20, 10, "R"), (32, 11, "g"), (44, 9, "c"), (56, 6, "o"))


def _bulb(im, x, y, key, shine="w", line_key="k", socket="s"):
    """A coloured bulb hanging from its string; x, y: the top of its socket."""
    one = layer()
    rect(one, x - 1, y, 2, 2, socket); rect(one, x - 2, y + 2, 4, 4, key); rect(one, x - 1, y + 6, 2, 1, key); rect(one, x - 2, y + 2, 2, 2, shine)
    return over(im, outline(one, line_key))


PUFF = ("..ww.w..", ".wwwwww.", "wwWwwwwT", "wwwwWwWT", ".wWTwwT.", "..TTWT..")


def _puff(im, x, y, line_key="", edge=""):
    """One popped grain; x, y: its top left. edge: a fine line of its own, so that a heap is grains and not cream."""
    one = canvas(12, 10)
    stamp(one, PUFF, 1, 1)
    if line_key or edge:
        outline(one, line_key or edge)
    return over(im, one, x - 1, y - 1)


def _popcorn(cx, top, foot, half, grains, line_key="k", edge="t"):
    """The striped bag, a little wider at its mouth, and its heap. top: the row of its mouth; half: half its width there."""
    im = layer()
    for x, y in grains:
        _puff(im, cx + x, top + y, edge=edge)
    rim = outline(im.copy(), line_key)                # the heap's own outer line is the dark one
    for y in range(N):
        for x in range(N):
            if im.alpha(x, y) and key_at(im, x, y) == edge and any(not (0 <= x + a < N and 0 <= y + b < N) or not im.alpha(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, -1))):
                dot(rim, x, y, line_key)
            elif rim.alpha(x, y) and not im.alpha(x, y):
                rim.set(x, y, (0, 0, 0, 0))
    im = cut_at(rim, top + 1)
    bag = layer()
    for y in range(top, foot):
        inset = (y - top) // 7
        for x in range(cx - half + inset, cx + half - inset):
            red = (x - cx + half) // 4 % 2 == 0
            right = x >= cx + half - inset - 3
            dot(bag, x, y, ("r" if right else "R") if red else ("C" if right else "w"))
    rect(bag, cx - half, top, half * 2, 1, "w")
    return over(im, outline(bag, line_key))


def _feast(im, cx, cy, top):
    """The light of the feast, in beams from beyond the edge at cx, cy, under the row `top` of the string of bulbs."""
    for y in range(N):
        for x in range(N):
            if y >= top(x):
                turn = math.degrees(math.atan2(cy - y - 0.5, cx - x - 0.5))
                dot(im, x, y, "P" if (turn + 90) % 18 < 6 else "m")
    return im


def scenes():
    """The paper cone of peanuts was an ice cream, a torch or a mallet at 32 px; a striped bag of popcorn is itself."""
    back = sky("party", 36)
    rect(back, 0, 8, N, 10, "i")
    _feast(back, 74, 40, lambda x: 21 - 0.0055 * (x - 32) ** 2)
    string = layer()
    stroke(string, STRING, "k")
    for x, y, key in BULBS:
        _bulb(string, x, y, key)
    for x, y, key in ((60, 22, "y"), (56, 30, "c"), (60, 40, "w"), (4, 26, "g"), (60, 52, "g")):
        rect(string, x, y, 2, 2, key)
    front = layer()
    dress = blob([(18, 70), (20, 57), (29, 51), (51, 51), (60, 57), (62, 70)], "e")
    lit(dress, "e", "G", "v", 2)
    over(front, outline(dress, "k"))
    neck(front, 40, 50, "negra", 9, 4)
    put(front, head("negra", "short", "grey", "", "half", turn=2, brows="up"), 40, 48)
    for x in (34, 46):                                # both pupils to the feast, each a whole pixel at 32
        stamp(front, ("nnnnn", "44nn", "44nn", "44nn"), x, 37)
    over(front, _popcorn(14, 40, 68, 10, ((-6, -12), (-10, -8), (-1, -9), (2, -5), (-5, -6), (-10, -3), (-3, -2), (3, -1))))
    _puff(front, 17, 21, "k")
    over(front, arm([(32, 58), (31, 70), (27, 64), (23, 59)], "negra", "fist", size="big", sleeve=("G", "e", "v"), cuff=2))
    for y in range(54, N):                            # the sleeve is of the same shirt: no black between the two
        for x in range(33, 42):
            if key_at(front, x, y) == "k" and key_at(front, x + 1, y) in "eGv":
                dot(front, x, y, "v")
    return stamped(back, string, front)


def scenes_asleep():
    """The same string, with one bulb on, and under it a chair kept for somebody, with the popcorn on it."""
    back = canvas(N, N, "n")
    for x, y in ((9, 28), (54, 24), (11, 40), (57, 37), (47, 5), (25, 4)):
        dot(back, x, y, "9")
    ellipse(back, 32, 59, 20, 1.6, "7")
    dark, warm = layer(), layer()
    stroke(dark, STRING, "7")
    for n, (x, y, _) in enumerate(BULBS):
        if n != 2:
            _bulb(dark, x, y, "8", "9", "n", "7")
    chair = layer()
    for x in (24, 37):                                # the legs behind
        rect(chair, x, 48, 3, 8, "7")
    for x in (17, 44):                                # its back: two posts and two boards, wider than the bag
        rect(chair, x, 24, 3, 22, "7"); rect(chair, x, 24, 1, 22, "8")
    for y in (26, 34):
        rect(chair, 20, y, 24, 5, "7"); rect(chair, 20, y, 24, 1, "9")
    for x in (16, 45):
        rect(chair, x, 49, 3, 11, "8"); rect(chair, x, 49, 1, 11, "9")
    outline(chair, "n")
    seat = layer(); polygon(seat, [(18, 44), (46, 44), (49, 50), (15, 50)], "7"); rect(seat, 15, 48, 34, 2, "9")
    over(chair, outline(seat, "n"))
    over(dark, chair)
    over(warm, _popcorn(32, 34, 48, 7, ((-4, -9), (-8, -5), (0, -6), (-4, -3), (1, -2), (-8, -1)), "n", "6"))
    _bulb(warm, 32, 11, "y", "W", "n", "s")
    return stamped(back, dark, warm, asleep=True, crosses=1)


def scenes_small(cell):
    stamp(cell, (
        "nn..................nn",
        "..nnnn..........nnnn..",
        "...yy.nnnnnnnnnn.cc...",
        "...yy............cc...",
        "......................",
        ".........wwWW.........",
        "......wwWwwWWTwW......",
        ".....wwWWTwwWTTWT.....",
        ".....wWWTTwWWTWTT.....",
        ".....RRwwwRRRwwwRr....",
        ".....RRwwwRRRwwwRr....",
        "......RwwwRRRwwwr.....",
        "......RwwwRRRwwwr.....",
        "......RwwwRRRwwCr.....",
        "......RwwwRRRwwCr.....",
        "......................",
    ), 0, 0)


# ---- every_cay: an old suitcase and the nine places it has been

## One sticker for each kind of cay, "w" the white paper it is cut from: the sandbar's palm, the coast's shell, the mangrove,
## the lighthouse, the wreck, the reef's crab, the gulls' rock, the storm and the last buoy.
STICKERS = {
    "palm": (
        "...wwwwwwww...",
        ".wwccGGcGGcww.",
        ".wcGGGGGGGGcw.",
        "wcGGccGBccGGcw",
        "wcGcccBBcccGcw",
        "wccccccBBccccw",
        "wzzzzzzBBzzzzw",
        "wKKKSSSBBSSKKw",
        "wKSSSSSSSSSSKw",
        ".wLLLLLLLLLLw.",
        ".wwLLLLLLLLww.",
        "...wwwwwwww...",
    ),
    "lighthouse": (
        "wwwwwwwwwwww",
        "wnnnnrrnnnnw",
        "wyynkWWknnnw",
        "wyyykWWknnnw",
        "wyynwwwCnnnw",
        "wnnnwwwCnnnw",
        "wnnnrrrrnnnw",
        "wnnnrrrrnnnw",
        "wnnnwwwCnnnw",
        "wnnnwwwCnnnw",
        "wnnrrrrrrnnw",
        "wnnrrrrrrnnw",
        "wnsaaaaaaanw",
        "wuaaaaaaaauw",
        "wwwwwwwwwwww",
    ),
    "shell": (
        "...wwwwwwww...",
        "..wLm1mm1mLw..",
        ".wLm1m11m1mLw.",
        "wLmm1m11m1mmLw",
        "wm1mP1mm1Pm1mw",
        "wm1mPmmmmPm1mw",
        "wLmPmPmmPmPmLw",
        "wLLmPmPPmPmLLw",
        ".wLLmPmmPmLLw.",
        ".wLLLmPPmLLLw.",
        "..wLmmmmmmLw..",
        "...wwwwwwww...",
    ),
    "storm": (
        "....wwwwww....",
        "..wwnnssnnww..",
        ".wnnssssssnnw.",
        ".wnssssssssnw.",
        "wnssssssssssnw",
        "wnaaaaaaaaaanw",
        "wnnnnnyyyynnnw",
        "wnnnnyyyynnnnw",
        "wnnnyyyyyynnnw",
        "wnnnnnnyyynnnw",
        ".wnnnnyyynnnw.",
        ".wnnnnyynnnnw.",
        "..wwnyynnnww..",
        "....wwwwww....",
    ),
    "wreck": (
        "wwwwwwwwwwwwwwww",
        "wzzzzzzzbzzzzzzw",
        "wzzzzzzbbzzzzzzw",
        "wzzwwwzbbzzzzrzw",
        "wzzwCwwbzzzrrrzw",
        "wzrrrwwbzrrrrrzw",
        "wzrrrrrrrrrrkkzw",
        "wzzrrrrrrrrrrzzw",
        "wKKKpppppppKKKKw",
        "wKLLKKKKKKKKLLKw",
        "wwwwwwwwwwwwwwww",
    ),
    "crab": (
        "..wwwwwwwwwwww..",
        ".wRRWWWWWWWWRRw.",
        "wRRWRWnWWnWRWRRw",
        "wRRRRWnWWnWRRRRw",
        "wWRRWRRRRRRWRRWw",
        "wWWRRRmmRRRRRWWw",
        "wWWWRRRRRRRRWWWw",
        "wWRRRRRRRRRRRRWw",
        "wWRWrrrrrrrrWRWw",
        "wWWRSRSSSSRSRWWw",
        ".wSSSSSSSSSSSSw.",
        "..wwwwwwwwwwww..",
    ),
    "gull": (
        "wwwwwwwwwwwwww",
        "wllllllwwllllw",
        "wlllllwwkwlllw",
        "wlllllwwwoollw",
        "wlwwwwwwwllllw",
        "wllsssswwllllw",
        "wllllssslllllw",
        "wlllaaaaallllw",
        "wllaaEaaaadllw",
        "wlaaaaaaaaddlw",
        "wKKKKKKKKKKKKw",
        "wwwwwwwwwwwwww",
    ),
    "mangrove": (
        "...wwwwwwwwww...",
        ".wwzGGGggGGGzww.",
        "wzGGgggGGGGGGGzw",
        "wGGggGGGGeGGeGGw",
        "wGeGGeGeeGeeeeGw",
        "wzeezbbbbbbzeezw",
        "wzzzbbBBbbbbzzzw",
        "wzzbbzbBbzzbbzzw",
        "wzbbzbbbbbbzbbzw",
        "wzbzzbzbbzbzzbzw",
        "wLbLLbLbbLbLLbLw",
        ".wLxLLxLLxLLxLw.",
        "..wwwwwwwwwwww..",
    ),
    "buoy": (
        "....wwwwww....",
        "...wzzyyzzw...",
        ".wwzzzkkzzzww.",
        "wzzzzRRRrzzzzw",
        "wzzzzRRRrzzzzw",
        "wzzzwwwwCCzzzw",
        "wzzzwwwwCCzzzw",
        "wzzRRRRRRrrzzw",
        "wzRRRRRRRRrrzw",
        "wLLRRRRRRrrLLw",
        "wKLLxxxxxxLLKw",
        ".wKKKKKKKKKKw.",
        "..wwwwwwwwww..",
    ),
}


## Where each is stuck: three rows of three, none of them quite in line.
STUCK = (("palm", 6, 20), ("wreck", 41, 19), ("lighthouse", 24, 20), ("shell", 8, 33), ("storm", 43, 31), ("crab", 24, 36),
         ("mangrove", 6, 46), ("gull", 44, 46), ("buoy", 26, 48))


def _sticker(name, x, y, im, under="b"):
    one = canvas(20, 20)
    stamp(one, STICKERS[name], 1, 1)
    shade = one.copy()
    for yy in range(20):
        for xx in range(20):
            if one.alpha(xx, yy):
                dot(shade, xx, yy, under)
    over(im, shade, x, y); over(im, one, x - 1, y - 1)
    return im


def _suitcase(keys="t3Bb", cap="Csa", cord="W6", line_key="k"):
    """An old leather suitcase from in front: its handle mended with a cord, two clasps, a cap on each corner."""
    light, base, dark, deep = keys
    grip = layer()
    stroke(grip, [(22, 18), (22.5, 9), (27, 6), (37, 6), (41.5, 9), (42, 18)], dark, 5); lit(grip, dark, base, deep, 1)
    for x in range(26, 38):
        for y in range(3, 10):
            if grip.alpha(x, y):
                dot(grip, x, y, cord[1] if (x + y) % 3 == 0 else cord[0])
    outline(grip, line_key)
    im = blob([(4, 24), (5, 17), (12, 15), (52, 15), (59, 17), (60, 24), (60, 54), (59, 60), (52, 61), (12, 61), (5, 60), (4, 54)], base)
    lit(im, base, light, dark, 3, 2)
    over(grip, outline(im, line_key))
    for x in (12, 46):                                # the clasps
        one = layer(); rect(one, x, 14, 6, 5, cap[1]); rect(one, x, 14, 6, 1, cap[0]); rect(one, x + 2, 16, 2, 2, deep); over(grip, outline(one, line_key))
    return grip


def every_cay():
    back = sky("morning", 30)
    case = _suitcase()
    for name, x, y in STUCK:
        _sticker(name, x, y, case)
    return stamped(back, case)


def every_cay_asleep():
    """The same suitcase with eight places kept, and the first sticker, which everybody has."""
    back = night(46, sea=False, floor="n")
    rect(back, 0, 57, N, 1, "8")
    case = _suitcase("8777", "877", "87", "n")
    for name, x, y in STUCK[1:]:
        one = canvas(20, 20)
        stamp(one, ["".join("." if c == "." else "8" for c in row) for row in STICKERS[name]], 1, 1)
        rim = outline(one.copy(), "9", inside=True)
        for yy in range(20):                          # the dashes of a place kept
            for xx in range(20):
                if key_at(rim, xx, yy) == "9" and (xx + yy) % 6 < 3:
                    dot(one, xx, yy, "9")
        outline(one, "n")
        over(case, recoloured(one, {"8": "n", "9": "n"}), x, y); over(case, one, x - 1, y - 1)
    return stamped(back, case, _sticker(*STUCK[0], layer(), "n"), asleep=True, crosses=2)


def every_cay_small(cell):
    """The pictures on it are the cell's own sky and sea, so that the dark one has them too."""
    stamp(cell, (
        ".......tttttttt.......",
        "......tB......Bt......",
        "......B........B......",
        "..tttttttttttttttttt..",
        ".tt3GGG.33rr33mmmm3BB.",
        ".t3G.BG33.ww.3mPPm33B.",
        ".t33SSS33.rr.33mm333B.",
        ".t333333333333333333B.",
        ".t3..B.33R..R33..ww3B.",
        ".t3.wB.33RRRR3www.33B.",
        ".t3rrrr33.RR.33.aa.3B.",
        ".t33rr333....3aaaa33B.",
        ".tB3333333333333333BB.",
        "..BBBBBBBBBBBBBBBBBB..",
    ), 0, 1)


# ---- ways_off: a way across with all the ways across in it

def _parasol(cx, cy, half=20, tall=12, lean=0.0, keys="RWr4m", gores=7, line_key="k"):
    """The beach umbrella that does for a sail: its hem has its middle at cx, cy, and it leans `lean` radians to the right.
    keys: the two stripes, the two in shade, and the shine of the first."""
    one, two, one_low, two_low, shine = keys
    im = layer()
    for y in range(N):
        for x in range(N):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            u = (dx * math.cos(lean) + dy * math.sin(lean)) / half
            v = (dx * math.sin(lean) - dy * math.cos(lean)) / tall
            if abs(u) > 1:
                continue
            gore = int((math.asin(max(-0.999, min(0.999, u / math.sqrt(max(0.001, 1 - min(0.98, max(0.0, v)) ** 2))))) / math.pi + 0.5) * gores)
            hem = (math.asin(u) / math.pi + 0.5) * gores
            low = -2.4 / tall * math.sin(math.pi * (hem % 1.0))         # each gore hangs a little
            if not low <= v <= math.sqrt(max(0.0, 1 - u * u)):
                continue
            dark = u * 0.9 - v * 0.35 > 0.36 or v < 0.02
            dot(im, x, y, (one_low if dark else shine if u < 0.1 and v > 0.45 and u * u + v * v > 0.72 else one) if gore % 2 == 0 else two_low if dark else two)
    top = (cx + math.sin(lean) * (tall + 1), cy - math.cos(lean) * (tall + 1))
    tip = layer(); rect(tip, round(top[0]) - 1, round(top[1]) - 1, 2, 3, "B")
    over(tip, im)
    return outline(tip, line_key)


def _outboard(x, y):
    """The motor of the wreck (items/wreck_motor), hung on the stern: x, y the top left of its hood."""
    im = layer()
    rect(im, x + 3, y + 9, 5, 22, "s"); lit(im, "s", "C", "a", 1)
    outline(im, "k")
    hood = blob([(x, y + 10), (x, y + 10), (x, y + 3), (x + 2, y), (x + 9, y), (x + 11, y + 3), (x + 11, y + 10), (x + 11, y + 10)], "U")
    lit(hood, "U", "l", "i", 2)
    rect(hood, x + 1, y + 5, 9, 2, "w")
    return over(im, outline(hood, "k"))


def _tub(keys="1mP", feet="Wyt", line_key="k"):
    """An old bath from the fifties, pink, on its lion's feet: its edge rolled, and its back higher than its foot."""
    light, base, dark = keys
    im = layer()
    for x, flip in ((17, False), (45, True)):
        foot = canvas(12, 10)
        rows = (".bbbb.", ".abbb.", "aabbc.", "abbc..", "bbcc..", "bbbbc.")
        rows = ["".join({"a": feet[0], "b": feet[1], "c": feet[2], ".": "."}[c] for c in (r[::-1] if flip else r)) for r in rows]
        stamp(foot, rows, 1, 1)
        over(im, outline(foot, line_key), x, 51)
    body = blob([(13, 40), (13, 40), (40, 40), (50, 38), (58, 33), (58, 33), (58, 42), (54, 50), (46, 55), (22, 55), (15, 50)], base)
    lit(body, base, None, dark, 3)
    tone(body, [(15, 42), (19, 42), (20, 48), (25, 53), (20, 53), (15, 48)], light, base)
    over(im, outline(body, line_key))
    edge = layer()
    stroke(edge, [(12.5, 40), (30, 40), (42, 40), (51, 37), (60, 31)], base, 4)
    lit(edge, base, light, dark, 1, 2)
    return over(im, outline(edge, line_key))


def _pilot(x, y, skin="clara"):
    """Dressed for the plane that did not come: flying goggles pushed up on the hair. x, y: the chin."""
    im = layer()
    put(im, head(skin, "curls", "brown", "laugh", "", size="mid", brows=""), x, y)
    rect(im, x - 6, y - 10, 13, 3, "T"); rect(im, x - 6, y - 10, 13, 1, "2")    # a forehead: hair right down to the eyes was a bear
    stamp(im, ("n......n", "nrrrrrrn", ".nRRRRn.", "..2222.."), x - 3, y - 3)
    band = layer()
    for i in range(20):                               # the strap goes round the head
        rect(band, x - 10 + i, y - 15 + (1 if 3 < i < 16 else 0), 1, 2, "U")
    inside(im, band)
    for left in (x - 7, x + 1):
        one = canvas(9, 7)
        rect(one, 1, 1, 6, 4, "z"); rect(one, 1, 3, 6, 2, "c"); rect(one, 2, 1, 2, 2, "w")
        over(im, outline(one, "n"), left - 1, y - 17)
        rect(im, left + 1, y - 8, 4, 1, "b")          # a brow, clear of the laughing eye
    return im


def ways_off():
    """A bath with a motor and a beach umbrella, and one hand to each. Inner tubes along its side were the wheels of a
    pram, and an oar was one thing too many."""
    back = sky("noon", 48)
    cloud(back, 3, 10); cloud(back, 47, 41)
    ship = layer()
    over(ship, _parasol(45, 17, 19, 12, 0.36, keys="RWr4R"))
    over(ship, limb([(47, 15), (43, 44)], 2.4, ("t", "B", "b"), glow=1))
    # his shirt is green and well over the edge: a yellow one just under it was what the bath was full of
    shirt = blob([(17, 52), (17, 39), (21, 34), (24, 33), (32, 33), (35, 34), (39, 39), (39, 52)], "G")
    lit(shirt, "G", "g", "e", 2)
    over(ship, outline(shirt, "k"))
    over(ship, cut_at(_outboard(2, 30), 60))
    cloth = ("g", "G", "e")
    over(ship, arm([(34, 37), (42, 40), (45, 32)], "clara", "fist", sleeve=cloth, cuff=1))
    over(ship, arm([(22, 37), (16, 37), (13, 32)], "clara", "rest", flip=True, sleeve=cloth, cuff=1))
    over(ship, _pilot(28, 32))
    over(ship, _tub(), 0, 2)
    foam(ship, [(-1, 54), (6, 53), (13, 58), (30, 60), (48, 60), (58, 58), (64, 59)], N - EDGE, ("w", "x", "L"))
    return stamped(back, ship)


def _board(x, y, long, side, keys="978", line_key="n"):
    """An arrow of a signpost, 8 rows high and pointed. x, y: its square end, its top; side: 1 points right."""
    light, base, dark = keys
    one = layer()
    for i in range(8):
        far = round(long - (abs(i - 3.5) - 0.5))
        for d in range(far):
            key = light if i == 0 or (i < 4 and d >= far - 1) else dark if i > 5 or (i >= 4 and d >= far - 2) else base
            dot(one, x + d if side > 0 else x - 1 - d, y + i, key)
    return outline(one, line_key)


def ways_off_asleep():
    """The post that says which way: eight ways to go, stood in the very bath of the won one, ashore and dry. One board is lit and
    has its drawing, a raft; the other seven are still blank. (With no post to be seen and nothing on any board they were
    fingers, feathers or a pencil.)"""
    back = canvas(N, N, "n")
    for x, y in ((6, 8), (57, 5), (59, 30), (5, 34), (60, 14), (4, 21)):
        dot(back, x, y, "9")
    rect(back, 0, 46, N, 8, "7"); rect(back, 0, 46, N, 1, "8")                         # the sea, and the sand it stands on
    for x, y, long in ((4, 50, 5), (57, 49, 5), (4, 59, 6), (55, 60, 5)):
        rect(back, x, y, long, 1, "n" if y < 54 else "7")
    ellipse(back, 34, 60, 25, 2.4, "7")
    dark, warm = layer(), layer()
    post = layer(); rect(post, 30, 3, 4, 50, "8"); rect(post, 30, 3, 2, 50, "9")
    for side, y, long in ((-1, 4, 15), (-1, 13, 19), (-1, 22, 14), (-1, 31, 18), (1, 7, 16), (1, 25, 18), (1, 34, 11)):
        over(dark, _board(30 if side < 0 else 34, y, long, side, "987"))
    over(dark, outline(post, "n"))
    over(dark, recoloured(_tub("987", "C98", "n"), {"8": "7"}), 0, 2)
    over(warm, _board(31, 16, 28, 1, "WTt"))
    stamp(warm, ("...BB...", "...BBB..", "...BBBB.", "BBBBBBBB", ".BBBBBB."), 41, 17)
    rect(warm, 32, 19, 2, 2, "B")
    return stamped(back, dark, warm, asleep=True, crosses=1)


def ways_off_small(cell):
    stamp(cell, (
        "............RRWWR.....",
        "..........RRWWWRRWW...",
        ".........RRWWWRRRWWR..",
        ".........RWWW.B.RWWWR.",
        "......bbb.R..B.....RR.",
        ".....bbbbb...B........",
        "UUU..bTTTb..B.........",
        "UwU.TGTTTG.TB.......11",
        "UUUTGGGGGGeT......11mm",
        ".s.11111111111111111mP",
        ".s..1mmmmmmmmmmmmmmmP.",
        ".s..1mmmmmmmmmmmmmmPP.",
        ".s...mmmmmmmmmmmmPPP..",
        "ww....yPPPPPPPPPPy..w.",
        "wwwx.wyywwwwwwwwyywwxw",
        "xwwwwwwxwwwwxxwwwwwwww",
    ), 0, 0)


# ---- never_caught: the guard looks hard at an empty sea, and what he looks for goes by behind him

OLIVE = ("O", "v", "V")


def _officer_cap(cx, brim):
    """The guard's olive cap (hair_cap in the game), with nothing pinned on it: no country's badge."""
    im = blob([(cx - 12, brim - 4), (cx - 17, brim - 9), (cx - 15, brim - 14), (cx - 6, brim - 17), (cx + 6, brim - 17), (cx + 15, brim - 14), (cx + 17, brim - 9), (cx + 12, brim - 4)], "v")
    tone(im, [(cx - 17, brim - 7), (cx - 15, brim - 15), (cx - 4, brim - 19), (cx + 7, brim - 17), (cx - 4, brim - 14), (cx - 11, brim - 11), (cx - 13, brim - 6)], "O")
    tone(im, [(cx + 9, brim - 18), (cx + 18, brim - 13), (cx + 17, brim - 2), (cx + 6, brim - 2), (cx + 13, brim - 9)], "V")
    outline(im, "k")
    band = layer()
    rect(band, cx - 12, brim - 5, 24, 4, "V"); rect(band, cx - 12, brim - 5, 12, 1, "O"); rect(band, cx + 6, brim - 4, 6, 3, "q")
    over(im, outline(band, "k"))
    peak = blob([(cx - 14, brim - 1), (cx - 8, brim - 2), (cx + 8, brim - 2), (cx + 14, brim - 1), (cx + 12, brim + 2), (cx, brim + 3), (cx - 12, brim + 2)], "V")
    rect(peak, cx - 11, brim - 1, 14, 1, "O"); rect(peak, cx - 11, brim, 16, 1, "v")
    return over(im, outline(peak, "k"))


def _glass(im, cx, cy, r=8):
    """One lens of the binoculars, and in it all he sees: sky, sea and nothing else."""
    one = layer()
    ellipse(one, cx, cy, r, r, "D"); lit(one, "D", "a", "n", 2)
    ellipse(one, cx, cy, r - 2, r - 2, "n")
    for y in range(N):
        for x in range(N):
            if (x + 0.5 - cx) ** 2 + (y + 0.5 - cy) ** 2 <= (r - 2.4) ** 2:
                dot(one, x, y, "z" if y < cy - 2 else "C" if y < cy else "K" if y < cy + 2 else "L")
    rect(one, cx - 3, cy + 3, 4, 1, "x")
    rect(one, cx - 4, cy - 3, 2, 2, "w")
    return over(im, outline(one, "k"))


def _grip(im, x, y, side):
    """A hand on the outside of the binoculars, its four fingers over the rim and the back of it going into the cuff. x, y: the
    finger ends' middle; side: 1 on the right. (With the lines between the fingers right across, they were slices of bread.)"""
    one = canvas(11, 14)
    stamp(one, ("..TTttt..", ".TTttttt.", "TTttttttt", ".6666tttt", "TTttttttt", "Tttttttt6", ".6666ttt6", "TTtttttt6", ".6666ttt6", ".TTtttt66", "..tttt66."), 1, 1)
    outline(one, "k")
    if side < 0:
        one = mirrored(one)
    return over(im, one, x - (1 if side > 0 else 10), y - 6)


def _little_man(im, x, y):
    """Who goes by, on his feet on the logs with an arm up: he says goodbye. x, y: the middle of his soles."""
    who = layer()
    stamp(who, (
        "............33.",
        "..........3.333",
        "...nnnnnn.33333",
        "..nnnnnnnn.3333",
        "..n333333n..33.",
        "..3n33n333..3B.",
        "..3n33n33B.33B.",
        "..3333333B.3B..",
        "...3bb33ByyyB..",
        "....3BBB.yyy...",
        "..yyyBByyyt....",
        ".yyyyyyyyt.....",
        "33.yyyyyt......",
        "33.yyyyyt......",
        "...uuuuuu......",
    ), x - 7, y - 15)
    return over(im, outline(who, "k"))


def _small_raft(x, y):
    """Who goes by: logs, a patched sail and somebody who says goodbye. x, y: the foot of the mast."""
    im = layer()
    rect(im, x, y - 23, 2, 23, "B"); rect(im, x, y - 23, 1, 23, "t")
    outline(im, "k")
    sail = layer()
    polygon(sail, [(x - 1, y - 22), (x - 1, y - 4), (x - 13, y - 4)], "W")
    lit(sail, "W", None, "4", 2)
    rect(sail, x - 5, y - 9, 4, 4, "U")
    over(im, outline(sail, "k"))
    logs = layer()
    rect(logs, x - 14, y - 1, 30, 4, "3"); rect(logs, x - 14, y - 1, 30, 1, "t"); rect(logs, x - 14, y + 2, 30, 1, "b")
    for xx in (x - 8, x, x + 8):
        rect(logs, xx, y - 1, 2, 4, "W")
    over(im, outline(logs, "k"))
    return _little_man(im, x + 9, y)


def never_caught():
    back = sky("grey", 34)
    rect(back, 0, 0, N, 8, "s")                       # no dark band on top: it was a ceiling
    for x, y, long in ((42, 4, 10), (38, 6, 18), (36, 8, 25), (42, 10, 12), (3, 20, 5), (3, 22, 9)):
        rect(back, x, y, long, 2, "C")
    rect(back, 0, 30, N, 4, "w")
    dashes(back, ((49, 43, 8, "C"), (53, 48, 8, "C"), (56, 53, 5, "C"), (52, 40, 9, "C"), (57, 58, 4, "w")))
    front, x = layer(), 22
    raft = _small_raft(45, 31)
    foam(raft, [(30, 36), (44, 35), (56, 35), (63, 35)], 39, ("w", "x", ""))
    shirt = blob([(x - 18, 70), (x - 17, 60), (x - 8, 55), (x + 8, 55), (x + 17, 60), (x + 18, 70)], "v")
    lit(shirt, "v", "O", "V", 2)
    for side in (-1, 1):                              # the collar
        polygon(shirt, [(x + side * 2, 59), (x + side * 8, 54), (x + side * 9, 60), (x + side * 5, 63)], "O" if side < 0 else "V")
    over(front, outline(shirt, "k"))
    # long sleeves, the elbows out and the cuff close behind the fingers: a bare fist at each side of the head was an ear
    for side in (-1, 1):
        over(front, limb([(x + side * 12, 63), (x + side * 27, 61), (x + side * 27, 58), (x + side * 19, 42)], 9, OLIVE))
    neck(front, x, 54, "triguena", 11, 4)
    rect(front, x - 10, 27, 20, 12, "t")              # a strip of forehead between the cap and the glasses
    put(front, head("triguena", "", "black", "", "", brows="", ears=False), x, 52)
    rect(front, x - 10, 27, 20, 8, "t")
    # a moustache with its ends up, which is how he smiles
    stamp(front, ("nn........nn", "nnn......nnn", ".nnnnnnnnnn.", "..nnn..nnn.."), x - 6, 45)
    over(front, _officer_cap(x, 23))
    bridge = layer(); rect(bridge, x - 4, 34, 8, 6, "D"); rect(bridge, x - 4, 34, 8, 1, "a"); over(front, outline(bridge, "k"))
    _glass(front, x - 9, 37); _glass(front, x + 9, 37)
    for side in (-1, 1):
        _grip(front, x + side * 13, 42, side)
    return stamped(back, raft, front)


def _binoculars(cx, foot):
    """The same binoculars hung by their strap: the eyes above, the barrels wider below, a little of each lens at the end.
    Stood on their lenses they were two bottles, and with the lenses to us a cart on its wheels."""
    im = layer()
    hinge = layer()
    rect(hinge, cx - 5, foot - 21, 10, 10, "7"); rect(hinge, cx - 5, foot - 21, 10, 2, "9"); rect(hinge, cx - 2, foot - 25, 4, 7, "8"); rect(hinge, cx - 2, foot - 25, 4, 1, "9")
    rect(hinge, cx - 1, foot - 17, 2, 6, "8")
    over(im, outline(hinge, "n"))
    for side in (-1, 1):
        x, one = cx + side * 8, layer()
        rect(one, x - 4, foot - 28, 8, 6, "7"); rect(one, x - 4, foot - 26, 2, 4, "8"); rect(one, x - 5, foot - 29, 10, 3, "8"); rect(one, x - 5, foot - 29, 10, 1, "9")
        outline(one, "n")
        barrel = blob([(x - 8, foot - 3), (x - 8, foot - 3), (x - 7, foot - 9), (x - 6, foot - 14), (x - 6, foot - 21), (x - 4, foot - 23), (x + 4, foot - 23), (x + 6, foot - 21), (x + 6, foot - 14), (x + 7, foot - 9),
                       (x + 8, foot - 3), (x + 8, foot - 3)], "8")
        lit(barrel, "8", "9", "7", 5, 2)
        over(one, outline(barrel, "n"))
        rim = layer()
        ellipse(rim, x, foot - 2, 8.5, 3.8, "9"); ellipse(rim, x + 1, foot - 1.6, 7.6, 3.4, "8"); ellipse(rim, x, foot - 1.4, 6.4, 2.2, "n")
        over(one, outline(rim, "n"))
        over(im, one)
    return im


def _road(im, cx, top, foot, half=4, keys="yo"):
    """A light's road on the water in whole pairs (cx and top even): dashes one row high mix with the blue at 32 px, and
    turn into an olive lump."""
    for n, y in enumerate(range(top, foot, 4)):
        long = max(2, half + n) // 2 * 2
        left, right = cx - long + (2 if n % 2 else 0), cx + long
        rect(im, left, y, right - left, 2, keys[n % 2])
    return im


def never_caught_asleep():
    """His binoculars, hung up for the night at the lookout, and a small light that goes by with nobody to see it."""
    back = night(44, floor="n")
    rect(back, 0, 31, N, 12, "n")
    dark, warm = layer(), layer()
    rect(dark, 0, 3, N, 2, "7"); rect(dark, 0, 5, N, 1, "n")
    for x in (16, 45):                                # the ends of the rafters
        rect(dark, x, 3, 1, 3, "n")
    for side in (-1, 1):                              # the strap goes wide of the eyes, down to the barrels
        stroke(dark, [(22 + side, 8), (22 + side * 9, 14), (22 + side * 15, 22), (22 + side * 16, 30), (22 + side * 14, 36)], "8", 2)
    over(dark, _binoculars(22, 53))
    peg = layer(); rect(peg, 20, 4, 4, 4, "9"); over(dark, outline(peg, "n"))
    # a raft no larger than a crumb, with its lamp lit
    boat = layer()
    rect(boat, 52, 24, 2, 18, "B"); polygon(boat, [(51, 25), (51, 40), (42, 40)], "T"); polygon(boat, [(51, 32), (51, 40), (46, 40)], "W")
    rect(boat, 42, 42, 19, 2, "B"); rect(boat, 42, 42, 19, 1, "t")
    outline(boat, "n")
    lamp = layer(); rect(lamp, 56, 36, 4, 4, "y"); rect(lamp, 56, 36, 2, 2, "W"); rect(lamp, 56, 34, 4, 2, "B"); rect(lamp, 57, 33, 2, 1, "B"); rect(lamp, 56, 40, 4, 2, "B")
    over(boat, outline(lamp, "n"))
    over(warm, boat)
    _road(back, 56, 46, 58, 3)
    return stamped(back, dark, warm, asleep=True, crosses=1)


def never_caught_small(cell):
    """Through his glasses the cell's own sky and sea is seen, and nothing else."""
    stamp(cell, (
        "................W.....",
        "...............WWB..3.",
        "..............WWWBnn3.",
        "..aaD...aaD...WWWB33..",
        ".aDDDn.aDDDn.4WWWByy..",
        ".aDDDaaaDDDn.BBBBBBBB.",
        "aDnnnDDDnnnDn.bbbbbbb.",
        "Dn...nnn...nn.........",
        "Dnw..nnnw..nn.........",
        "Dn...nnn...nn.........",
        "Dn...nnn...nn.........",
        ".nnnnn.nnnnn..........",
    ), 0, 2)


LOGROS = {
    "scenes": Logro("party", scenes, scenes_asleep, "lights", scenes_small),
    "every_cay": Logro("morning", every_cay, every_cay_asleep, "day", every_cay_small),
    "ways_off": Logro("noon", ways_off, ways_off_asleep, "day", ways_off_small),
    "never_caught": Logro("grey", never_caught, never_caught_asleep, "dawn", never_caught_small),
}
