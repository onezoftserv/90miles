"""Paints the secondhand raft's hole (balsa-de-segunda-mano): the two boards it is in, its plug (a corn cob on a
cord), the rag, the water that comes up, the plug that jumps, the rag that flies off and the fish that comes out.

One sheet, hueco_balsa.png, in cells of 48x48 that all have the same anchor: the cell's (0, 0) is the raft picture's
(-6, 14), so nothing has to be placed twice. Row 0 is what lies on the deck; the rows under it are drawn over whoever
sits by the hole. Run: python3 -I docs/v2/art/painters/medidas_hueco.py
"""
import itertools
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import animales  # noqa: E402
import balsa  # noqa: E402
import felo  # noqa: E402
import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, line, mirrored, outline, over, stamp  # noqa: E402

CELL = 48
## Where a cell's top left stands on a frame of structures/raft.png (96x64).
CELL_AT = (-6, 14)
SLAB_AT = (14, 24)

# ---- what lies on the deck

## Two short boards painted cream, nailed across the corner by the owner before, one of them crooked: the palest thing
## aboard. They are of two lengths and do not lie even, or the pair is a signboard with a picture on it. The hole goes
## through both and out by the far edge of the upper one, which is broken in two, with raw wood where it broke (the
## boards are thick) and a split along the grain: closed all round, it was a mouth. The way out is where the plug
## stands, so that the plugged cell shows none of it.
SLAB = (
    "..........nnnnnnnn..",
    ".nnnn.pppnwwwwwwWn..",
    ".nwwnpdddppp3WWsWn..",
    ".nsW3pdddpWWW3WWWn..",
    ".nW4ppdddpW3pbbp5n..",
    ".nW5pbddddpbbbbp5n..",
    ".n5pbbdddddddddbpnnn",
    ".nnpbddddddddddbp1Wn",
    "..nwpddddddddddpWWWn",
    "..nWspdddddddpp3Ws5n",
    "..nWW4ppdddppWWW445n",
    "..nW4WWWppp3WWWWWW5n",
    "..n5555555555555555n",
    "..nnnnnnnnnnnnnnnnnn",
)
## What is seen through it, row by row of the slab: the sea with one glint, sand in shade, or the dark under a plug.
WATER = {2: "777", 3: "7J7", 4: "7J7", 5: "7JJ7", 6: "7JJ777777",
         7: "77JJJJJJJ7", 8: "JJKKLKKKJJ", 9: "JKLzLKJ", 10: "KLK"}
SAND = {2: "hhh", 3: "h6h", 4: "h6h", 5: "h66h", 6: "h666hhhhh",
        7: "h66t66hhhh", 8: "h66tt666hh", 9: "h66t66h", 10: "h6h"}
SHUT = {2: "777", 3: "777", 4: "777", 5: "7777", 6: "777777777",
        7: "p77777777p", 8: "p77JJJ777p", 9: "p77J77p", 10: "p7p"}
## The boards' near edge, which comes over the foot of whatever is stuck in the hole.
LIP = range(9, 14)
## The plug: a corn cob, as the stopper of a gourd. It leans, its foot is behind the boards' broken edge, and one leaf
## of its husk is caught with it: upright, with a leaf on each side, it was something else.
COB = (
    "...nnnnn.........",
    "..nyWyyyn........",
    ".nyWyWytyn.......",
    ".nWyWyWtyon......",
    ".nyWyWytyon......",
    ".nnWyWytyton.....",
    "..nyWyWtytonnn...",
    "..nnWyWytyoGGgn..",
    "...nyWytytoeGGgn.",
    "....nytytoeneGGgn",
    ".....ntytonnneGGn",
    "......nnnn...nnn.",
)
COB_AT = (15, 21)
## The cord from its foot over the near board to the nail it is tied to.
TIE = ((21, 33, "b"), (20, 34, "6"), (19, 34, "b"), (18, 35, "6"), (17, 35, "b"))
NAIL = (18, 35)
## The rag, wrung round the plug's foot and stamped in: one corner of the cloth hangs over the edge in a point, wide
## above and 3 px at its tip, with the fringe along its slanting side, and a short one sticks out at the other side.
## An end as thick below as above, with the fringe at its foot, was a leg with its toes.
RAG = (
    "....nn.............nn.",
    "...nlnn.........nnnCln",
    "..nlClCnnnnnnnnnllClln",
    "..nCCllCllllCllCCCCUn.",
    ".nlCUllCllllCllUllUin.",
    "nllClUUCCCCCCCUUUUin..",
    "nllClUlUUUUUUUUiiin...",
    "nCCCCClUClllCUUnnn....",
    "nllClllCUUCCCCCn......",
    "nllClllClUllCllC......",
    "nllClllClUllCnn.......",
    "nCCCCCCCCUCCC.........",
    ".nlClllClUnn..........",
    ".nlClllClC............",
    ".nCCCCCCn.............",
    "..nlClnC..............",
    "..nCCn................",
    "...nn.................",
)
RAG_AT = (12, 26)
## How much of the plug stands over the rag, in rows.
OVER_RAG = 9
## The plug out: the same cob as in the hole, leaning the same way, so that it is known at once, with three rows of
## kernels along it, the cord tied at its waist and its husk, dry at the tips, against its side and not behind it. It
## floats with its foot under water, or lies on the sand. Lying flat with one green leaf behind it was a small yellow
## fish on a line; with a band round its middle, a wet chick.
LOOSE = (
    "...nnnnn..........",
    "..nyWtyyn.........",
    ".nyWytWytn........",
    ".nWytWytyon.......",
    ".nyWtyWtybnnnn....",
    ".nnytWytbtnG4tn...",
    "..nyytWytnGG4thn..",
    "..nnytWytnGgthhn..",
    "...nyytWyneGthn...",
    "....nytytyneGthnn.",
    ".....ntyttonnG4thn",
    "......nnnnn..nhhhn",
    "..............nnn.",
)
AFLOAT_AT, ASHORE_AT = (5, 37), (5, 35)
## How much of it is out of the water, in rows, and the water that goes round it there.
OUT = 10
RIPPLE = ("C.................C", ".CC.............CC.", "...CCzzCCCCCzzCCC..")
## The cord from its nail to the plug's middle, from the plug's own place.
CORD = ((18, 35), (18, 37), (15, 41))


