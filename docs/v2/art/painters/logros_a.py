"""Six of the achievement pictures: dolphins, caught, almendron, every_oficio, first_run and favours. They set the hand
of the 27; the kit (logros_kit.py) says how one is drawn."""
from logros_kit import *


# ---- dolphins: a lift from a dolphin, thumb out, sat in an inner tube

def _dolphin():
    """The game's own dolphin (creatures/dolphin_pod.png) in its leap, its beak open for a rope."""
    im = layer()
    # the tail's two flukes and the fin first, the body over their roots
    blob([(14, 18), (9, 12), (3, 12), (3, 12), (8, 19), (7, 26), (7, 26), (14, 24), (19, 19)], "8", im)
    blob([(26, 9), (27, 5), (23, 0), (23, 0), (32, 1), (39, 9)], "8", im)
    lit(im, "8", "9", "7", 2)
    body = swimmer([(13, 20), (22, 13), (33, 10.5), (43, 13), (50, 19)], [2.2, 4.8, 7.4, 7.6, 6.4], "9887wwC", (0.12, 0.3, 0.42, 0.52, 0.74, 0.9))
    over(im, body)
    # the throat, the lower half of the beak and the dark between the two
    blob([(40, 20), (47, 23), (52, 28), (58, 31), (60, 33), (57, 34), (50, 33), (44, 29), (38, 24)], "w", im)
    tone(im, [(38, 25), (46, 29), (52, 32), (61, 33), (57, 37), (42, 34)], "C", "w")
    # the head and the upper half
    blob([(44, 12), (50, 11), (56, 16), (58, 20), (63, 24), (62, 27), (56, 26), (50, 25), (45, 22)], "8", im)
    tone(im, [(44, 6), (51, 11), (57, 17), (62, 23), (57, 21), (50, 15), (43, 10)], "9")
    tone(im, [(40, 21), (46, 22), (52, 24), (62, 26), (62, 28), (50, 28), (42, 26)], "w", "8")
    outline(im, "k")
    for x in range(47, 60):                           # the dark between the two halves
        for y in range(23, 31):
            if not im.alpha(x, y) and im.alpha(x, y - 1) and im.alpha(x, y + 1):
                dot(im, x, y, "k")
    stroke(im, [(48, 27), (53, 28), (57, 30), (60, 31)], "k")
    rect(im, 50, 18, 3, 3, "k"); dot(im, 52, 18, "w")
    # the flipper on this side, laid back as it leaps
    fin = blob([(36, 18), (42, 19), (40, 24), (33, 28), (33, 28), (34, 24)], "7")
    tone(fin, [(36, 18), (40, 18), (37, 24), (33, 27)], "8")
    over(im, outline(fin, "k"))
    return im


def _tube(cx, cy, keys="Ddnas", line_key="k", half=(17, 8.5), hole=(8, 2.8)):
    """A lorry's inner tube seen from a little above: the far half, and the near half to lay over who sits in it. keys: its
    rubber, the light and the shade on it, its long shine, the valve."""
    base, light, dark, shine, valve = keys
    far, near = layer(), layer()
    for y in range(N):
        for x in range(N):
            big = ((x + .5 - cx) / half[0]) ** 2 + ((y + .5 - cy) / half[1]) ** 2
            small = ((x + .5 - cx) / hole[0]) ** 2 + ((y + .5 - cy + 1.5) / hole[1]) ** 2
            if big <= 1 and small > 1:
                dot(far if y < cy - 1.5 else near, x, y, base)
    whole = over(far.copy(), near)
    lit(whole, base, light, dark, 2)
    for im in (far, near):
        inside(im, whole)
    wide = half[0] / 17
    stroke(near, [(cx - 14 * wide, cy + 1), (cx - 11 * wide, cy + half[1] * 0.42), (cx - 7 * wide, cy + half[1] * 0.6)], shine, 1)
    rect(near, cx + 7, round(cy) + 3, 2, 2, valve)
    ring = outline(whole.copy(), line_key)
    for y in range(N):
        for x in range(N):
            if key_at(ring, x, y) == line_key and not whole.alpha(x, y):
                dot(far if y < cy - 1.5 else near, x, y, line_key)
    return far, near


## The rope of the dolphins: yellow nylon. A cream one from a hand to a mouth was a long thin arm.
NYLON = ("y", "o")


def dolphins():
    """(Her two arms came out of the rubber, and were nobody's: now each comes out of her sleeve, over the tube.)"""
    back = sky("turquoise", 44)
    cloud(back, 46, 37)
    dashes(back, ((52, 49, 6, "x"), (46, 52, 9, "x"), (47, 56, 12, "x"), (56, 59, 5, "x"), (44, 47, 5, "M")))
    # the wake: she is going somewhere
    foam(back, [(0, 57), (8, 58), (24, 60), (38, 56), (44, 57), (52, 61)], 64, ("w", "x", ""))
    far, near = _tube(21, 53.5, half=(19.5, 9.5), hole=(11, 3.4))
    one = layer()
    over(one, far)
    shirt = blob([(10, 51), (14, 46), (28, 46), (32, 51), (28, 57), (14, 57)], "e")
    lit(shirt, "e", "G", "v", 2)
    over(one, outline(shirt, "k"))
    over(one, near)
    # one arm out over the edge of the picture with its thumb up, the other to the rope, each from its own sleeve
    fish = _dolphin()
    whole = fish.copy()
    rope(fish, [(41, 43), (45, 43.5), (50, 40), (52, 34), (52, 26)], NYLON, "b", 2.4)
    for y in range(28):                               # it goes in under the upper half of the beak
        for x in range(44, N):
            fish.set(x, y, whole.get(x, y))
    sleeve = ("G", "e", "v")
    over(one, arm([(14, 48), (7, 51), (5, 45)], "triguena", "thumb", sleeve=sleeve, cuff=1))
    over(one, arm([(28, 48), (35, 51), (39, 46)], "triguena", "fist", sleeve=sleeve, cuff=1))
    for x, y in ((14, 48), (28, 48)):                 # no line between a sleeve and its shoulder
        for yy in range(y - 3, y + 5):
            for xx in range(x - 4, x + 5):
                if key_at(one, xx, yy) == "k" and all(key_at(one, xx + d, yy) in "eGvk" for d in (-1, 1)) and all(key_at(one, xx, yy + d) in "eGvk" for d in (-1, 1)):
                    dot(one, xx, yy, "e")
    put(one, head("triguena", "rolos", "brown", "laugh", "grin", size="mid", brows=""), 20, 46)
    return stamped(back, layer_at(fish, -2, 0), one)


