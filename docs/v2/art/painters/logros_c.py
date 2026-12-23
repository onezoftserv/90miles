"""Five of the achievement pictures: shark, driven_off, turtle, no_animal and stamp. The kit (logros_kit.py) says how one is
drawn, logros_a.py is the hand they follow."""
from logros_kit import *


def _below(im, y0, table):
    """What of a drawing is under the water from row y0 down: the same drawing in the sea's own tones."""
    for y in range(y0, im.height):
        for x in range(im.width):
            key = key_at(im, x, y)
            if key in table:
                dot(im, x, y, table[key])
    return im


# ---- shark: belly up, a gull asleep on it, and the grandfather's knife in the plank
# (Both breast fins in the air with the tail were three horns at 32 px: one fin, and the other is behind it.)

## The gull of the beach (creatures/seagull.png), at its ease: its eye shut, its head sunk between its shoulders.
SLEEPY_GULL = (
    "......wwwww.....",
    ".....wwwwwwC....",
    ".....wwwwwwC....",
    ".....wwwnnnCyyy.",
    ".....wwwwwwwyoo.",
    "....wwwwwwwwCo..",
    "..aaswwwwwwwwC..",
    ".aaassswwwwwwC..",
    "aaassssswwwwwC..",
    "naassssaawwwwC..",
    "nnnaaaaaawwwCC..",
    "..nnnwwwwwCCCC..",
)


def _knife(cx, foot, tall=11, line_key="k", slit="6"):
    """The grandfather's knife (items/cuchillo_abuelo.png): brown handle, gold guard, broad blade. It is driven into the wood at
    row `foot`: the blade stops there with no point and no line under it, and the split it made runs out to each side, in the
    shade of the wood itself: in dark brown it was blood."""
    im = layer()
    guard = foot - tall
    rect(im, cx - 3, guard, 6, tall, "w")
    rect(im, cx, guard, 3, tall, "C"); rect(im, cx + 2, guard, 1, tall, "s")
    outline(im, line_key)
    cut_at(im, foot)
    rect(im, cx - 6, foot, 12, 1, slit); rect(im, cx - 3, foot, 6, 1, line_key); rect(im, cx + 1, foot + 1, 7, 1, slit)
    handle = blob([(cx - 3, guard - 2), (cx - 3, guard - 2), (cx - 2, guard - 6), (cx - 3, guard - 10), (cx, guard - 12), (cx + 3, guard - 10), (cx + 2, guard - 6), (cx + 3, guard - 2), (cx + 3, guard - 2)], "B")
    lit(handle, "B", "3", "b", 1, 1)
    over(im, outline(handle, line_key))
    hilt = layer()
    rect(hilt, cx - 5, guard - 2, 10, 2, "y"); rect(hilt, cx, guard - 1, 5, 1, "o")
    return over(im, outline(hilt, line_key))


def _belly_up():
    """A reef shark on its back, its head to the left: its frown is a smile now, for it is upside down too."""
    im = layer()
    # the tail, and the back fin that hangs under it
    blob([(48, 30), (54, 25), (58, 16), (63, 9), (63, 9), (63, 19), (60, 28), (62, 38), (63, 50), (63, 50), (56, 43), (49, 38)], "a", im)
    blob([(20, 45), (30, 45), (38, 45), (39, 51), (43, 59), (43, 59), (31, 55)], "a", im)
    lit(im, "a", "s", "d", 2)
    body = blob([(0, 38), (4, 34), (8, 31), (10, 27), (14, 23), (20, 21), (32, 20), (42, 22), (51, 27), (56, 30), (56, 35), (50, 40), (42, 44), (32, 47), (20, 48), (10, 46), (3, 42)], "a")
    tone(body, [(-3, 26), (8, 34), (14, 36), (22, 36), (32, 35), (46, 32), (60, 31), (60, 22), (32, 14), (14, 16)], "w")
    tone(body, [(22, 34), (34, 31), (46, 28), (58, 28), (58, 33), (46, 34), (34, 38), (22, 39)], "C", "w")
    lit(body, "a", None, "d", 2)
    # the mouth hangs open: the dark of it, its teeth; the shut eye and the gills
    maw = blob([(5, 33), (10, 31), (16, 29), (21, 25), (23, 22), (23, 22), (24, 28), (20, 34), (14, 37), (8, 36)], "p")
    over(body, maw)
    for x, y in ((10, 31), (14, 30), (18, 27)):
        stamp(body, ("ww", "ww", "w."), x, y)
    for x in (30, 33, 36):
        stroke(body, [(x, 30), (x + 1, 34), (x, 38)], "d")
    stamp(body, ("nn..nn", ".nnnn.", ".nnnn.", "nn..nn"), 20, 37)
    over(im, body)
    outline(im, "k")
    # the tongue, out over the jaw and flat on it, with its fold
    tongue = blob([(12, 34), (17, 35), (17, 39), (15, 43), (11, 46), (7, 46), (6, 43), (9, 41), (11, 38)], "R")
    lit(tongue, "R", "m", "r", 1, 1)
    stroke(tongue, [(14, 37), (13, 40), (11, 42)], "r")          # one fold, from the root and only half way
    return im, outline(tongue, "k")