def checked(rows, name):
    wide = {len(row) for row in rows}
    if len(wide) != 1:
        raise SystemExit(f"{name}: rows of {sorted(wide)}")
    return rows


def boards(under):
    """The boards with what is seen through the hole."""
    image = canvas(CELL, CELL)
    stamp(image, checked(SLAB, "SLAB"), *SLAB_AT)
    for row, keys in under.items():
        gaps = [x for x, key in enumerate(SLAB[row]) if key == "d"]
        if len(gaps) != len(keys):
            raise SystemExit(f"row {row} of the hole is {len(gaps)} wide, not {len(keys)}")
        for x, key in zip(gaps, keys):
            dot(image, SLAB_AT[0] + x, SLAB_AT[1] + row, key)
    return image


def lip(image):
    for row in LIP:
        for x, key in enumerate(SLAB[row]):
            if key not in ".d":
                dot(image, SLAB_AT[0] + x, SLAB_AT[1] + row, key)


def cord(image, points, sag=0, keys="W6"):
    """The cord through some points, `sag` px slack in the middle of each length."""
    step = 0
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        long = max(abs(x1 - x0), abs(y1 - y0), 1)
        for index in range(long + 1):
            part = index / long
            dot(image, round(x0 + (x1 - x0) * part), round(y0 + (y1 - y0) * part + sag * 4 * part * (1 - part)),
                keys[step // 2 % 2])
            step += 1


## The same as it lands.
SPLASH = ("w.................w", ".Cw.............wC.", "..CCCCzzzzzzzCCCC..")


def afloat(image, ripple=RIPPLE):
    """The plug in the water, its foot under it."""
    x, y = AFLOAT_AT
    stamp(image, checked(LOOSE, "LOOSE")[:OUT], x, y)
    stamp(image, checked(ripple, "a ripple"), x - 1, y + OUT - 2)


def deck(name):
    image = boards({"arena": SAND, "agua": WATER, "sin": WATER}.get(name, SHUT))
    if name == "arena":
        x, y = ASHORE_AT
        line(image, x + 7, y + 12, x + 15, y + 12, "6")
        cord(image, CORD, keys="b6")
        stamp(image, checked(LOOSE, "LOOSE"), x, y)
    elif name == "agua":
        cord(image, CORD)
        afloat(image)
    elif name == "tapado":
        stamp(image, checked(COB, "COB"), *COB_AT)
        lip(image)
        for x, y, key in TIE:
            dot(image, x, y, key)
    elif name == "trapo":
        stamp(image, checked(COB, "COB")[:OVER_RAG], *COB_AT)
        stamp(image, checked(RAG, "RAG"), *RAG_AT)
    return image


# ---- the water: a spout that goes up, rolls over to the side and falls in drops into a pool on the boards

## It comes up at the left of the hole, clear of the lap of whoever sits or rows beside it.
FOOT = (19, 34)
## A stream each: how far out it lands, how high it goes, how far it comes down whole, its half width at the foot and at
## its end, how much of it is whole, and its beat (frames, and the part of a fall its drops are ahead). The great one
## goes out over the side. The other is short and low: it ends under the seat and 6 px before the stove's tin, or water
## passes at the waist of whoever sits there, and falls on a flame that goes on burning.
STREAMS = ((-13, 20, 10, 3.0, 2.2, 0.88, 0, 0.1), (6, 10, 6, 2.4, 1.5, 0.92, 2, 0.6))
## The small drops thrown off its crown: across, sideways speed, height, how far ahead.
SPRAY = ((-1, -8, 6, 0.2), (-2, -4, 8, 0.7), (0, 2, 7, 0.45))
## Whoever sits behind the hole or rows beside it: nothing of the water is to the right of this and above it.
LAP = (21, 21)
## The pool's middle from the spout's foot, and its half width and height.
POOL_AT, POOL = (4, 1), (13, 5)
BLOBS = (("w", "z"), ("wz", "zM"), (".w.", "wzz", ".zM"), (".ww.", "wwzz", "wzzM", ".zM."))


def stream(across, up, down, foot, end):
    """The middle line of a stream with its half width: straight up, then over and down."""
    found = []
    for index in range(161):
        part = index / 160
        if part < 0.5:
            rise = part / 0.5
            x, y = FOOT[0] + across * 0.4 * rise ** 2.4, FOOT[1] - up * (1 - (1 - rise) ** 1.8)
        else:
            turn = (part - 0.5) / 0.5 * math.pi / 2 * 1.2
            x = FOOT[0] + across * (0.4 + 0.6 * math.sin(min(turn, math.pi / 2)))
            x += max(0, turn - math.pi / 2) * (2 if across > 0 else -2)
            y = FOOT[1] - up + down * (1 - math.cos(turn))
        found.append((x, y, foot + (end - foot) * part))
    return found


def lit(image, body):
    """A body of water: white along its upper edge, pale to the left, darker below and to the right."""
    for x, y in body:
        key = "z"
        if any(at not in body for at in ((x, y + 1), (x + 1, y), (x + 1, y + 1))):
            key = "M"
        if (x, y - 1) not in body:
            key = "w"
        elif (x - 1, y) not in body:
            key = "C"
        dot(image, x, y, key)


def pool(image, frame, grow=1.0):
    """What has run out over the boards, with a broken bright lip that goes round."""
    rx, ry = POOL[0] * grow, POOL[1] * (0.4 + 0.6 * grow)
    cells = {}
    for y, x in itertools.product(range(-7, 8), range(-19, 20)):
        angle = math.atan2(y / ry, x / rx)
        wave = 1 + 0.07 * math.sin(angle * 4 + frame * math.pi / 2) + 0.05 * math.sin(angle * 7 - frame * math.pi / 2)
        far = math.hypot(x / rx, y / ry) / wave
        if far <= 1:
            cells[x, y] = (far, math.floor((angle / math.pi + 1) * 7 + frame * 0.5))
    for (x, y), (far, part) in cells.items():
        key = "z" if far <= 0.42 or (far < 0.66 and (part + frame) % 3) else "M"
        if any(at not in cells for at in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
            key = "w" if part % 3 else "z"
        dot(image, FOOT[0] + POOL_AT[0] + x, FOOT[1] + POOL_AT[1] + y, key)


def blob(image, x, y, size):
    rows = BLOBS[size]
    stamp(image, rows, round(x - len(rows[0]) / 2 + 0.5), round(y - len(rows) / 2 + 0.5))


def spout(frame, grow=1.0):
    """One of the four frames of the water's loop; under 1.0 `grow` is how far it has come up."""
    image = canvas(CELL, CELL)
    pool(image, frame, grow)
    body, ends = set(), []
    for across, up, down, foot, end, whole, beat, ahead in STREAMS:
        lift = (0, 1, 1, 0)[(frame + beat) % 4]
        points = stream(across * (0.4 + 0.6 * grow), (up + lift) * grow, down * grow, foot * (0.6 + 0.4 * grow), end)
        last = int(len(points) * (whole + (0, 0.04, 0.08, 0.04)[(frame + beat) % 4]) * (0.55 + 0.45 * grow))
        for x, y, half in points[:last]:
            for yy, xx in itertools.product(range(math.floor(y - half), math.ceil(y + half) + 1),
                                            range(math.floor(x - half), math.ceil(x + half) + 1)):
                if math.hypot(xx - x, yy - y) <= half:
                    body.add((xx, yy))
        ends.append((points[last - 1], across, ahead))
    lit(image, body)
    for shift, ahead, key in ((-1, 0, "w"), (1, 3, "w"), (0, 5, "C")):
        x = FOOT[0] + shift
        for y in range(FOOT[1] - round(13 * grow), FOOT[1] + 1):
            if (y + frame * 2 + ahead) % 8 < 4 and {(x - 1, y), (x, y), (x + 1, y)} <= body:
                dot(image, x, y, key)
    for (x, y, _), across, ahead in ends:
        for index in range(2):
            part = (frame / 4 + ahead + index) / 2 % 1
            blob(image, x + (0 if across > 0 else -3) * part, y + 2 + (FOOT[1] + 3 - y) * part ** 1.6,
                 3 if part < 0.35 else 2 if part < 0.7 else 1)
    for across, speed, up, ahead in SPRAY:
        part = (frame / 4 + ahead) % 1
        blob(image, FOOT[0] + across + speed * part,
             FOOT[1] - 18 * grow - up * 4 * part * (1 - part) + 14 * part * part, 1 if part < 0.5 else 0)
    return image


## The first of it: the water swells in the hole before it is a spout.
SWELL = (
    "......www.......",
    "...wwwzzzww.....",
    "..wzzzzzCzzww...",
    ".wCzzwzzzwzzzw..",
    ".wzzwzzzzwzzzM..",
    "wCzzwzzwzzwzzzM.",
    "wzzzzzzwzzzzzzMM",
    "wzMzzzzzzzzMzzMw",
    ".wwMMzzzzMMMMww.",
    "...wwwMMwwwww...",
)
## How far the spout has come up in each frame of the plug's jump; the first one is the swell.
FIRST = (0.0, 0.62, 0.86, 1.0)


def swell():
    image = canvas(CELL, CELL)
    stamp(image, checked(SWELL, "SWELL"), 14, 27)
    for x, y in ((12, 24), (31, 25), (10, 30)):
        blob(image, x, y, 1)
    return image


## The cob in the air: as it will float; lying, its husk behind it; and head down to the sea.
COB_UP, COB_OVER, COB_DOWN = LOOSE, tuple("".join(column) for column in zip(*LOOSE)), LOOSE[::-1]


def jumps(frame):
    """The plug pops out of the hole: up on the first water, over, and down into the sea at the end of its cord."""
    image, water = canvas(CELL, CELL), spout(frame, FIRST[frame]) if frame else swell()
    if frame == 3:
        cord(image, CORD)
        afloat(image, SPLASH)
        over(image, water)
        return image
    rows, at, tied, sag = ((COB_UP, (13, 7), (21, 11), 2), (COB_OVER, (4, 1), (9, 9), -3),
                           (COB_DOWN, (0, 14), (9, 22), -5))[frame]
    over(image, water)
    cord(image, (NAIL, tied), sag)
    stamp(image, checked(rows, "a cob in the air"), *at)
    return image


# ---- the rag as the first blow takes it

def cloth(x0, y0, wide, tall, deep, turn, slant=0.0):
    """The checked cloth open in the air or on the water, its far left corner at x0, y0: each column up or down by
    whole pixels, as a flag, so that the check's lines stay lines. `slant` moves each row across."""
    image = canvas(CELL, CELL)
    for u, v in itertools.product(range(wide), range(tall)):
        bend = u / wide * 6.3 + turn
        shade = math.cos(bend) < -0.3
        key = ("l" if shade else "C") if u % 5 == 2 or v % 5 == 2 else ("U" if shade else "l")
        dot(image, x0 + u + round(v * slant), y0 + v + round(deep * math.sin(bend)), key)
    for y, x in itertools.product(range(1, CELL - 1), range(1, CELL - 1)):
        beside = image.alpha(x - 1, y) and image.alpha(x + 1, y) or image.alpha(x, y - 1) and image.alpha(x, y + 1)
        if beside and not image.alpha(x, y):
            dot(image, x, y, "l")
    outline(image, "n")
    for x in range(CELL):
        rows = [y for y in range(CELL) if image.alpha(x, y)]
        if x % 2 and len(rows) > 2:
            dot(image, x, rows[-1], "1")
    return image


CLOTHS = ((13, 14, 18, 13, 1.6, 0.4, 0.15), (5, 4, 19, 13, 2.0, 2.4, 0.2), (3, 17, 14, 12, 1.8, 4.4, 0.3),
          (2, 39, 18, 6, 0.9, 1.0, 0.2))
## The last of it: one corner over the water, and the ring it leaves.
LAST = (
    ".....CCCCCC......",
    "..CC........CC...",
    ".C....nnnn....C..",
    "C....nlClCnn...C.",
    "C...nCCCCClUn..C.",
    ".C...nnnnnnn..C..",
    "..CC........CC...",
    ".....CCCCCC......",
)
## The water that the blow pushes up round the plug's foot, going down.
SHOVE = (("w.wC....Cw.w", "CwwC....CwwC", ".CCw....wCz."), (".w........w.", "CwC......wC.", ".CC......Cz."),
         ("............", ".C........C.", "..CC....CC.."))


def flies(frame):
    """The first blow takes the rag and leaves the plug: the cloth goes up open, over the side and down on the sea."""
    image = canvas(CELL, CELL)
    if frame < 3:
        for x, y in ((14, 33), (17, 28), (33, 27), (36, 32), (31, 24), (19, 24))[frame:6 - frame]:
            dot(image, x, y - frame * 2, "w")
            dot(image, x, y - frame * 2 + 1, "C")
        stamp(image, SHOVE[frame], 17, 33)
    if frame == 4:
        stamp(image, checked(LAST, "LAST"), 1, 38)
        return image
    if frame == 3:
        stamp(image, ("w..................w", ".C................C.", "..CC............CC..", "....CCCCCCCCCCCC...."),
              1, 43)
    over(image, cloth(*CLOTHS[frame]))
    return image


## The rent: a raw fish, the colours of the bag's.
FISH_UP = (
    "...k...",
    "..kCk..",
    ".k8wsk.",
    ".k8kCk.",
    "k89sCk.",
    "k98Cwk.",
    "k89Cwk.",
    "k98sCk.",
    ".k8Csk.",
    ".k9sk..",
    "..k9k..",
    ".k8k8k.",
    "k98k98k",
    ".kk.kk.",
)
FISH_FLAT = (
    "....kkkk...kk.",
    "..kk8998kkk8k.",
    ".k8989899k98k.",
    "ks9k9s9s998k..",
    "kCwsCsCsCk98k.",
    ".kCCwCCsk.k98k",
    "..kkkkkk...kk.",
)
FISH_BENT = (
    ".kk........kk.",
    "k89kk....kk98k",
    "ks9k9kkkk898k.",
    "kCws9898989k..",
    ".kCwCsCsCsk...",
    "..kkCwCCkk....",
    "....kkkk......",
)
FISH_AT = ((24, 10), (19, 3), (8, 2), (3, 9), (4, 27), (4, 27))


def leaps(frame):
    """The rent, as the plug goes in: a fish that was in the hole comes out of it and lands on the boards."""
    image = canvas(CELL, CELL)
    fish = (FISH_UP, FISH_UP, FISH_FLAT, FISH_UP[::-1], FISH_FLAT, FISH_BENT)[frame]
    if frame == 0:
        over(image, swell())
    for index, (x, y) in enumerate(((16, 27), (22, 20), (19, 17), (27, 24), (12, 12), (24, 13))):
        if frame in (1, 2, 3) and (index + frame) % 2:
            dot(image, x, y + frame * 3, "w")
            dot(image, x, y + frame * 3 + 1, "C")
    if frame == 4:
        stamp(image, ("w...............w", ".C.............C.", "..CC.........CC.."), 3, 32)
    stamp(image, checked(fish, "FISH"), *FISH_AT[frame])
    return image


DECK = ("arena", "agua", "sin", "tapado", "trapo")
## The sheet, a row of cells each: what lies on the deck, the water, the plug jumps, the rag flies, the fish leaps.
ROWS = (("deck", 5), ("spout", 4), ("jumps", 4), ("flies", 5), ("leaps", 6))


def cell(row, frame):
    if row == "deck":
        return deck(DECK[frame])
    return {"spout": spout, "jumps": jumps, "flies": flies, "leaps": leaps}[row](frame)


def sheet():
    image = canvas(CELL * max(count for _, count in ROWS), CELL * len(ROWS))
    for y, (row, count) in enumerate(ROWS):
        for x in range(count):
            over(image, cell(row, x), x * CELL, y * CELL)
    return image


# ---- the raft with everything on it, as the game draws it

FRAME = (96, 64)
SPURT = (9, 12)
## The raft's lamp of `ni-un-fosforo`: its bottom centre from the raft's middle.
LAMP_AT = (-30, -16)
## Where the hole's words go, their upper edge in the middle, from the raft's middle: at sea, under the plug on its
## cord; on a beach, under the feet of the locker and the stove as well.
WORDS_AT, SHORE_WORDS_AT = (-26, 32), (-31, 48)


def lamp():
    return kit.cut(png.read_png(kit.HERE.parent / "sheets" / "farol.png"), 8, 0, 8, 12)


def art(name, index=0, width=0):
    picture = png.read_png(kit.ART / f"{name}.png")
    return kit.cut(picture, index * width, 0, width, picture.height) if width else picture


def lay(image, picture, cx, cy):
    over(image, picture, cx + CELL_AT[0] - FRAME[0] // 2, cy + CELL_AT[1] - FRAME[1] // 2)


def fitted(image, cx, cy, names, behind):
    """The fittings of RaftFittingsLook, those behind the deck or those over it."""
    for index, name, spots in ((0, "toldo", ((0, -37),)), (4, "relleno", ((0, -24),)),
                               (1, "defensas", ((-40, -5), (40, -5))), (2, "clavazon", ((-26, 13), (26, 13))),
                               (3, "tanque", ((0, 20),))):
        if name in names and (index in (0, 4)) == behind:
            piece = art("structures/raft_fittings", index, 80)
            for x, y in spots:
                kept = mirrored(piece) if x > 0 and name == "defensas" else piece
                over(image, kept, cx + x - 40, cy + y - 24)


def at_sea(image, cx, cy, hole="agua", water=None, state=0, names=balsa.ALL_FITTINGS, sail=True, stove=True, leaks=(),
           seated=(), riders=(), hung=False):
    """The raft at sea with the deck's middle at cx, cy: `hole` is a cell of the deck's row, `water` a (row, frame) over
    it, `leaks` ordinary ones from the middle, `riders` pairs of a picture and a place, `hung` the lamp of
    `ni-un-fosforo`."""
    fitted(image, cx, cy, names, True)
    if sail:
        over(image, art("structures/raft_sail", 4, 64), cx - 32, cy - 60)
    over(image, art("structures/raft", state, 96), cx - 48, cy - 32)
    fitted(image, cx, cy, names, False)
    lay(image, deck(hole), cx, cy)
    if hung:
        over(image, lamp(), cx + LAMP_AT[0] - 4, cy + LAMP_AT[1] - 12)
    for index, (x, y) in enumerate(leaks):
        over(image, art("fx/leak_spurt", index % 3, SPURT[0]), cx + x - 4, cy + y - SPURT[1])
        felo._drop(image, cx + x, cy + y)
    if sail:
        over(image, art("structures/raft_sail", 0, 64), cx - 32, cy - 60)
    if stove:
        over(image, art("structures/raft_stove", 0, 16), cx - 24, cy - 2)
    for picture, (x, y) in seated:
        over(image, picture, cx + x - 16, cy + y - 27)
    if water:
        lay(image, cell(*water), cx, cy)
    for picture, (x, y) in sorted(riders, key=lambda pair: pair[1][1]):
        over(image, picture, cx + x - 16, cy + y - 27)
    return image


def ashore(image, x, y, side, hole="arena", state=0, names=balsa.ALL_FITTINGS, work=(1, 0), drop=0, held=False,
           far=False):
    """The raft on a beach with its site's place at x, y; `work` is the side it is worked from, which the locker and
    the stove stand by (Raft.base_offset). `far`: the locker beyond the stove, for the two beaches where it would
    stand on the hole."""
    left, top = x + side * 36 - 48, y - 59 + drop * 16
    cx, cy = left + 48, top + 32
    balsa.dim(image, art("shadows/shadow_84x22"), left + 7, top + 45)
    fitted(image, cx, cy, names, True)
    over(image, art("structures/raft", state, 96), left, top)
    fitted(image, cx, cy, names, False)
    lay(image, deck(hole), cx, cy)
    if held:
        over(image, balsa.chain(), left, top)
    for foot, thing, at in sorted(stands(x, y, work, far), key=lambda each: each[0]):
        over(image, thing, at - thing.width // 2, foot - thing.height)
    return image


def stands(x, y, work, far=False):
    """The locker and the stove of a beached raft: each its foot's row, its picture and its middle."""
    across = (-work[1], work[0])
    found = []
    locker, stove = art("structures/raft_locker", 0, 24), art("structures/raft_stove", 0, 16)
    for thing, steps in ((locker, -2 if far else 1), (stove, -1)):
        found.append((y + 16 * (work[1] + across[1] * steps), thing, x + 16 * (work[0] + across[0] * steps)))
    return found


# ---- what a machine can check

def pixels(image, dx=0, dy=0):
    return {(x + dx, y + dy) for y in range(image.height) for x in range(image.width) if image.alpha(x, y)}


MOUTH = {(SLAB_AT[0] + x + CELL_AT[0], SLAB_AT[1] + y + CELL_AT[1])
         for y, row in enumerate(SLAB) for x, key in enumerate(row) if key == "d"}
## The one way a beached raft hides its hole: lying one row south of its site, with the locker on its south side.
HIDES = {(0, 1, (0, 1)), (1, 1, (1, 0))}


def covered():
    """Every look of the raft against the hole: what stands over it, and what of the raft it hides."""
    found = []
    cells = {name: pixels(deck(name), *CELL_AT) for name in DECK}
    # At sea: the stove, and the sail set, furled and in rags, are drawn after the hole.
    over_it = {"stove": pixels(art("structures/raft_stove", 0, 16), 24, 30),
               "lamp": pixels(lamp(), LAMP_AT[0] + 48 - 4, LAMP_AT[1] + 32 - 12)}
    sails = png.read_png(kit.ART / "structures" / "raft_sail.png").width // 64
    for index in range(sails):
        over_it[f"sail {index}"] = pixels(art("structures/raft_sail", index, 64), 16, -28)
    # The flag on the near west pole (RaftFlagsLook.SPOTS), whatever it is: 24x30, its foot at (3, 28).
    flags = png.read_png(kit.ART / "structures" / "raft_flags.png")
    for x, y in itertools.product(range(0, flags.width, 24), range(0, flags.height, 30)):
        over_it[f"flag {x},{y}"] = pixels(kit.cut(flags, x, y, 24, 30), 3, 15)
    for thing, there in over_it.items():
        for name in DECK:
            if len(there & cells[name]) > 4:
                found.append(f"{thing} stands on {len(there & cells[name])} px of {name}")
    # What the hole is drawn over may lose its edge, never a whole drawing.
    for name, index, x, y in (("defensa", 1, -32, 3), ("tanque", 3, 8, 28), ("relleno", 4, 8, -16),
                              ("toldo", 0, 8, -29)):
        there = pixels(art("structures/raft_fittings", index, 80), x, y)
        lost = max(len(there & cells[cell_name]) for cell_name in DECK)
        if lost > len(there) * 0.12:
            found.append(f"the hole hides {lost} of {len(there)} px of {name}")
    if pixels(balsa.chain()) & cells["arena"]:
        found.append("the hole hides the clerk's chain")
    # In the air: the plug, the rag and the fish go by the lamp, which hangs in one place ashore and at sea.
    for row, count in ROWS[1:]:
        for frame in range(count):
            if pixels(cell(row, frame), *CELL_AT) & over_it["lamp"]:
                found.append(f"{row} {frame} goes over the lamp")
    # The water passes nobody's lap and ends 6 px before the stove's tin; what runs over the boards stops at its foot.
    tin = pixels(art("structures/raft_stove", 0, 16), 30, 16)
    before, brim = min(x for x, _ in tin) - 6, FOOT[1] + POOL_AT[1] - POOL[1]
    for frame, grow in (*((frame, 1.0) for frame in range(4)), (1, FIRST[1]), (2, FIRST[2])):
        wet = pixels(spout(frame, grow))
        if wet & tin or any(x >= before and y < brim or x > LAP[0] and y < LAP[1] for x, y in wet):
            found.append(f"water {frame} at {grow} goes by a lap or on to the stove")
    # Ashore: the locker and the stove, on every side the raft can lean, lie and be worked from.
    for drop, side, work in itertools.product(range(3), (-1, 0, 1), ((1, 0), (-1, 0), (0, 1), (0, -1))):
        for foot, thing, at in stands(0, 0, work, (side, drop, work) in HIDES):
            there = pixels(thing, at - thing.width // 2 - side * 36 + 48, foot - thing.height + 59 - drop * 16)
            if there & MOUTH or len(there & cells["sin"]) > 36:
                found.append(f"ashore, side {side}, {drop} south, worked from {work}: something stands on the hole")
    return found


# ---- the boards

BLUE = dict(animales.BLUE)


def person(name="down"):
    return kit.pose(kit.person(hair="hair_1"), name)


def corner(under, hole, top=None, hour="day", state=0, names=(), who=None):
    """The raft's south-west corner with cells of the sheet, somebody standing on the boards beside it."""
    image = kit.ground("beach" if under == "beach" else "sea", 64, 66)
    cx, cy = 54, 30
    if under == "beach":
        balsa.dim(image, art("shadows/shadow_84x22"), cx - 41, cy + 13)
    over(image, art("structures/raft", state, 96), cx - 48, cy - 32)
    fitted(image, cx, cy, names, False)
    lay(image, deck(hole), cx, cy)
    if top:
        lay(image, cell(*top), cx, cy)
    if who:
        over(image, who, cx + 1 - 16, cy + 4 - 27)
    return kit.at_hour(image, hour) if hour != "day" else image


def board_things():
    """Row by row, every drawing at 4x with a person beside it."""
    man = person()
    rows = [
        [corner("beach", "arena", who=man)] + [corner("sea", name) for name in ("agua", "sin", "tapado", "trapo")]
        + [corner("sea", "tapado", state=1)],
        [corner("sea", "agua", ("spout", frame), who=man if frame == 0 else None) for frame in range(4)]
        + [corner("sea", "agua", ("spout", 1), "night"), corner("sea", "agua", ("spout", 2), "fog")],
        [corner("sea", "tapado", who=man)] + [corner("sea", "sin", ("jumps", frame)) for frame in range(4)]
        + [corner("sea", "agua", ("spout", 1))],
        [corner("sea", "trapo", who=man)] + [corner("sea", "tapado", ("flies", frame)) for frame in range(5)],
        [corner("sea", "tapado", ("leaps", frame)) for frame in range(6)],
    ]
    return kit.scaled(kit.stacked([kit.side_by_side(row, 2) for row in rows], 2), 4)


def paddling(frame=0, west=True):
    figure = animales.acting(BLUE, "row", "side", frame)
    return mirrored(figure) if west else figure


def plugging(frame=0):
    return animales.acting(BLUE, "work", "side", frame)


def crew(spots=((-12, 0), (-4, 0), (4, 0), (12, 0))):
    return [(kit.pose(sheet), at) for sheet, at in zip(felo.crew(), spots)]


def two_seated():
    """Two companions in their places, the first of them right behind the hole."""
    return [(kit.pose(kit.somebody("papo"), "crouch"), (-24, 3)),
            (kit.pose(kit.somebody("dayana"), "crouch"), (24, 3))]


def towed(image, cx, cy, hole="agua"):
    """The raft astern of a launch (CrossingTowLook): no fitting, nobody, and no water coming up."""
    for name, y, wet, tall in (("structures/raft", cy + 65, 59, 64), ("structures/launch_deck", cy, 66, 80)):
        hull = kit.cut(art(name, 0, 96), 0, 0, 96, wet)
        top = y - tall // 2
        over(image, hull, cx - 48, top)
        for x in range(cx - 40, cx + 40):
            if hull.alpha(x - cx + 48, wet - 1):
                foam = felo.FOAM[0][x % len(felo.FOAM[0])]
                dot(image, x, top + wet, foam if foam != "." else "z")
        if name.endswith("raft"):
            lay(image, kit.cut(deck(hole), 0, 0, CELL, 59 - CELL_AT[1]), cx, y)
    for x in (-1, 1):
        for shift, key in ((-1, "n"), (1, "n"), (0, "t")):
            line(image, cx + 7 * x + shift, cy + 28, cx + 24 * x + shift, cy + 47, key)
    return image


LEAKS = ((-24, -8), (-8, 8), (-8, -8))


def board_rafts():
    """The hole on every raft there is, at 3x."""
    def sea(**how):
        return at_sea(kit.ground("sea", 130, 112), 65, 68, **how)

    def sand(side, x, **how):
        return ashore(kit.ground("beach", 130, 112), x, 84, side, **how)
    four, two = crew(), two_seated()
    rows = [
        [sea(hole="tapado", names=(), sail=False, stove=False), sea(hole="trapo", state=1, hung=True),
         sea(water=("spout", 0), state=2, sail=False), sea(water=("spout", 1), names=("clavazon",), sail=False)],
        [sea(water=("spout", 2), leaks=LEAKS, riders=four), sea(water=("spout", 3), riders=[(paddling(), (-26, 0))]),
         sea(water=("spout", 0), seated=two, riders=[(plugging(), (-32, 12))]),
         sea(water=("jumps", 1), hole="sin", seated=two, riders=four[2:])],
        [sand(-1, 100, work=(-1, 0)), sand(1, 30, hole="trapo"), sand(0, 65, work=(0, -1), held=True, hole="tapado"),
         sand(1, 30, drop=1, far=True)],
    ]
    boards = [kit.side_by_side(row, 2) for row in rows]
    last = [towed(kit.ground("sea", 130, 170), 65, 46), towed(kit.ground("sea", 130, 170), 65, 46, "trapo")]
    night = towed(kit.ground("sea", 130, 170), 65, 46)
    night = kit.at_hour(night, "night")
    felo.dark(night, [(65, 46, 96)])
    fog = kit.at_hour(at_sea(kit.ground("sea", 130, 170), 65, 98, water=("spout", 1), riders=four), "fog")
    boards.append(kit.side_by_side([*last, night, fog], 2))
    return kit.scaled(kit.stacked(boards, 2), 3)


def screen(hour, row="", press="", **how):
    """A whole 640x360 screen in the middle of a crossing, under the game's own HUD: `row` is the line, `press` the
    hole's words."""
    view, (cx, cy) = kit.ground("sea", 640, 360), felo.RAFT_AT
    at_sea(view, cx, cy, **how)
    if hour != "day":
        view = kit.at_hour(view, hour)
    if hour == "night":
        felo.dark(view, [(cx, cy, 96)])
    for capture, pieces in felo.NIGHT_HUD if hour == "night" else animales.SEA_HUD:
        whole = png.read_png(kit.CAPTURES / f"{capture}.png")
        for x, y, width, height in pieces:
            over(view, kit.cut(whole, x, y, width, height), x, y)
    # One drop for each open leak beside the raft's chip, as BodyTells has them (LeakMarks, 5x6 and 2 px apart).
    for index in range((how.get("hole", "agua") in ("agua", "sin")) + len(how.get("leaks", ()))):
        felo._drop(view, 141 + index * 7, 91)
    if row:
        rows = balsa.rows_of(row, 330)
        wide = max(map(balsa.width, rows)) + 8
        balsa.plate(view, 320 - wide // 2, animales.ROW_TOP, wide, balsa.ROW * len(rows))
        for index, text in enumerate(rows):
            balsa.written(view, text, 320 - balsa.width(text) // 2, animales.ROW_TOP + index * balsa.ROW)
    if press:
        balsa.prompt(view, f"{balsa.KEY} {press}", cx + WORDS_AT[0], cy + WORDS_AT[1])
    return view


def screens():
    popped = screen("day", "¡Saltó el tapón! ¡Al hueco!", "Tapar el hueco de siempre", water=("spout", 0),
                    leaks=((24, -8),), riders=crew())
    alone = screen("day", "Tapaste el hueco y había un pescao adentro. Eso es renta.", hole="tapado",
                   water=("leaps", 2), riders=[(person(), (-6, 4))], names=(), sail=False, stove=False)
    night = screen("night", "¡El hueco otra vez! Ya es de la familia.", water=("spout", 1), leaks=LEAKS[1:2],
                   riders=[(paddling(west=False), (26, 0))] + crew()[1:3])
    fog = screen("fog", "El golpe se llevó el trapo. El próximo se lleva el tapón.", hole="tapado",
                 water=("flies", 1), riders=[(paddling(west=False), (26, 0))])
    beach = balsa.cleared(png.read_png(kit.CAPTURES / f"{balsa.ISLAND}.png"))
    ashore(beach, *balsa.RAFT_AT, 1, hole="arena")
    stander = (186, 932)
    balsa.stand(beach, plugging(), *stander)
    view = balsa.finish(beach, "day")
    corner_x, corner_y = balsa.VIEW[:2]
    balsa.goal(view, "Zarpa pa'l norte")
    middle = (balsa.RAFT_AT[0] + 36 - corner_x, balsa.RAFT_AT[1] - 27 - corner_y)
    balsa.prompt(view, f"{balsa.KEY} Meterle un trapo al hueco", middle[0] + SHORE_WORDS_AT[0],
                 middle[1] + SHORE_WORDS_AT[1])
    return {"dia": popped, "pescao": alone, "noche": night, "neblina": fog, "playa": view}


def main():
    image = sheet()
    kit.write(image, "hueco_balsa")
    kit.write(board_things(), "medidas_hueco_cosas", kit.BOARDS)
    kit.write(board_rafts(), "medidas_hueco_balsas", kit.BOARDS)
    for name, view in screens().items():
        kit.write(kit.scaled(view, 2), f"medidas_hueco_pantalla_{name}", kit.BOARDS)
    # Water has no outline and a cord never has one.
    found = kit.problems(image, ("n", "k", "p"), "hueco_balsa", tuple("wCzMlWb61")) + covered()
    for problem in found:
        print(problem)
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