def layer_at(im, x, y):
    """A layer moved by x, y."""
    return over(layer(), im, x, y)


def dolphins_asleep():
    """The tube, dry, lying on the jetty and tied to its post, and a lamp left on: it waits for whoever will pull it. (Stood on
    its edge, black with a pale hole, and the rope like an arm on it, it was a record player.)"""
    back = night(26, floor="7")
    rect(back, 0, 0, N, 18, "n"); rect(back, 0, 18, N, 8, "n")
    for y in range(29, 38, 3):
        for x in range((y * 5) % 7 - 4, N, 11):
            rect(back, x, y, 4 + int(noise(x, y, 4) * 5), 1, "8" if noise(x, y) > 0.55 else "n")
    dark = layer()
    # the jetty from a little above: its boards away from us, and its edge
    rect(dark, 0, 37, N, 27, "8"); rect(dark, 0, 37, N, 1, "9"); rect(dark, 0, 58, N, 1, "9"); rect(dark, 0, 59, N, 5, "n")
    for x in range(-24, 90, 11):
        line(dark, 32 + round((x - 32) * 0.62), 38, x, 57, "7")
    halo(back, 51, 15, 13)
    post = layer()
    rect(post, 46, 21, 10, 33, "7"); rect(post, 46, 21, 3, 33, "9"); rect(post, 53, 22, 3, 32, "i"); rect(post, 45, 19, 12, 3, "9")
    # the shade of the tube, and the tube
    ellipse(dark, 24, 51, 20, 8, "7")
    over(dark, outline(post, "n"))
    far, near = _tube(22, 45, "n7n97", "n", (20, 10.5), (9, 3.8))
    for y in range(N):                                # the light along its far edge
        for x in range(N):
            if far.alpha(x, y) and not far.alpha(x, y - 2) and key_at(far, x, y) in "n7" and 6 < x < 38 and far.alpha(x, y - 1):
                dot(far, x, y, "9")
    over(dark, far); over(dark, near)
    stroke(dark, [(29, 53), (35, 51), (39, 47)], "7", 1)
    ellipse(dark, 22, 43.5, 8.4, 3.2, "7")            # the boards through its hole
    ellipse(dark, 23, 44.4, 7.4, 2.3, "8")
    warm = layer()
    line_of = ("W", "t")
    for y in (40.5, 45):                              # twice round the rubber, out of its hole and over it
        rope(warm, [(29, y + 1), (35, y - 1), (41, y + 2)], line_of, "n", 2.4)
    rope(warm, [(40, 43), (43, 45), (46, 42), (48, 36)], line_of, "n", 2.4)
    for y in (32, 35):
        rope(warm, [(45, y), (51, y + 1), (57, y)], line_of, "n", 2.4)
    rope(warm, [(52, 37), (54, 43), (52, 49)], line_of, "n", 2.4)
    lamp = layer()
    stamp(lamp, ("...aaa...", "..a...a..", "..sssss..", ".saaaaas.", ".aTyyyTa.", ".ayyWyya.", ".ayWWWya.", ".ayyWyya.", ".aTyyyTa.", ".sssssaa.", "saaaaaaad"), 47, 8)
    over(warm, outline(lamp, "n"))
    return stamped(back, dark, warm, asleep=True, crosses=1)


def dolphins_small(cell):
    stamp(cell, (
        "...........88.........",
        "..........9988........",
        "........99988888......",
        ".8....999888888888....",
        ".888.988877wwww7k88...",
        "..888877wwwwCC.77888..",
        "..8.8wwwCC.....7.wwy..",
        "..8............7..y...",
        "..................o...",
        "...DDDDDD........y....",
        "..Da7777DD......o.....",
        "..DDaaaDDnyoyoyo......",
        "..nDDDDnn.xx......x...",
        "x..nnnn..x.....xx.....",
    ), 0, 1)


# ---- caught: a ride on the guard's launch, vest and all

## The keepsake's owner, side on: black hood, red bill and legs, the wing shut along its back.
GULL = (
    "...........nnnn.....",
    "..........nnnnnn....",
    ".........nnnnwwnRR..",
    ".........nnnnwnnRRR.",
    ".........nnnnnnn.rr.",
    ".........wnnnnw.....",
    ".....aaawwwwwww.....",
    "...saaaaawwwwwww....",
    "nnaaaaaaaaawwwww....",
    ".nnnaaaaaaawwwwC....",
    "...nnnaaawwwwwC.....",
    ".......wwwwwCC......",
    ".........r..r.......",
    "........rr.rr.......",
)


def _feather(root, tip, wide, line_key="k", keys="wCsD", quill="4", bend=1.6, nicks=((0.45, 1), (0.62, -1))):
    """Galleguito's feather: white, its lower half in shade, the dark tip running up its edges, nicks, and a quill as thin
    as a line that leaves it bent."""
    (x0, y0), (x1, y1) = root, tip
    dx, dy = x1 - x0, y1 - y0
    long = math.hypot(dx, dy)
    ux, uy = dx / long, dy / long

    def at(along, side):
        side += bend * math.sin(along * math.pi)
        return (x0 + dx * along - uy * side, y0 + dy * along + ux * side)
    im = blob([at(0.2, 0), at(0.26, -wide * 0.34), at(0.48, -wide * 0.5), at(0.8, -wide * 0.42), at(1, 0), at(1, 0), at(0.86, wide * 0.42), at(0.58, wide * 0.5), at(0.32, wide * 0.42)], keys[0])
    tone(im, [at(0.1, 0.5), at(0.5, 0.6), at(1.05, 0.4), at(1.1, wide), at(0.5, wide), at(0.1, wide)], keys[1])
    # the dark of the tip: along both edges it comes down, along the middle it does not
    tone(im, [at(0.62, -wide), at(0.72, -wide * 0.4), at(0.86, 0), at(0.86, 0), at(0.72, wide * 0.4), at(0.62, wide), at(1.2, wide), at(1.2, -wide)], keys[3])
    stroke(im, [at(0.2, 0), at(0.5, 0), at(0.84, 0)], keys[2])
    for along, side in nicks:
        for i in range(1 + round(wide / 5)):
            x, y = at(along - 0.022 * i, side * (wide * 0.5 - i))
            if 0 <= x < N and 0 <= y < N:
                im.set(math.floor(x), math.floor(y), (0, 0, 0, 0))
    stroke(im, [at(-0.02, 0.6), at(0.1, 0), at(0.24, 0)], quill)
    return outline(im, line_key) if line_key else im