def shark():
    back = sky("noon", 16)
    cloud(back, 36, 2)
    dashes(back, ((3, 20, 7, "x"), (46, 52, 7, "x"), (3, 52, 8, "x"), (12, 57, 6, "M"), (24, 60, 9, "x")))
    beast, tongue = _belly_up()
    _below(beast, 42, {"a": "9", "d": "8", "k": "7", "s": "9", "w": "x", "C": "x", "n": "7"})
    dashes(beast, ((0, 42, 26, "w"), (28, 42, 21, "w"), (52, 42, 12, "w")))
    over(beast, tongue)
    fin = blob([(29, 30), (29, 21), (26, 14), (20, 8), (20, 8), (29, 9), (35, 15), (39, 30)], "a")
    lit(fin, "a", "s", "d", 2)
    over(beast, cut_at(outline(fin, "k"), 27))
    bird = layer(); stamp(bird, SLEEPY_GULL, 40, 11); outline(bird, "k")
    boards = layer()
    rect(boards, 38, 55, 28, 10, "t"); rect(boards, 38, 55, 28, 1, "T"); rect(boards, 38, 61, 28, 4, "6")
    front = outline(boards, "k")
    over(front, _knife(52, 58, 9))
    return stamped(back, beast, bird, front)


def shark_asleep():
    """The knife waits in its plank, and far off a fin goes by, still the right way up."""
    back = night(26)
    ellipse(back, 50, 11, 6, 6, "8"); ellipse(back, 49.6, 10.6, 5.4, 5.4, "9")
    for x, y, long in ((46, 28, 8), (48, 31, 6), (45, 34, 9), (49, 37, 5)):                # the moon's road
        rect(back, x, y, long, 1, "9")
    dark = layer()
    blob([(9, 33), (12, 25), (19, 19), (19, 19), (20, 27), (24, 33), (24, 33)], "n", dark)
    moonlit(dark, "9", ((-1, 0),))
    for x, y, long, key in ((3, 33, 28, "9"), (7, 35, 18, "8"), (27, 35, 9, "8")):
        rect(dark, x, y, long, 1, key)
    boards = layer()
    rect(boards, -1, 50, 66, 15, "p"); rect(boards, -1, 50, 66, 1, "b"); rect(boards, -1, 58, 66, 1, "n")
    for x, y, long in ((4, 53, 14), (22, 55, 9), (50, 53, 9), (9, 60, 16), (40, 60, 12)):
        rect(boards, x, y, long, 1, "b")
    over(dark, outline(boards, "n"))
    return stamped(back, dark, _knife(38, 55, 15, "n", "b"), asleep=True, crosses=1)


def shark_small(cell):
    stamp(cell, (
        "........aaa...........",
        ".........aaa.........a",
        "..........aaa.......aa",
        "......www.aaa......aad",
        "....wwwwwpaadwwwC.aad.",
        "...wwwwwppaadwwwwCaaa.",
        "...wwwpppwwwwwwCCaaaa.",
        "aapppppwwwwwwCCaaaaaad",
        "aaammaaananaaaaaad.aad",
        ".aammaaaanaaaaaaad..ad",
        "..mmRaaananaaaaad....d",
        "w.mmRwwwwwwwwwwwwwwww.",
        "...RR.......998.......",
        ".............88.......",
    ), 0, 1)


# ---- driven_off: the tiger shark leaves by the edge of the stamp, and the flip-flop goes after it
# (Its tail alone was a heap of fins, and its stripes gills: the fright has to have a face.)

## Half a sole's outline from the toe to the heel: how far along, how far out. The heel is broad: a narrow one was a tongue.
SOLE = ((1.0, 0.0), (0.97, 0.5), (0.76, 0.92), (0.42, 1.0), (0.05, 0.82), (-0.3, 0.74), (-0.66, 0.84), (-0.92, 0.66), (-1.0, 0.24), (-1.0, 0.0))


def _flip_flop(cx, cy, long, wide, lean, thick=3, keys="mRrwC", line_key="k"):
    """A rubber flip-flop from above: its sole `long` by `wide` px (each way from the middle), its toe pointing at `lean`
    degrees (0 is right, 90 down), its edge under it, and the strap in a V from between the toes. keys: the sole's light,
    base and edge, the strap and its shade."""
    light, base, edge, strap, low = keys
    a = math.radians(lean)

    def at(u, v, up=0.0):
        return (cx + u * long * math.cos(a) - v * wide * math.sin(a), cy + u * long * math.sin(a) + v * wide * math.cos(a) - up)
    ring = [at(u, v) for u, v in SOLE] + [at(u, -v) for u, v in SOLE[-2:0:-1]]
    im = layer()
    for down in range(thick, 0, -1):
        blob([(x, y + down) for x, y in ring], edge, im)
    blob(ring, base, im)
    lit(im, base, light, None, 1, 1)
    for down in (1, 0):
        for side in (-1, 1):
            stroke(im, [(x, y + down) for x, y in (at(0.6, 0), at(0.26, side * 0.56, 1.4), at(-0.16, side * 0.7, 0.6))], low if down else strap, 2.2)
    return outline(im, line_key)