def _launch():
    """The guard's launch (creatures/cutter_us.png), its wheelhouse behind him and the side he leans on: white, one orange
    stripe, a ring to throw. (Its bow by itself was a wave or a sail, and beside the orange a blue stripe is somebody's real
    livery.)"""
    im = layer()
    house = layer()
    rect(house, 42, 26, 26, 24, "w"); rect(house, 42, 26, 26, 1, "C"); rect(house, 60, 27, 8, 23, "C"); rect(house, 42, 41, 26, 1, "s")
    outline(house, "k")
    rect(house, 45, 29, 24, 7, "a")
    for x in (46, 53, 60):
        rect(house, x, 30, 6, 5, "i"); rect(house, x, 30, 2, 2, "l"); dot(house, x + 2, 30, "U"); dot(house, x, 32, "U")
    roof = layer(); rect(roof, 39, 21, 30, 5, "w"); rect(roof, 39, 24, 30, 2, "C"); over(house, outline(roof, "k"))
    ring = layer()
    ellipse(ring, 53, 43, 4.6, 4.6, "o"); rect(ring, 52, 38, 2, 10, "w"); rect(ring, 48, 42, 10, 2, "w"); ellipse(ring, 53, 43, 1.8, 1.8, "C")
    over(house, outline(ring, "k"))
    over(im, house)
    side = blob([(-6, 48), (-6, 48), (30, 48), (50, 47), (70, 43), (70, 43), (70, 70), (70, 70), (-6, 70), (-6, 70)], "w")
    tone(side, [(-6, 57), (30, 57), (70, 53), (70, 72), (-6, 72)], "C")
    polygon(side, [(49, 47), (58, 45), (50, 66), (41, 66)], "o"); polygon(side, [(56, 45), (58, 45), (50, 66), (47, 66)], "3")
    for x in range(N):                                # the rubbing strake along the deck's edge
        top = next(y for y in range(N) if side.alpha(x, y))
        for d, key in ((0, "w"), (1, "w"), (2, "a")):
            dot(side, x, top + d, key)
    over(im, outline(side, "k"))
    return cut_at(im, N - EDGE)


def caught():
    back = sky("storm", 46)
    for x, y, long, key in ((40, 5, 20, "a"), (35, 17, 8, "a"), (3, 22, 5, "a"), (3, 24, 8, "a"), (3, 32, 4, "C"), (3, 9, 6, "d")):
        rect(back, x, y, long, 2, key)
    front = _launch()
    him = layer()
    # the sleeves, and the vest over them
    shirt = blob([(-2, 54), (0, 45), (6, 40), (34, 40), (41, 45), (43, 54)], "U")
    lit(shirt, "U", "l", "i", 2)
    outline(shirt, "k")
    neck(him, 20, 38, "clara", 11, 5)
    puff = blob([(9, 54), (9, 42), (12, 39), (16, 40), (20, 43), (24, 40), (28, 39), (32, 42), (32, 54)], "o")
    lit(puff, "o", "t", "3", 2)
    rect(puff, 11, 44, 5, 2, "W"); rect(puff, 26, 44, 5, 2, "W")
    over(shirt, outline(puff, "k"))
    over(him, shirt)
    put(him, head("clara", "short", "brown", "half", "half"), 20, 38)
    bird = layer(); stamp(bird, GULL, 10, 2); outline(bird, "k")
    over(him, bird)
    over(front, him)
    side = _launch()                                  # the side of the launch goes before him
    for y in range(N):
        for x in range(N):
            if y >= 47 and x < 43 and side.alpha(x, y):
                front.set(x, y, side.get(x, y))
    # his arms folded on the edge, as on a balcony: each comes out of its sleeve, and one hand lies on the other arm
    over(front, arm([(40, 45), (38, 49), (18, 51), (9, 49)], "clara", "", size="big", sleeve=("l", "U", "i"), cuff=1, wide=6))
    over(front, arm([(1, 45), (3, 50), (18, 49), (28, 48)], "clara", "", size="big", sleeve=("l", "U", "i"), cuff=1, wide=6))
    fingers = canvas(12, 10); stamp(fingers, ("...TTTT..", ".TTTTTTT.", "TTTT22221", "TTTTTTTTT", "TTTT2222.", ".TTTTTTT.", "..222TT.."), 1, 1); outline(fingers, "k")
    for y in range(3, 7):
        fingers.set(0, y, (0, 0, 0, 0))
    over(front, fingers, 26, 44)
    foam(front, [(0, 61), (18, 61), (32, 60), (44, 59), (54, 57), (64, 58)], N - EDGE, ("w", "x", "9"))
    return stamped(back, _feather((41, 17), (55, 6), 6), front)


def caught_asleep():
    """A feather coming down through somebody's light."""
    back = night(48)
    beam = layer()
    polygon(beam, [(66, -8), (66, 6), (48, 55), (8, 55)], "8")
    for y in range(N):
        for x in range(N):
            if beam.alpha(x, y) and y < 53:
                back.set(x, y, beam.get(x, y))
    ellipse(back, 28, 54, 21, 5, "9")
    dashes(back, ((19, 53, 9, "W"), (30, 55, 8, "W"), (22, 56, 7, "y"), (13, 54, 5, "T"), (40, 53, 4, "T"), (32, 52, 5, "y")))
    warm = _feather((30, 42), (52, 18), 9, "n", quill="W", bend=3.0, nicks=((0.42, 1), (0.6, 1)))
    return stamped(back, warm, asleep=True)


def caught_small(cell):
    stamp(cell, (
        ".....nnn..............",
        "....nnwnRR............",
        "....nnnnrr...........s",
        ".aa.wwww............ww",
        "naaawwwww.........wwws",
        ".nnnawwCC......wwwwCs.",
        "......r.r...wwwwwwCss.",
        "aaaaaaaaaaaaawooowCs..",
        "wwwwwwwwwwwwwoo3CCss..",
        "wwwwwwwwwwwwoo3CCCs...",
        "CCCCCCCCCCCoo3CCCs....",
        "CCCCCCCCCCoo3CCCsww...",
        "nnnnnnnnnnnnnnnwwwwww.",
        "www.wwwwwx.wwwwwxxwwww",
    ), 0, 1)


# ---- almendron: the red car, coming on through its own wave

def _lamp(im, cx, cy, keys="CwszW"):
    """A round headlight in its chrome ring."""
    ring, bright, inner, glass, shine = keys
    one = layer()
    ellipse(one, cx, cy, 6.5, 6.5, ring); ellipse(one, cx - 0.5, cy - 0.5, 6, 6, bright)
    ellipse(one, cx, cy, 5, 5, inner); ellipse(one, cx, cy, 4.2, 4.2, glass); ellipse(one, cx - 0.8, cy - 1, 2.6, 2.6, shine)
    return over(im, outline(one, "k"))


def _car():
    """The game's own open car seen from in front: red, chrome, a drum lashed on each side."""
    im = layer()
    # the drums that float it, their round ends to us, and the rope that goes round each
    for cx, side in ((7, 1), (57, -1)):
        one = layer()
        ellipse(one, cx, 47, 7.6, 7.6, "3"); lit(one, "3", "t", "b", 2, 2)
        ellipse(one, cx, 47, 5.2, 5.2, "b"); ellipse(one, cx + 0.5, 47.5, 4.7, 4.7, "o"); ellipse(one, cx + 1, 48, 3.8, 3.8, "3")
        over(im, outline(one, "k"))
        rope(im, [(cx - side * 3, 41), (cx + side * 2, 37), (cx + side * 9, 37)], line_key="n", wide=2.2)
    body = blob([(13, 63), (13, 63), (12, 51), (13, 42), (16, 36), (22, 34), (32, 32), (42, 34), (48, 36), (51, 42), (52, 51), (51, 63), (51, 63)], "r")
    tone(body, [(11, 51), (12, 42), (16, 35), (32, 30), (43, 33), (39, 37), (30, 40), (22, 39), (16, 43), (14, 51)], "R")
    tone(body, [(21, 46), (23, 38), (27, 33), (32, 32), (32, 32), (32, 46)], "R")
    tone(body, [(24, 38), (27, 34), (30, 34), (28, 38), (26, 42), (23, 42)], "m")
    tone(body, [(48, 35), (54, 41), (54, 65), (47, 65), (50, 50)], "b")
    stroke(body, [(21, 35), (19.5, 40), (20.5, 47)], "b"); stroke(body, [(43, 35), (44.4, 40), (43.4, 47)], "b")
    outline(body, "k")
    rect(body, 31, 32, 2, 8, "w"); rect(body, 32, 33, 1, 7, "s"); rect(body, 30, 32, 1, 3, "C"); rect(body, 33, 32, 1, 3, "s")
    over(im, body)
    # the grille lies flat, bar over bar: upright ones are a row of teeth
    grille = blob([(22, 48), (23, 43), (27, 41), (32, 40), (37, 41), (41, 43), (42, 48), (39, 53), (32, 54), (25, 53)], "C")
    hole = blob([(24.5, 48), (25, 45), (28, 43), (32, 42.4), (36, 43), (39, 45), (39.5, 48), (37, 51), (32, 52), (27, 51)], "n")
    over(grille, hole)
    for y, key in ((45, "s"), (47, "C"), (48, "s"), (50, "s")):
        for x in range(N):
            if hole.alpha(x, y):
                dot(grille, x, y, key)
    over(im, outline(grille, "k"))
    _lamp(im, 17, 45); _lamp(im, 47, 45)
    bumper = blob([(10, 55), (16, 54), (32, 55.5), (48, 54), (54, 55), (55, 58), (48, 60), (32, 61), (16, 60), (9, 58)], "C")
    tone(bumper, [(10, 55), (16, 54), (32, 55.5), (48, 54), (54, 55), (48, 56), (32, 57.4), (16, 56)], "w")
    tone(bumper, [(9, 58), (16, 59), (32, 60), (48, 59), (55, 58), (48, 62), (32, 63), (16, 62)], "s")
    return over(im, outline(bumper, "k"))


def _driver(x=34):
    """An old man in the shade of his straw hat, dark glasses and white moustache, one arm out for whoever is looking: he
    has waited sixty years for this drive."""
    im = layer()
    over(im, arm([(x + 7, 27), (x + 16, 28), (x + 19, 20)], "triguena", "wave", sleeve=("", "w", "C"), cuff=1))
    shirt = blob([(x - 12, 40), (x - 11, 29), (x - 5, 25), (x + 5, 25), (x + 11, 29), (x + 12, 40)], "w")
    lit(shirt, "w", None, "C", 3)
    over(im, outline(shirt, "k"))
    put(im, head("triguena", "bald", "white", "", "", size="mid", brows=""), x, 24)
    # dark glasses whole black with a glint each, a row of skin, and the moustache straight and even: blue in the glass was
    # eyes, and a moustache that hung to one side over a brown mouth the muzzle of an animal
    stamp(im, ("nnnnnnnnnnnn", "nwnnnnnwnnnn", ".nnnn..nnnn.", ".nnn....nnn."), x - 6, 15)
    stamp(im, (".ssssss.", "ssssssss", "s......s"), x - 4, 21)
    over(im, yarey(x + 1, 11, 13, 10, band=("e", "v")))
    # the windscreen: he is seen through it, and so is his wheel
    glass = blob([(14, 37), (14, 37), (17, 28), (17, 28), (32, 26.5), (47, 28), (47, 28), (50, 37), (50, 37)], "s")
    for a, b in ((19, 31), (33, 45)):
        for y in range(28, 37):
            for xx in range(a, b):
                if y > 28 or xx > 21 and xx < 42:
                    seen = key_at(im, xx, y)
                    dot(glass, xx, y, "w" if (xx + y) % 13 in (0, 1, 2) else "C" if seen in ("w", "C") else "c")
    stroke(glass, [(x - 8, 36), (x - 6, 33), (x, 31.5), (x + 6, 33), (x + 8, 36)], "n")
    for xx in range(17, 48):
        if key_at(glass, xx, 27) == "s":
            dot(glass, xx, 27, "w")
    over(im, outline(glass, "k"))
    return im


def almendron():
    back = sky("sunset", 45)
    ellipse(back, 32, 30, 25, 25, "o"); ellipse(back, 32, 30, 23, 23, "y")
    bands(back, SKIES["sunset"][1], 45, N)
    front = layer()
    over(front, _driver()); over(front, cut_at(_car(), 60))
    foam(front, [(-1, 53), (5, 54), (12, 57.5), (22, 59), (42, 59), (52, 57.5), (59, 54), (65, 53)], N - EDGE, ("w", "x", "9"))
    return stamped(back, front)