def _tiger():
    """El Tigre (creatures/el_tigre.png), whole, making off to the right: one round eye turned back to what comes after it."""
    im = layer()
    blob([(12, 50), (8, 45), (2, 37), (2, 37), (1, 46), (4, 52), (1, 58), (2, 64), (2, 64), (9, 59), (15, 54)], "a", im)       # the tail
    blob([(31, 36), (32, 28), (30, 19), (30, 19), (37, 22), (43, 28), (47, 35)], "a", im)                                       # the back fin
    lit(im, "a", "F", "d", 2, 1)
    body = swimmer([(10, 51), (22, 46), (35, 40), (48, 36), (58, 36)], [2.6, 7.2, 10.6, 11.2, 5.6], "FaaWWE", (0.08, 0.34, 0.58, 0.8, 0.9))
    blob([(48, 25.6), (54, 26.6), (60, 31), (62, 36), (60, 41), (54, 45), (48, 46)], "a", body)
    tone(body, [(42, 43), (50, 41), (64, 40), (64, 50), (46, 51)], "W")
    tone(body, [(50, 24), (56, 26), (64, 33), (59, 32), (54, 29)], "F", "a")
    for x, y, long in ((16, 41, 7), (22, 37, 9), (28, 34, 9), (34, 31, 9)):
        inside(body, blob([(x, y), (x + 3, y - 1), (x + 3.4, y + long * 0.5), (x + 3.6, y + long), (x + 2, y + long), (x + 0.6, y + long * 0.5)], "q"))
    over(im, body)
    return outline(im, "k")


def driven_off():
    back = sky("storm", 48)
    rect(back, 0, 30, N, 18, "C")
    front = _tiger()
    fin = blob([(35, 45), (45, 45), (43, 51), (36, 56), (27, 58), (27, 58), (32, 51)], "a")
    lit(fin, "a", "F", "d", 2, 1)
    over(front, outline(fin, "k"))
    eye = layer()
    ellipse(eye, 50, 31, 5, 5, "w"); rect(eye, 46, 30, 4, 4, "n")
    over(front, outline(eye, "k"))
    stroke(front, [(46, 44), (49, 41), (52, 43), (55, 40), (58, 42), (60, 40)], "k", 1.6)
    cut_at(front, 59)
    foam(front, [(0, 60), (14, 58), (26, 58), (40, 58), (50, 56), (58, 54), (66, 52)], N - EDGE, ("w", "x", "9"))
    drop(front, 44, 15, big=True); drop(front, 53, 12, big=True); drop(front, 60, 20)
    # it comes toe first, and what it has flown through is behind it (with one arm of its strap lying flat it was a tick on a slab)
    for x, y, long in ((26, 3, 5), (28, 7, 7), (29, 11, 5)):
        rect(back, x, y, long, 1, "w")
    return stamped(back, front, _flip_flop(16, 15, 13, 6.6, 62))


def driven_off_asleep():
    """In case of a very big one, break the glass: the flip-flop waits in its box on the wall, its little hammer beside it."""
    back = night(0, sea=False, stars=False, floor="n")
    for y in range(8, 64, 14):
        rect(back, 0, y, N, 1, "7")
    for i, y in enumerate(range(-6, 64, 14)):
        for x in range(4 + (i % 2) * 6, 64, 28):
            if x < 44:
                rect(back, x, y + 1, 1, 13, "7")
    dark = layer()
    box = layer()
    rect(box, 12, 6, 32, 52, "r"); rect(box, 12, 6, 32, 1, "R"); rect(box, 12, 6, 1, 52, "R"); rect(box, 42, 7, 2, 51, "b"); rect(box, 12, 56, 32, 2, "b")
    rect(box, 16, 10, 24, 44, "7"); rect(box, 16, 10, 24, 1, "n"); rect(box, 16, 10, 1, 44, "n")
    over(dark, outline(box, "n"))
    hammer = layer()
    stroke(dark, [(44, 38), (46, 46), (50, 49), (53, 44)], "9")
    rect(hammer, 52, 22, 3, 22, "B"); rect(hammer, 54, 22, 1, 22, "b")                 # and its little hammer, on its cord
    polygon(hammer, [(47, 18), (56, 18), (60, 20), (60, 22), (56, 24), (47, 24)], "9")
    rect(hammer, 47, 18, 9, 2, "C"); rect(hammer, 47, 18, 2, 6, "C")
    over(dark, outline(hammer, "n"))
    warm = _flip_flop(28, 31, 17, 7, -90, line_key="n")
    for points in ([(17, 21), (23, 11)], [(17, 25), (19, 21.6)], [(33, 53), (39, 43)], [(37.6, 53), (39.6, 49.4)]):
        stroke(warm, points, "9", 2 if points[0][1] - points[1][1] > 5 else 1)        # the glass
    return stamped(back, dark, warm, asleep=True, crosses=1)


def driven_off_small(cell):
    stamp(cell, (
        "..RRRR................",
        ".RRRRwRR..............",
        ".rRRwwwRR....a........",
        "..rrRRwRR....aa.......",
        "....rrrr.....aaaaa....",
        "a.........aaaaawwwa...",
        "aa......aqaaqaannwaa..",
        ".aa...aaqaaqaaannwaaa.",
        ".aaaaqaqaaqaaaawwwaaaa",
        "..aaqaqaaqaaaaaaaaaaad",
        "..aaaaaaaaWWWWWnWnWnn.",
        ".aaaWWWWWWWaaaWWnWnE..",
        ".aa..EEEEEaaaEEEEE....",
        "aa........aa..........",
        "wwwwwwwwwwwwwwwwwwwwww",
        "8xx8xxw8xxw8xxwx8xxxww",
    ), 0, 0)


# ---- turtle: a nap on the Vieja, who goes at her own pace
# (On a brown shell a brown face with no features was an ape in a cap: her shell is olive, and the head lies on a pillow.)

## The shell's light, base, shade and seams; her skin's light, base and shade.
SHELL = ("O", "h", "V", "q")
HIDE = ("T", "t", "6")


def _old_turtle():
    """The Vieja (creatures/turtle.png) from the side, up to her waist in the sea: her shell, and her head on its neck."""
    im = layer()
    light, base, dark, seam = SHELL
    fin = blob([(36, 48), (45, 50), (53, 54), (59, 61), (52, 62), (44, 59), (36, 55)], HIDE[1])
    lit(fin, HIDE[1], HIDE[0], HIDE[2], 2, 2)
    neck_ = blob([(36, 47), (41, 42), (46, 35), (56, 38), (54, 46), (48, 53), (40, 55)], HIDE[1])
    lit(neck_, HIDE[1], None, HIDE[2], 3)
    for y in (0, 4, 8):
        stroke(neck_, [(45 - y * 0.6, 43 + y), (49 - y * 0.4, 46 + y * 0.8), (53 - y * 0.6, 45 + y)], HIDE[2])
    over(im, outline(neck_, "k"))
    shell = blob([(-6, 60), (-5, 46), (2, 38), (12, 34), (23, 33), (34, 36), (42, 42), (47, 51), (49, 56), (46, 60), (46, 60)], base)
    lit(shell, base, light, dark, 2, 2)
    # her plates: a whole one in the middle, and the lines that run from it to the next
    plate = [(14, 38), (28, 38), (33, 43), (30, 49), (13, 50), (9, 44)]
    polygon(shell, plate, light); polygon(shell, [(x * 0.82 + 3.9, y * 0.8 + 9.1) for x, y in plate], base)
    for (x0, y0), (x1, y1) in zip(plate, plate[1:] + plate[:1]):
        line(shell, x0, y0, x1, y1, seam)
    for points in ([(14, 38), (11, 31)], [(28, 38), (31, 31)], [(33, 43), (44, 42)], [(9, 44), (-6, 45)]):
        stroke(shell, points, seam)
    rim = blob([(-6, 62), (-6, 50), (8, 50.6), (22, 50.4), (34, 49.6), (43, 49), (47, 49), (51, 57), (47, 62)], light)
    lit(rim, light, None, base, 1)
    for x in range(1, 48, 8):
        rect(rim, x, 50, 1, 12, dark)
    inside(shell, rim)
    over(im, outline(shell, "k"))
    head_ = blob([(43, 38), (44, 31), (50, 27), (57, 28), (62, 33), (64, 38), (62, 42), (55, 45), (47, 44)], HIDE[1])
    lit(head_, HIDE[1], HIDE[0], HIDE[2], 2, 2)
    for x, y, long in ((48, 29, 3), (53, 28, 2), (46, 33, 2)):        # the scales of her crown
        rect(head_, x, y, long, 2, HIDE[2])
    over(im, outline(head_, "k"))
    stroke(im, [(49, 39), (51, 41), (56, 41.5), (60, 40)], "b")
    stamp(im, (".333333.", "nnnnnnnn", "nnnnnnnn", "..wwnnn.", "..wwnnn.", "...666.."), 50, 31)
    over(im, outline(fin, "k"))
    return im


def _pillow(x, y, wide=20, tall=11, keys="wCl", line_key="k", lean=0):
    """A pillow lying down: plump in the middle, its four corners out, and the stripes of its ticking, that bow with it. x, y:
    its top left. keys: the linen, its shade and the stripe. lean: how far its far edge is to the right of the near one."""
    white, shade, stripe = keys
    ring = ((0, 0.1), (0, 0.1), (0.14, 0.13), (0.5, -0.04), (0.86, 0.13), (1, 0.1), (1, 0.1), (0.95, 0.5), (1, 0.94), (1, 0.94), (0.86, 0.9), (0.5, 1.04), (0.14, 0.9), (0, 0.94),
            (0, 0.94), (0.05, 0.5))

    def at(u, v):
        return (x + u * wide + lean * (1 - v), y + v * tall)
    im = blob([at(u, v) for u, v in ring], white)
    lit(im, white, None, shade, 2)
    if tall > 12:
        tone(im, [at(0.8, 0.2), at(1.2, 0), at(1.2, 1.2), at(0.2, 1.2), at(0.3, 0.88), at(0.7, 0.8)], shade)
    for u in (0.2, 0.4, 0.6, 0.8):
        stroke(im, [at(u, 0.14), at(u + (u - 0.5) * 0.16, 0.5), at(u, 0.88)], stripe)
    return outline(im, line_key)


## A white canvas shoe with a red sole, its toe up in the air, and the same flat on the ground.
SHOE_UP = ("....www..", "...wwwwR.", "...wwwwR.", "...wwwwR.", "...swwwR.", "..swwwwR.", "..wwwwwR.", "..swwwwR.", ".wwwwwwR.", ".wwwwwwR.", ".wwwwwwR.", ".CwwwwCR.", "..CCCCR..")
SHOE_FLAT = (".www.....", "wwwwss...", "wwwwwwww.", "CwwwwwwwC", "RRRRRRRRR")


def _shoe(im, rows, x, y, line_key="k"):
    one = layer()
    stamp(one, rows, x, y)
    return over(im, outline(one, line_key))