def almendron_asleep():
    """A steering wheel with nobody at it, and before it the open sea; at its side a drum with its rope round it, so that
    whatever the wheel belongs to floats. (With a windscreen and its two clocks it said which thing it was; and two lamps
    coming on in the dark were a pair of eyes, however they were drawn.)"""
    back = night(24, floor="n", stars=False)
    rect(back, 0, 0, N, 24, "n"); rect(back, 0, 25, N, 12, "7")
    for x, y in ((8, 8), (20, 14), (40, 7), (54, 12), (30, 18), (58, 20), (12, 19)):
        dot(back, x, y, "C" if x in (40, 12) else "9")
    for x, y, long, key in ((26, 27, 14, "9"), (23, 30, 9, "8"), (36, 31, 8, "9"), (27, 34, 13, "8")):      # the moon's road, with no moon
        rect(back, x, y, long, 1, key)
    dark = layer()
    drum = layer()                                    # the drum of the won one, its round end to us, and the rope over it
    ellipse(drum, 7, 47, 11, 11, "8"); lit(drum, "8", "9", "7", 3, 2)
    ellipse(drum, 7, 47, 7.8, 7.8, "n"); ellipse(drum, 7.4, 47.4, 7, 7, "7"); lit(drum, "7", "8", None, 1, 2)
    rect(drum, 9, 42, 2, 2, "9")                      # its bung
    over(dark, outline(drum, "n"))
    rope(dark, [(-2, 37), (6, 34), (14, 37), (18, 45), (18, 54)], ("9", "8"), "n", 3)
    column = layer(); polygon(column, [(31, 54), (37, 54), (40, 66), (28, 66)], "7"); lit(column, "7", "8", None); over(dark, outline(column, "n"))
    foam(dark, [(-1, 58), (10, 59), (22, 60), (40, 60), (54, 59), (64, 60)], N - EDGE, ("9", "8", ""))
    warm = layer()
    wheel = layer()
    ellipse(wheel, 34, 36, 20.5, 20.5, "t")
    for y in range(N):
        for x in range(N):
            far = math.hypot(x + 0.5 - 34, y + 0.5 - 36)
            if far <= 16.2:
                wheel.set(x, y, (0, 0, 0, 0))
            elif far <= 20.5:
                lean = (x - 34) + (y - 36)
                dot(wheel, x, y, ("W" if lean < -6 else "T") if far > 18 and lean < 12 else "t" if lean < 8 else "6")
    outline(wheel, "n")
    spokes = layer()
    for a, b in (((18, 35), (32, 36)), ((36, 36), (50, 35)), ((34, 39), (34, 53))):
        stroke(spokes, [a, b], "s", 3)
    lit(spokes, "s", "w", "a")
    over(warm, outline(spokes, "n")); over(warm, wheel)
    hub = layer(); ellipse(hub, 34, 36, 5.4, 5.4, "s"); ellipse(hub, 33.6, 35.6, 4.8, 4.8, "C"); ellipse(hub, 34, 36, 3.2, 3.2, "R"); rect(hub, 32, 34, 2, 1, "m")
    over(warm, outline(hub, "n"))
    return stamped(back, dark, warm, asleep=True, crosses=False)


def almendron_small(cell):
    stamp(cell, (
        "......wwwwwwwwww......",
        ".....w....ww....w.....",
        "....w.....ws.....s....",
        "...RmRRRRRwRRRRRrrr...",
        "..RmRRRRRRwRRRRRRrrr..",
        "..RwwwRwwwwwwwwwwwr...",
        "..wwyywwnnnnnnwwyyww..",
        "88wyyywwCCCCCCswyyyw3B",
        "98wwyyswnnnnnnswyysw3B",
        "98rwwsnwCCCCCCwnwssr3B",
        "88CwwwwwwwwwwwwwwwwC3b",
        "8wwaaaCaaaaaaaaCaaawww",
        "wwwwwwwwxwwwwwxwwwwwxw",
        "x.wxxw.xwwx.wwxxw.xwww",
    ), 0, 2)


# ---- every_oficio: one who is all seven: three hats, a white coat, a pencil, a maraca, a spanner and a tie

def _helmet(cx, y, r=17):
    im = blob([(cx - r, y + 11), (cx - r + 1, y + 6), (cx - r * 0.6, y + 1), (cx, y - 1), (cx + r * 0.6, y + 1), (cx + r - 1, y + 6), (cx + r, y + 11),
               (cx + r, y + 12), (cx - r, y + 12)], "v")
    tone(im, [(cx - r + 1, y + 8), (cx - 10, y + 1), (cx, y - 1), (cx + 6, y), (cx - 2, y + 3), (cx - 10, y + 6), (cx - 14, y + 11)], "O")
    tone(im, [(cx + 8, y), (cx + r + 1, y + 5), (cx + r + 1, y + 13), (cx + 7, y + 13), (cx + 12, y + 7)], "V")
    rect(im, cx - r, y + 10, 2 * r, 2, "V"); rect(im, cx - r, y + 10, r, 1, "O")
    return outline(im, "k")


def _cap(cx, y):
    """A mechanic's blue cap, its peak to one side. (A white one with a cross in the middle was one giant eye at 32 px:
    nothing round and dark in the middle of anything white.)"""
    im = blob([(cx + 6, y + 6), (cx + 14, y + 6), (cx + 21, y + 9), (cx + 21, y + 11), (cx + 12, y + 10), (cx + 4, y + 11)], "i")
    over(im, blob([(cx - 12, y + 11), (cx - 12, y + 11), (cx - 12, y + 5), (cx - 7, y), (cx + 1, y - 1), (cx + 8, y + 1), (cx + 11, y + 6), (cx + 11, y + 11), (cx + 11, y + 11)], "U"))
    tone(im, [(cx - 13, y + 8), (cx - 9, y), (cx, y - 2), (cx + 2, y + 1), (cx - 6, y + 3), (cx - 9, y + 9)], "l", "U")
    tone(im, [(cx + 6, y), (cx + 13, y + 4), (cx + 12, y + 12), (cx + 7, y + 12), (cx + 8, y + 5)], "i", "U")
    stroke(im, [(cx + 2, y), (cx + 4, y + 5), (cx + 3, y + 10)], "i")
    rect(im, cx + 13, y + 7, 5, 1, "U")
    return outline(im, "k")


def _maraca(cx, cy):
    im = layer()
    rect(im, cx - 2, cy + 6, 4, 27, "B"); rect(im, cx - 2, cy + 6, 1, 27, "t"); rect(im, cx + 1, cy + 6, 1, 27, "b")
    outline(im, "k")
    ball = layer()
    ellipse(ball, cx, cy, 8, 9, "R")
    lit(ball, "R", "m", "r", 2)
    for y, key in ((-3, "y"), (-2, "w"), (-1, "w"), (0, "y")):
        for x in range(N):
            if ball.alpha(x, cy + y):
                dot(ball, x, cy + y, "e" if key == "w" and x % 4 in (1, 2) else "o" if key == "y" and x > cx + 3 else key)
    return over(im, outline(ball, "k"))


def _spanner(cx, cy, foot):
    """An open spanner: a round head, one straight slot in it, and its shaft."""
    im = layer()
    polygon(im, [(cx - 2.5, cy + 4), (cx + 2.5, cy + 4), (cx + 2.5, foot), (cx - 2.5, foot)], "s")
    ellipse(im, cx, cy, 8, 8, "s")
    lit(im, "s", "w", "a", 2, 2)
    slot = canvas(N, N)
    polygon(slot, [(cx - 1.5, cy - 12), (cx + 5, cy - 11), (cx + 3, cy + 0.5), (cx + 0.5, cy + 2.4), (cx - 2.8, cy - 0.5)], "k")
    for y in range(N):
        for x in range(N):
            if slot.alpha(x, y):
                im.set(x, y, (0, 0, 0, 0))
    return outline(im, "k")


def every_oficio():
    back = sky("magenta", 64)
    front = layer()
    # the coat and its two sleeves are one shape, parted by its own shade: the arms are plainly his
    coat = blob([(15, 72), (15, 60), (23, 55), (41, 55), (49, 60), (49, 72)], "w")
    for side in (-1, 1):
        stroke(coat, [(32 + side * 14, 61), (32 + side * 20, 66), (32 + side * 23, 62), (32 + side * 23, 57)], "w", 11)
    lit(coat, "w", None, "C", 2)
    for x in (16, 47):
        stroke(coat, [(x, 57), (x, 62)], "s")
    neck(front, 32, 55, "canela", 9, 3)
    for flip, thing, x in ((False, _maraca(9, 20), 9), (True, _spanner(55, 16, 53), 55)):
        over(front, thing)
        over(front, arm([(x, 62), (x, 49)], "canela", "fist", flip=flip, size="big"))
        for y in range(50, 54):                       # and out again under the fist
            for xx in range(x - 4, x + 5):
                if thing.alpha(xx, y):
                    front.set(xx, y, thing.get(xx, y))
        for xx in range(x - 2, x + 3):
            dot(front, xx, 54, "k")
    over(front, outline(coat, "k"))
    tie = blob([(28, 56), (28, 56), (36, 56), (36, 56), (34, 59), (37, 70), (37, 70), (27, 70), (27, 70), (30, 59)], "R")
    lit(tie, "R", None, "r", 1)
    over(front, outline(tie, "k"))
    stamp(front, (".G.", "GGe", ".e."), 42, 57)
    put(front, head("canela", "", "black", "open", "smile", brows="up", ears=False), 32, 54)
    for x in (20, 43):                                # his hair in front of the ears
        rect(front, x, 37, 2, 7, "n")
    pencil = stroke(layer(), [(43, 43), (52, 37)], "y", 2.4)
    rect(pencil, 51, 36, 2, 2, "m")
    over(front, outline(pencil, "k"))
    over(front, _helmet(32, 26, 17)); over(front, _cap(31, 16)); over(front, yarey(32, 12, 17, 12))
    return stamped(back, cut_at(front, N - EDGE))


def every_oficio_asleep():
    """A wall at night with the tools of the won one hung where he holds them, all dark, and the straw hat on its shelf with
    its light. (Two hats side by side were two clouds, or two hills: three shapes that nobody can take for one another.)"""
    back = night(0, sea=False, stars=False, floor="n")
    dark = layer()
    for y, deep in ((5, 2), (56, 2)):                 # the rail, and the shelf
        rect(dark, -2, y, N + 4, deep, "7"); rect(dark, -2, y, N + 4, 1, "9")
    maraca = layer()
    rect(maraca, 11, 9, 4, 15, "k"); ellipse(maraca, 13, 28, 7, 7.5, "k")
    helmet = _helmet(32, 14, 10)
    rect(helmet, 20, 24, 24, 2, "k")                  # its rim stands out
    for thing, x in ((maraca, 13), (helmet, 32), (_spanner(52, 18, 38), 52)):
        shape = recoloured(thing, {key: "7" for key in KEYS if key != "7"})
        moonlit(shape, "9")
        if thing is maraca:
            rect(shape, 5, 26, 16, 1, "n"); rect(shape, 5, 30, 16, 1, "n")
        if thing is helmet:
            rect(shape, 21, 23, 22, 1, "n")
        peg = layer(); rect(peg, x - 1, 7, 3, 4, "8"); outline(peg, "n")
        over(dark, outline(shape, "n")); over(dark, peg)
    return stamped(back, dark, yarey(32, 53, 18, 15, line_key="n"), asleep=True, crosses=1)


def every_oficio_small(cell):
    stamp(cell, (
        "..mRR......y...w...s..",
        ".mRRRr.....y...ws.ss..",
        ".yywyy.....y...wsssa..",
        ".RRRRr.....y....ssa...",
        "..RRr......y....ws....",
        "...BB.....yo....ws....",
        "...tB.....yo....ws....",
        "....BB....yo....ws....",
        "....tB..W.yo....ws....",
        ".......W4W44444.......",
        "......W4444444ZZ......",
        "......W4444444ZZ......",
        "......BBBBBBbbbb......",
        ".WW4444444444444ZZZ...",
        "4444444444444ZZZZZZ66.",
        "..ZZZZZZZZZ6666666....",
    ), 0, 0)


# ---- first_run: the family's photo, hung out to dry

def _peg(im, x, y, line_key="k"):
    one = canvas(9, 14)
    stamp(one, ("tT.tt", "TT.tt", "TT.t6", "TTsa6", "TTsa6", "TT.t6", "TT.t6", "Tt.66", "Tt.66"), 1, 1)
    rect(one, 3, 2, 1, 3, "b"); rect(one, 3, 6, 1, 4, "b")
    outline(one, line_key)
    return over(im, one, x, y)