def _napper():
    """Somebody on their back on it: the head on a pillow and the cap pulled down over the eyes, a hand on the belly, one leg
    over the other and the shoes on. (The shirt was a yellow lump and the face three smears: now the shirt has its shoulder,
    its sleeve and its stripes, and of the face there is a nose and a smile.)"""
    im = layer()
    skin, jeans = SKINS["clara"], ("l", "U", "i")
    over(im, _pillow(0, 25, 21))
    _shoe(im, SHOE_FLAT, 37, 33)
    over(im, limb([(36, 30), (41, 18), (41, 31)], 6, ("U", "i", "i")))             # the leg that stands
    skull = blob([(4, 24), (4, 16), (10, 13), (18, 14), (22, 18), (23, 23), (19, 28), (10, 29)], skin[1])
    lit(skull, skin[1], None, skin[2], 2, 1)
    tone(skull, [(1, 31), (1, 12), (8, 12), (9, 20), (9, 25), (11, 31)], "B")
    tone(skull, [(1, 31), (3, 26), (7, 25), (11, 28), (11, 31)], "b")
    rect(skull, 8, 21, 3, 4, skin[1]); rect(skull, 9, 22, 1, 2, skin[3]); rect(skull, 7, 21, 1, 4, "b")      # an ear
    rect(skull, 14, 25, 4, 1, "b"); rect(skull, 13, 24, 1, 1, "b"); rect(skull, 18, 23, 1, 2, "b")            # smiling
    over(im, outline(skull, "k"))
    # the shirt, from the neck to the belt, its sleeve parted by its own shade and no more
    shirt = blob([(19, 33), (19, 28), (22, 23), (29, 21), (36, 23), (39, 29), (37, 35), (28, 36)], "e")
    lit(shirt, "e", "G", "v", 2, 2)
    stroke(shirt, [(29, 23), (30, 28), (27, 32)], "v")
    over(im, outline(shirt, "k"))
    over(im, limb([(36, 30), (39, 14), (42, 11), (48, 13)], 7, jeans))            # the leg over it, its foot in the air
    _shoe(im, SHOE_UP, 47, 4)
    over(im, stroke(layer(), [(23, 28), (24, 32)], "e", 5))
    fore = limb([(25, 32), (29, 32.5), (33, 29)], 4.4, "clara", "")               # his forearm, and the hand on the belly
    stamp(fore, (".TTT.", "TTTTT", "TT222", "TTTT.", "222.."), 31, 25)
    outline(fore, "k")
    for y in range(28, 36):                           # it comes out of the sleeve
        for x in range(20, 25):
            if fore.alpha(x, y):
                fore.set(x, y, (0, 0, 0, 0))
    over(im, fore)
    # the cap: its crown over the brow and the peak down over the eyes
    crown = blob([(4, 17), (4, 11), (7, 7), (13, 5), (19, 7), (22, 12), (22, 17), (13, 18)], "R")
    lit(crown, "R", "m", "r", 2, 2); stroke(crown, [(14, 5), (16, 10), (16, 15)], "r")
    over(im, outline(crown, "k"))
    peak = blob([(7, 15), (15, 14), (23, 16), (27, 20), (26, 22), (18, 21), (9, 21), (5, 19)], "R")
    lit(peak, "R", "m", "r", 2, 1)
    over(im, outline(peak, "k"))
    return im


def turtle():
    back = sky("afternoon", 40)
    dashes(back, ((52, 48, 7, "M"), (46, 45, 5, "M")))
    front = _old_turtle()
    cut_at(front, 58)
    dashes(front, ((-1, 56, 14, "x"), (16, 56, 13, "x"), (4, 58, 20, "x"), (32, 58, 9, "x"), (55, 58, 9, "x"), (60, 52, 4, "x"), (24, 60, 12, "x"), (48, 60, 9, "x")))
    over(front, _napper())
    return stamped(back, front)


def turtle_asleep():
    """A place kept: a pillow on a big round back or a big round rock out at sea, and it leaves a wake. (A cap alone on it was
    somebody drowned, and the marks of flippers under it their ribs; as dark as the sky it was a hole.)"""
    back = night(30, floor="n")
    rect(back, 0, 0, N, 30, "n"); rect(back, 0, 30, N, 1, "7")
    dark = layer()
    ellipse(dark, 34, 53, 26, 23, "7")
    lit(dark, "7", "9", None, 1, 1)
    tone(dark, [(10, 50), (14, 40), (22, 34), (26, 34), (19, 42), (16, 52)], "8", "7")
    for x, y, wide in ((24, 44, 4), (30, 50, 4), (44, 40, 4), (38, 46, 4)):         # what grows on it
        rect(dark, x, y, wide, 2, "n"); rect(dark, x, y, 2, 2, "8")
    cut_at(dark, 54); outline(dark, "n"); cut_at(dark, 54)
    # the wake: two roads of foam that open behind it, to the left
    for x0, y0, x1, y1, key in ((12, 52, -2, 46, "8"), (22, 55, -2, 60, "9"), (34, 57, 12, 62, "8")):
        stroke(back, [(x0, y0), ((x0 + x1) / 2, (y0 + y1) / 2 + 0.6), (x1, y1)], key, 1.6)
    foam(dark, [(8, 53), (26, 54), (42, 54), (52, 51), (60, 48), (64, 49)], 55, ("9", "8", "7"))
    return stamped(back, dark, _pillow(18, 16, 26, 15, "WZU", "n", 5), asleep=True, crosses=1)