def _family():
    """The three of the keepsake (items/foto_familia.png), close, on the sea wall at home: heads and shoulders, each with a
    mouth and a mood. (The game's own figures, laid in as they were, had white bars for eyes and no mouth.)"""
    im = canvas(48, 34)
    bands(im, (("c", 4), ("z", 5), ("C", 3)), 0, 17)
    bands(im, (("K", 2), ("N", 2)), 17, 23)
    rect(im, 0, 23, 48, 11, "E"); rect(im, 0, 23, 48, 1, "1")
    # he and she behind, the child in front, all three shoulder to shoulder
    for x, y, half, cloth, who in ((10, 18, 10, "1w4", dict(skin="canela", hair="short", hue="black", eyes="laugh", mouth="smile")),
                                   (36, 18, 10, "RmR", dict(skin="triguena", hair="long", hue="brown", eyes="open", mouth="smile")),
                                   (24, 30, 8, "ytt", dict(skin="canela", hair="short", hue="black", eyes="laugh", mouth="smile"))):
        base, light, dark = cloth
        body = blob([(x - half, 42), (x - half, y + 6), (x - half + 4, y + 1), (x + half - 3, y + 1), (x + half + 1, y + 6), (x + half + 1, 42)], base, canvas(48, 46))
        lit(body, base, light, dark if dark != base else "r", 2)
        over(im, outline(body, "k"))
        if cloth[0] == "R":                           # her neckline, his collar and the tucks of his guayabera
            ellipse(im, x, y + 2, 4, 3, SKINS["triguena"][2])
        elif cloth[0] == "1":
            for dx in (-5, -4, 4):
                rect(im, x + dx, y + 4, 1, 20, "4")
            polygon(im, [(x - 4, y + 1), (x + 5, y + 1), (x + 0.5, y + 6)], SKINS["canela"][2])
        put(im, head(size="mid", **who), x, y)
    return im


def _photo(wide, tall, top, keys="wCs"):
    """A photo's paper: a thin edge, and the broad one below."""
    white, shade, dark = keys
    im = layer()
    x = 32 - wide // 2
    rect(im, x, top, wide, tall, white)
    rect(im, x, top + tall - 2, wide, 2, shade); rect(im, x + wide - 1, top, 1, tall, shade); rect(im, x + 1, top + tall - 1, wide - 1, 1, dark)
    return im


def first_run():
    back = sky("dawn", 47)
    ellipse(back, 48, 44, 9, 9, "w")
    bands(back, SKIES["dawn"][1], 47, N)
    front = layer()
    # the line sags in one curve, and the photo hangs straight from it
    cord = stroke(layer(), [(-3, 8), (16, 12), (32, 13), (48, 12), (67, 8)], "d", 2)
    over(front, outline(cord, "k"))
    picture = _photo(54, 43, 14)
    outline(picture, "k")
    over(picture, _family(), 8, 18)
    over(front, picture)
    _peg(front, 12, 6); _peg(front, 43, 6)
    drop(front, 13, 56); drop(front, 45, 57)
    return stamped(back, front)


def first_run_asleep():
    """The same line at night, and on it the photo with nobody in it yet: the sea wall, and the place where they will stand."""
    back = night(48, floor="n")
    rect(back, 0, 0, N, 48, "n"); rect(back, 0, 46, N, 2, "7"); rect(back, 0, 48, N, 1, "8")
    for x, y in ((6, 26), (57, 41), (5, 40), (20, 6), (35, 5), (54, 6)):
        dot(back, x, y, "9")
    # the moon, whole and out of the photo's way, and its own road under it
    ellipse(back, 52, 27, 6.5, 6.5, "9"); ellipse(back, 52.6, 27.6, 5.9, 5.9, "8"); rect(back, 49, 24, 2, 2, "9"); rect(back, 54, 29, 2, 2, "7")
    gleam(back, 52, 51, 61, 8, ("9", "8"), salt=4)
    front = layer()
    cord = stroke(layer(), [(-3, 10), (14, 15), (27, 16.5), (42, 15), (67, 9)], "9", 1)
    over(front, outline(cord, "n"))
    warm = canvas(N, N)
    rect(warm, 9, 19, 34, 31, "W"); rect(warm, 42, 19, 1, 31, "T"); rect(warm, 9, 48, 34, 2, "T")
    rect(warm, 12, 22, 28, 21, "7"); rect(warm, 12, 22, 28, 1, "n"); rect(warm, 12, 22, 1, 21, "n")
    rect(warm, 13, 33, 27, 1, "9"); rect(warm, 13, 34, 27, 5, "n")                  # the sea, and the wall they will sit on
    dashes(warm, ((15, 35, 6, "7"), (27, 36, 8, "7"), (18, 37, 5, "7")))
    rect(warm, 13, 39, 27, 4, "8"); rect(warm, 13, 39, 27, 1, "9")
    outline(warm, "n")
    _peg(warm, 12, 11, "n"); _peg(warm, 31, 11, "n")
    return stamped(back, front, warm, asleep=True)


def first_run_small(cell):
    stamp(cell, (
        "ddd..t6......t6....ddd",
        "...ddt6ddddddt6dddd...",
        "...wwt6wwwwwwt6www....",
        "...w.............C....",
        "...w..nnn...BBB..C....",
        "...w.n333n.BttBB.C....",
        "...w..333..BttBB.C....",
        "...w.111bbbRRRRB.C....",
        "...w11113331RRRR.C....",
        "...w11113331RRRRRC....",
        "...w1111yyyyRRRRRC....",
        "...wwwwwwwwwwwwwwC....",
        "...sCCCCCCCCCCCCCs....",
        "......z.......z.......",
        ".....zcL.....zcL......",
        "......L.......L.......",
    ), 0, 0)


# ---- favours: a string tied on every finger, so as not to forget a single one

## The bow small, on a finger: two loops, a light knot parted from them, two ends. Every part is two pixels or four and
## is laid on even ones, so that at 32 px it is still loop, knot, loop, and not a ring. (With the loops standing up in a V
## and no knot it was a butterfly.) a light, b base, d shade, h the dark round the knot.
STRING_BOW = (
    "aabb....bbbd..",
    "abbbb..bbbbd..",
    "abbbhaahbbbd..",
    "bbbbhaahbbdd..",
    ".bbd.dd.bbd...",
    "..bbd..bbd....",
    ".bb......dd...",
    ".b........d...",
)
STRINGS = (("m", "R", "r"), ("l", "U", "i"), ("g", "G", "e"), ("w", "C", "s"), ("m", "P", "i"))