def turtle_small(cell):
    stamp(cell, (
        ".............UUU.ww...",
        "..RRR.......UUUUUww...",
        ".RRRRR......UU.UUwr...",
        ".rrrrrrr...UU.........",
        ".BTTTT.yyyyUU...ttt...",
        "wBTbTT.yyyyU...tttttt.",
        "wwwwwwwoooo....tnntttt",
        ".CCCOOOOOOOOO..ttttttt",
        "..OOhhhhhhhhOOt6tbbbb.",
        ".OhhVhhhVhhhVhh66666..",
        "OhhhVhhhVhhhVhhV66....",
        "OOOOOOOOOOOOOOOOttt...",
        "xhxhhxhhxhhxhh6ttttt.x",
        ".xxxx.xxxxx.xx..66tt..",
    ), 0, 1)


# ---- no_animal: a fly at its ease on somebody's nose, and somebody who lets it be
# (Seen from in front, the fly between the eyes was a moustache, and its wings spectacles: it sits against the sky.)

def _fly(x, foot, line_key="k", glass=("w", "C", "z")):
    """The fly from the side, as large as a guest, its face to the left: a red eye with its lid half down, two wings laid
    back, thin legs. x is under its chest."""
    im = layer()
    belly = blob([(x, foot - 9), (x + 5, foot - 11), (x + 10, foot - 9), (x + 12, foot - 5), (x + 8, foot - 2), (x + 2, foot - 3)], "i")
    lit(belly, "i", "U", "n", 2, 1)
    for dx in (5, 8):
        stroke(belly, [(x + dx, foot - 11), (x + dx + 1, foot - 6), (x + dx, foot - 2)], "n")
    over(im, outline(belly, line_key))
    for dx, y0, end in ((-4, 4, (-7, 1)), (-1, 4, (-2, 1)), (3, 4, (3, 1)), (6, 3, (9, 1))):
        stroke(im, [(x + dx, foot - y0), ((2 * x + dx + end[0]) / 2 + (1 if dx > 0 else -1), foot - 2), (x + end[0], foot + end[1] - 1)], line_key)
    light, base, dark = glass
    for points in ([(x - 1, foot - 11), (x, foot - 19), (x + 6, foot - 24), (x + 10, foot - 21), (x + 8, foot - 14), (x + 3, foot - 9)],
                   [(x, foot - 10), (x + 5, foot - 17), (x + 13, foot - 19), (x + 15, foot - 14), (x + 11, foot - 9), (x + 4, foot - 7)]):
        wing = blob(points, base)
        lit(wing, base, light, dark, 1, 2)
        over(im, outline(wing, line_key))
    chest = layer(); ellipse(chest, x - 1, foot - 7, 5, 4.6, "i"); lit(chest, "i", "U", "n", 2, 2)
    over(im, outline(chest, line_key))
    eye = layer(); ellipse(eye, x - 6.5, foot - 8.5, 4.6, 4.6, "R")
    lit(eye, "R", None, "r", 1)
    rect(eye, x - 10, foot - 8, 2, 2, "m")
    for y in range(foot - 14, foot - 9):
        for xx in range(N):
            if eye.alpha(xx, y):
                dot(eye, xx, y, "U" if y < foot - 11 and xx < x - 6 else "i" if y < foot - 10 else "n")
    return over(im, outline(eye, line_key))


def _swatter(cx, top, low, end, wide=28, keys="to3", line_key="k"):
    """A fly swatter from in front, on its own layer: its paddle from row `top` to row `low`, and its handle from there to row
    `end`, below it or above it (then it hangs, from a hole in its end). The holes are whole pairs, so that they are holes at
    32 px too, and what is behind it shows through them. keys: light, base, shade."""
    light, base, dark = keys
    im, half = layer(), wide / 2
    near, far, way = (low, top, 1) if end > low else (top, low, -1)       # the paddle's row by the handle, and the other one
    blob([(cx - half + 1, far), (cx, far - 0.6 * way), (cx + half - 1, far), (cx + half + 0.6, (top + low) / 2), (cx + half - 2, near - way), (cx + 6, near + way),
          (cx + 2, near + 6 * way), (cx + 2, near + 6 * way), (cx - 2, near + 6 * way), (cx - 2, near + 6 * way), (cx - 6, near + way),
          (cx - half + 2, near - way), (cx - half - 0.6, (top + low) / 2)], base, im)
    rect(im, cx - 2, min(near, end), 4, abs(end - near), base)
    if way < 0:
        ellipse(im, cx, end, 4, 4, base)
    lit(im, base, light, dark, 2, 1)
    outline(im, line_key)
    left = cx - round(half) + 4
    holes = [(x, y) for y in range(top + 4 + top % 2, low - 2, 4) for x in range(left + left % 2, cx + round(half) - 4, 4)]
    for x, y in holes:
        for xx in (0, 1):
            for yy in (0, 1):
                im.set(x + xx, y + yy, (0, 0, 0, 0))
    return im


def _moon_window(im, x, y, wide, tall, slant=0.25, bar=2):
    """The light of a window that is not in the picture, fallen on a wall at night: four panes, leaning. It says where the light
    comes from, which a round patch of it does not (that was a moon, a plate, a tombstone)."""
    for yy in range(max(0, y), min(im.height, y + tall)):
        for xx in range(im.width):
            across = xx - x - math.floor((yy - y) * slant)
            if 0 <= across < wide and abs(across + 0.5 - wide / 2) >= bar / 2 and abs(yy - y + 0.5 - tall / 2) >= bar / 2:
                key = key_at(im, xx, yy)
                if key in UP:
                    dot(im, xx, yy, UP[key])
    return im