def _bow(cx, cy, size, ramp, line_key="n"):
    """The same bow large, in ribbon: two loops with a fold in each, the knot across them and two ends cut to a point.
    size 1 is 26 px wide."""
    light, base, dark = ramp
    im = layer()

    def at(points):
        return [(cx + x * size, cy + y * size) for x, y in points]
    for side, key in ((-1, base), (1, base)):
        end = layer()
        cut = [(side * 9, 11), (side * 6.4, 10.4), (side * 4.4, 13)] if size > 1 else [(side * 8.6, 10), (side * 4.8, 12)]
        polygon(end, at([(side * 1, 1), (side * 4, 1), *cut]), key)
        lit(end, key, None, dark, 1)
        over(im, outline(end, line_key))
        loop = blob(at([(0, 0), (side * 5, -6.5), (side * 11, -7.5), (side * 13, -2), (side * 10.5, 3.5), (side * 4, 3)]), key)
        lit(loop, key, light, dark, 2 if size > 0.8 else 1, 2 if size > 0.8 else 1)
        # the fold runs out from the knot: a dark round in the middle of each loop was something else
        polygon(loop, at([(side * 2.4, -1.6), (side * 8.4, -3.4), (side * 8.4, -2), (side * 2.4, 0.4)]), dark)
        over(im, outline(loop, line_key))
    knot = layer()
    rect(knot, round(cx - 2.6 * size), round(cy - 3 * size), round(5.2 * size), round(6 * size), base)
    lit(knot, base, light, dark)
    return over(im, outline(knot, line_key))


def favours():
    back = sky("yellow", 47)
    dashes(back, ((4, 50, 7, "x"), (48, 49, 9, "x"), (52, 53, 7, "x"), (5, 55, 9, "x"), (46, 58, 8, "x"), (14, 59, 5, "x")))
    ellipse(back, 32, 28, 27, 27, "W")
    bands(back, SKIES["yellow"][1], 47, N)
    dashes(back, ((4, 50, 7, "x"), (48, 49, 9, "x"), (52, 53, 7, "x"), (5, 55, 9, "x"), (46, 58, 8, "x"), (14, 59, 5, "x")))
    front = layer()
    light, base, dark = SKINS["canela"][:3]
    # thumb, first, middle, ring and little finger, each to its own side, and the palm: one shape
    fingers = (([(25, 56), (14, 48), (8, 38)], 9.4), ([(25, 46), (21, 28), (18, 12)], 8.4), ([(32, 44), (32, 26), (31.5, 7.6)], 8.4),
               ([(39, 45), (42.5, 28), (45, 12)], 8.4), ([(44, 50), (51, 37), (55.5, 25)], 7.6))
    for points, wide in fingers:
        stroke(front, points, base, wide)
    blob([(21, 41), (26, 37), (33, 36), (41, 38), (47, 43), (47, 52), (43, 59), (42, 72), (24, 72), (23, 61), (17, 53)], base, front)
    lit(front, base, light, dark, 2)
    # the pads: the shade of the thumb's, and one line across; more lines are scars
    stroke(front, [(23, 48), (28, 51), (30, 56), (29, 61)], dark)
    stroke(front, [(29, 46), (36, 47), (43, 44)], dark)
    for (points, wide), along in zip(fingers[1:], (0.76, 0.74, 0.76, 0.76)):       # the last joint, folded a little
        (x0, y0), (x1, y1) = points[1], points[2]
        x, y = x0 + (x1 - x0) * along, y0 + (y1 - y0) * along
        rect(front, math.floor(x - 1), math.floor(y), 3, 1, dark)
    outline(front, "k")
    for (points, wide), ramp, along in zip(fingers, STRINGS, (0.36, 0.14, 0.36, 0.14, 0.32)):
        (x0, y0), (x1, y1) = points[1], points[2]
        table = dict(zip("abd", ramp), h=ramp[2])
        one = canvas(16, 10)
        stamp(one, ["".join("." if c == "." else table[c] for c in row) for row in STRING_BOW], 1, 1)
        x, y = (x0 + (x1 - x0) * along) / 2, (y0 + (y1 - y0) * along) / 2
        over(front, outline(one, "k"), round(x) * 2 - 7, round(y) * 2 - 5)
    return stamped(back, cut_at(front, N - EDGE))


def favours_asleep():
    """Five bows, as a five on a die: one has its colour, and the other four are still owed. Each has air round it. (A pool of
    light behind the red one was a barrel, a door or somebody's body.)"""
    back = night(N, sea=False, stars=False)
    rect(back, 0, 0, N, N, "n")
    dark = layer()
    for x, y in ((14, 14), (50, 14), (14, 49), (50, 49)):
        nail = layer(); rect(nail, x - 1, y - 7, 2, 2, "9")
        over(dark, _bow(x, y, 0.7, ("9", "8", "7"))); over(dark, nail)
    return stamped(back, dark, _bow(32, 31, 1.1, ("m", "R", "r")), asleep=True, crosses=1)


def favours_small(cell):
    stamp(cell, (
        "..........33..........",
        "......33..33..33......",
        "......33GGeG..33......",
        "....llUU.Ge.wwsC......",
        ".....lUi.33..ws..33...",
        "......33.33.33...33...",
        ".......333333.mmPi....",
        "..33...333333B.mP.....",
        ".mmRr..333333B33......",
        "..mR33.3333333BB......",
        "...33333333333B.......",
        ".....33333333B........",
        "......3333333B........",
        ".......33333B.........",
        ".......33333B.........",
        ".......33333B.........",
    ), 0, 0)


LOGROS = {
    "dolphins": Logro("turquoise", dolphins, dolphins_asleep, "day", dolphins_small),
    "caught": Logro("storm", caught, caught_asleep, "storm", caught_small),
    "almendron": Logro("sunset", almendron, almendron_asleep, "dawn", almendron_small),
    "every_oficio": Logro("magenta", every_oficio, every_oficio_asleep, "magenta", every_oficio_small),
    "first_run": Logro("dawn", first_run, first_run_asleep, "dawn", first_run_small),
    "favours": Logro("yellow", favours, favours_asleep, "yellow", favours_small),
}