def no_animal():
    """The swatter serves for something: who should be under it has sat down on top, with a coffee, and she looks up at it and
    lets it be. (With a small head in the corner, who spares it was lost.)"""
    back = sky("leaf", 64)
    front = layer()
    shirt = blob([(-6, 70), (-4, 60), (4, 56), (28, 56), (35, 60), (38, 70)], "m")
    lit(shirt, "m", "1", "P", 2)
    over(front, outline(shirt, "k"))
    neck(front, 16, 56, "canela", 10, 3)
    put(front, recoloured(head("canela", "bun", "black", "up", "smile", turn=2, brows="up"), {"t": "3"}), 16, 54)
    over(front, _swatter(43, 26, 42, 64, 24))
    over(front, arm([(30, 64), (37, 67), (43, 63)], "canela", "fist", size="big", sleeve=("1", "m", "P"), cuff=1))
    cup = layer(); stamp(cup, ("wwwwww..", "wbbbbwww", "wwwwCw.w", "wwwwCwww", ".wwwC..."), 28, 20)
    over(front, outline(cup, "k"))
    return stamped(back, front, _fly(47, 25))


def no_animal_asleep():
    """The swatter hangs from its nail with nothing to do, and who should fear it goes for a walk on the wall beside it."""
    back = night(0, sea=False, stars=False, floor="n")
    for y in range(12, N, 12):                        # a wall of boards
        rect(back, 0, y, N, 1, "7")
    _moon_window(back, 25, -12, 34, 51, 0.2)
    warm = _swatter(20, 34, 56, 11, 28)
    rect(warm, 19, 8, 3, 3, "s"); rect(warm, 19, 8, 2, 2, "C"); rect(warm, 19, 11, 3, 1, "b")      # the nail (white in a dark ring it was an eye)
    return stamped(back, recoloured(warm, {"k": "n"}), _fly(46, 32, "n", ("w", "C", "9")), asleep=True, crosses=2)


def no_animal_small(cell):
    stamp(cell, (
        ".............www......",
        "............wwCCww....",
        "............wCCwwwww..",
        ".......iii.iiwCCCCCw..",
        "......RRRRiiUiCCCCz...",
        ".www..RmRRnniiiCznn...",
        ".wCww.rRRrnniinnnnn...",
        ".wCww..rr.n.n.n.n.....",
        ".ttoooooooooooooooo...",
        ".tooo.oo.oo.oo.oooo3..",
        ".tooooooooooooooooo3..",
        ".tooo.oo.oo.oo.oooo3..",
        "..oooooooooooooooo3...",
        "...3oooooooooooo33....",
        "......3ooooo33........",
        "........to3...........",
    ), 0, 0)


# ---- stamp: the fist that stamps, and the mark it has left

def _seal(cx, cy, foot, wood="3Bbp", ink=("P", "p"), line_key="k", grain="b"):
    """A rubber stamp of dark turned wood: a knob as flat as a door's (its middle in row cy), a ring, a short neck, the bell and
    the rubber under it, wet with ink. (Of a pale wood, a round knob on a long straight neck was something to laugh at.)"""
    light, base, dark, low = wood
    im = layer()
    polygon(im, [(cx - 4, cy), (cx + 5, cy), (cx + 6, foot - 6), (cx - 5, foot - 6)], base)
    blob([(cx - 5, foot - 13), (cx + 5, foot - 13), (cx + 7, foot - 9), (cx + 12, foot - 7), (cx + 13, foot - 3), (cx + 13, foot - 3), (cx - 13, foot - 3), (cx - 13, foot - 3), (cx - 12, foot - 7), (cx - 7, foot - 9)], base, im)
    blob([(cx - 10, cy), (cx - 8, cy - 4), (cx, cy - 5), (cx + 8, cy - 4), (cx + 10, cy), (cx + 7, cy + 3), (cx - 7, cy + 3)], base, im)
    lit(im, base, light, dark, 2, 1)
    rect(im, cx - 6, cy + 3, 13, 1, low); rect(im, cx - 5, foot - 13, 11, 1, low)
    stroke(im, [(cx - 6, cy), (cx, cy - 1.6), (cx + 6, cy)], grain); stroke(im, [(cx - 9, foot - 6), (cx, foot - 9), (cx + 9, foot - 6)], grain)
    rect(im, cx - 13, foot - 5, 26, 2, low)
    rect(im, cx - 12, foot - 3, 24, 2, ink[0]); rect(im, cx - 12, foot - 1, 24, 1, ink[1])
    return outline(im, line_key)


def _mark(cx, cy, key="P"):
    """The mark: a ring, and in it a boat under sail on its wave. (A sun with its rays over two waves was a cross face.)"""
    im = layer()
    for y in range(N):
        for x in range(N):
            if 0.83 < math.hypot((x + 0.5 - cx) / 13, (y + 0.5 - cy) / 12) <= 1:
                dot(im, x, y, key)
    polygon(im, [(cx + 1, cy - 8), (cx + 1, cy + 2), (cx - 7, cy + 2)], key)
    polygon(im, [(cx + 2, cy - 5), (cx + 7, cy + 2), (cx + 2, cy + 2)], key)
    rect(im, cx - 8, cy + 3, 16, 2, key)
    rect(im, cx - 5, cy + 6, 4, 2, key); rect(im, cx + 1, cy + 6, 4, 2, key)
    return im


## The place for the mark, a quarter of its ring in dashes (x, y, wide, tall from the middle), each a whole pair or two.
PLACE = ((1, -12, 4, 2), (7, -10, 2, 2), (9, -8, 2, 2), (11, -2, 2, 2))


def _place(im, cx, cy, key="C"):
    for x, y, wide, tall in PLACE:
        for left in (cx + x, cx - x - wide):
            for top in (cy + y, cy - y - tall):
                rect(im, left, top, wide, tall, key)
    return im


def _form(im, keys, line_key):
    """The paper on the desk, with the line for whoever signs."""
    sheet = layer()
    polygon(sheet, [(4, 33), (57, 33), (64, 66), (-3, 66)], keys[0])
    lit(sheet, keys[0], None, keys[1], 2)
    rect(sheet, 34, 58, 24, 1, keys[2])
    return over(im, outline(sheet, line_key))


def _window(im, x, y, wide, tall, keys="zLKwBlU4", line_key="n"):
    """The office's window, its two shutters open: what the paper is for, out there. keys: the sky, the sea and its edge, the
    boat's sail and hull, a shutter and its slats, the sill."""
    air, sea, far, sail, hull, wood, slat, sill = keys
    one = layer()
    rect(one, x, y, wide, tall, air); rect(one, x, y + tall - 6, wide, 6, sea); rect(one, x, y + tall - 6, wide, 1, far)
    polygon(one, [(x + 9, y + 3), (x + 9, y + tall - 5), (x + 3, y + tall - 5)], sail)
    polygon(one, [(x + 10, y + 6), (x + 13, y + tall - 5), (x + 10, y + tall - 5)], sail)
    rect(one, x + 2, y + tall - 5, 12, 2, hull)
    outline(one, line_key)
    for side in (x - 7, x + wide + 1):
        leaf = layer()
        rect(leaf, side, y - 1, 6, tall + 2, wood)
        for yy in range(y + 1, y + tall, 3):
            rect(leaf, side + 1, yy, 4, 1, slat)
        over(one, outline(leaf, line_key))
    rect(one, x - 8, y + tall + 1, wide + 16, 2, sill); rect(one, x - 8, y + tall + 3, wide + 16, 1, line_key)
    return over(im, one)


def stamp_won():
    """(A hand laid over the knob from above, its fingers hanging, was a paw; the fist has all of the knob in it, and nothing
    comes out on top.)"""
    back = _window(sky("office", 33), 9, 7, 16, 18)
    sheet = _form(layer(), "wCs", "k")
    stroke(sheet, [(35, 56), (41, 52), (44, 54), (40, 56), (46, 56), (49, 53), (51, 56), (58, 54)], "i")
    front = _mark(17, 48)
    over(front, _seal(44, 24, 51))
    skin = SKINS["triguena"]
    whole = layer()
    polygon(whole, [(46, 14), (62, 4), (68, 17), (52, 27)], skin[1])
    lit(whole, skin[1], skin[0], skin[2], 2)
    over(whole, hand("side", "triguena", size="huge", line_key=""), 32, 11)
    over(front, outline(whole, "k"))
    for points, keys in (([(54, 9), (57, 6), (66, 0), (72, 17), (63, 23), (60, 23)], "wwC"), ([(58, 4), (70, -5), (76, 16), (65, 24)], "lUi")):
        cloth = layer(); polygon(cloth, points, keys[1])
        lit(cloth, keys[1], keys[0], keys[2], 3)
        over(front, outline(cloth, "k"))
    return stamped(back, cut_at(sheet, N - EDGE), front)


def stamp_asleep():
    """The stamp stands beside the place where it is wanted, there is no hand in the office, and the boat waits in the window."""
    back = night(0, sea=False, stars=False, floor="n")
    _window(back, 9, 7, 16, 18, "789nn7n8")
    ellipse(back, 21, 10, 2, 2, "C")
    rect(back, 0, 33, N, 1, "7")
    sheet = cut_at(_form(layer(), "7n9", "9"), N - EDGE)
    _place(sheet, 17, 48)
    return stamped(back, sheet, _seal(45, 29, 51, "tBbp", line_key="n"), asleep=True, crosses=1)


def stamp_small(cell):
    stamp(cell, (
        "wwwwwwwwwwwC..........",
        "wwwPPPPPwwwC..........",
        "wwPwwwwwPwwC.3BBBBBb..",
        "wPwwwPwwwPwC3BBBBBBBb.",
        "wPwwPPPwwPwC.pBBBBBp..",
        "wPwPPPPwwPwC...3Bb....",
        "wPwPPPPPwPwC..3BBBb...",
        "wPwwwwwwwPwC.3BBBBBb..",
        "wPwPPPPPwPwC3BBBBBBBb.",
        "wwPwwwwwPwwCbbbbbbbbb.",
        "wwwPPPPPwwwCPPPPPPPPP.",
        "wwwwwwwwwwwC.ppppppp..",
        "CCCCCCCCCCCC..........",
    ), 0, 2)


LOGROS = {
    "shark": Logro("noon", shark, shark_asleep, "day", shark_small),
    "driven_off": Logro("storm", driven_off, driven_off_asleep, "dawn", driven_off_small),
    "turtle": Logro("afternoon", turtle, turtle_asleep, "lagoon", turtle_small),
    "no_animal": Logro("leaf", no_animal, no_animal_asleep, "leaf", no_animal_small),
    "stamp": Logro("office", stamp_won, stamp_asleep, "office", stamp_small),
}
