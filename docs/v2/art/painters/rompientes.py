"""Paints the breakers of the crossing that slides to one side, and the water they throw at a hull and at a swimmer
(openspec change mas-letra-chiquita; docs/v2/art/mas-letra-chiquita.md is the builder's page); and in
docs/v2/art/data/crossing_rompientes.txt what names the sheet in the game.

Usage: python3 -I docs/v2/art/painters/rompientes.py
"""
import functools
import math
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, mirrored, noise, over, soft_noise, stamp  # noqa: E402

CELL_W, CELL_H = 48, 32
## The row of a cell where a crest meets the water in front of it.
FOOT = 23
FRAMES = ("rises", "curls", "falls", "lace")
PIECES = ("point", "run", "tail")


def _shape(piece, x):
    """How much of the crest there is at column x (0 none, 1 whole), and how far its foot is from FOOT there. The ends
    are blunt, so that pieces laid STEP_PX apart, less than their width, are one crest and not a row of hills."""
    if piece == "point":
        # The end toward the raft: it trails back up the sea, so the crest has a corner there and no cut end.
        share = max(0.0, min(1.0, (x - 1) / 17)) ** 0.75 * max(0.0, min(1.0, (48 - x) / 10)) ** 0.35
        bow = -8 * max(0.0, 1 - x / 20) ** 1.7 + 1.2 * math.sin(max(0.0, x - 12) / 36 * math.pi)
    elif piece == "run":
        share = max(0.0, min(1.0, (x + 1) / 10, (48 - x) / 10)) ** 0.35 * (0.86 + 0.1 * math.sin((x + 6) / 7))
        bow = 1.6 * math.sin((x - 4) / 20 * math.pi)
    else:
        share = max(0.0, min(1.0, (x + 1) / 12, (48 - x) / 12)) ** 0.4 * (0.58 + 0.08 * math.sin(x / 6))
        bow = 1.4 * math.sin((x - 8) / 17 * math.pi)
    return max(0.0, share), bow


def _rises(art, piece, salt):
    """The sea lifts: a dark slope with the light along its back, and no foot, or it would be a thing that floats."""
    for x in range(CELL_W):
        share, bow = _shape(piece, x)
        # Its top is rounded once, or its slope would come out in teeth.
        # The first piece's back is a little uneven, or it is a plank.
        uneven = 1.4 * math.sin((x + 2) / 6.5) if piece == "point" else 0.0
        foot, top = FOOT + round(bow), round(FOOT + bow - (8 + uneven) * share)
        tall = foot - top
        if tall < 2:
            continue
        lit = soft_noise(x, 0, 6, salt)
        dot(art, x, top, "z" if tall > 4 and lit > 0.45 else "M")
        dot(art, x, top + 1, "M" if tall > 6 and lit > 0.45 else "L")
        for y in range(top + 2, foot):
            left = foot - y
            if left > 1 or soft_noise(x, y, 5, salt + 1) > 0.45:
                dot(art, x, y, "7" if y < top + 4 and tall > 5 and lit < 0.72 else "J")


def _curls(art, piece, salt):
    """The lip goes white and hangs over its own face."""
    for x in range(CELL_W):
        share, bow = _shape(piece, x)
        foot = FOOT + round(bow)
        top = round(FOOT + bow - 15 * share + 2.4 * soft_noise(x, 0, 8, salt) - 1.2)
        tall = foot - top
        if tall < 2:
            continue
        # The lip hangs in lobes, longer where it is about to fall.
        lobe = abs(math.sin((x + 5 * soft_noise(x, 1, 9, salt)) / 9.0 * math.pi))
        lip = max(1, round((2.2 + 3.6 * lobe) * share))
        if tall > 4:
            dot(art, x, top - 1, "M" if soft_noise(x, 2, 4, salt) > 0.4 else "L")
        for y in range(top, foot):
            down, left = y - top, foot - y
            if down < lip:
                key = "w" if down < lip - 1 - (lip > 4) or lip == 1 else "C"
            elif down < lip + 2:
                key = "7"
            else:
                # The face, drawn up into the lip: thin strokes that lean with it.
                stroke = x + left // 2
                key = "L" if stroke % 5 == 0 and noise(stroke // 5, salt + 7) > 0.35 else "J"
            dot(art, x, y, key)
        if soft_noise(x, 3, 4, salt + 3) > 0.5 and tall > 3:
            dot(art, x, foot, "z")


## The throw of the first piece's bank, the best of twenty-four looked at: it is seen in every crest.
BANK = 914
## The ends of a fallen piece, from the body out (mirrored for the left): the last row lies on the foot. They come
## apart in flat shreds with the sea between them: cut straight a piece with no neighbour is a block, and drawn out
## to a point it is a beast with a tail.
SHREDS = {
    ("point", 1): (
        ".........",
        "ww.......",
        "wwwC.....",
        "wwwwwC...",
        "CwwwC..wC",
        "wCwwwwC..",
        "CwwC..CC.",
        ".zCCz....",
    ),
    ("run", 0): (
        "w........",
        "ww.......",
        "wwwC.....",
        "wwwwwC...",
        "wCwww..C.",
        "wwwCwwC..",
        "CCwwC..wC",
        ".zCCz....",
    ),
    ("run", 1): (
        "w........",
        "wC.......",
        "wwwC.....",
        "wwww..C..",
        "wwwwwC...",
        "CwCww..wC",
        "wwwCwwC..",
        ".CCCz....",
    ),
    ("tail", 0): (
        ".........",
        ".........",
        "w........",
        "wwwC..C..",
        "wwwwwC...",
        "wCwwC..wC",
        "CwwCwC...",
        ".CCz.....",
    ),
    ("tail", 1): (
        ".........",
        ".........",
        "wC.......",
        "wwwwC....",
        "wwwC..wC.",
        "CwwwwwC..",
        "wwwC...Cz",
        ".zCCz....",
    ),
}
SHRED_W = 9


def _falls(art, piece, salt):
    """The crest come down: a low bank of foam that boils over in one or two places, drops over those, and the back
    of the wave still showing behind it. The end by the raft is blunt here: with the tail of the other frames the
    whole of it is a white beast. Every other end comes apart in SHREDS."""
    salt = BANK if piece == "point" else salt
    for x in range(CELL_W):
        share, bow = _shape(piece, x)
        if piece == "point":
            share = max(share, min(1.0, x / 8) ** 0.5 * 0.85)
            bow = bow * 0.4 + 1.5 * math.sin((x + 3) / 9)
        foot = FOOT + round(bow)
        end = SHREDS.get((piece, int(x > CELL_W // 2)))
        out = min(x, CELL_W - 1 - x)
        if end and out < SHRED_W:
            for up, row in enumerate(reversed(end)):
                if row[SHRED_W - 1 - out] != ".":
                    dot(art, x, foot - up, row[SHRED_W - 1 - out])
            continue
        if share < 0.12:
            continue
        # The back sinks before the body ends, or it is cut there.
        sinks = min(1.0, (CELL_W - SHRED_W - x) / 6, 1.0 if piece == "point" else (x - SHRED_W + 1) / 6)
        back = round(FOOT + bow - 10 * share * sinks)
        for y in range(back, foot - 2):
            dot(art, x, y, "M" if y == back and soft_noise(x, 0, 5, salt + 20) > 0.45 else "L" if y < back + 2 else "J")
        boil = max(0.0, soft_noise(x, 1, 13, salt + 21) - 0.35) / 0.65
        tall = (4.5 + 9.0 * boil + 2.2 * soft_noise(x, 2, 3, salt + 22) + 1.2 * noise(x, salt + 23)) * share
        low = foot + round(1.6 * soft_noise(x, 3, 6, salt + 24))
        top = foot - round(tall)
        for y in range(top, low):
            # Churned: the hollows between the heaps are a tone down, and all of its foot.
            swirl = soft_noise(x - y, y * 2.4, 5, salt + 25)
            deep = (y - top) / max(1, low - top)
            hollow = swirl > 0.72 - 0.14 * deep and y > top + 1
            dot(art, x, y, "C" if hollow or y >= low - 1 or (deep > 0.62 and swirl > 0.42) else "w")
        lit = "z" if soft_noise(x, 6, 5, salt + 27) > 0.5 else "J"
        dot(art, x, low, "s" if soft_noise(x, 5, 4, salt + 26) > 0.62 else lit)
        for up in range(2, 8):
            if boil > 0.3 and noise(x, up, salt + 28) > 0.86 + 0.012 * up:
                dot(art, x, top - up, "w" if up < 5 else "C")


## The throws of the dice that left the best three skins, out of sixteen each looked at.
LACE = {"point": 1150, "run": 2300, "tail": 2850}


def _lace(art, piece, _salt):
    """What is left lying on the water: a skin of foam worn through in long flat holes of every size, that comes apart
    at its edges. The holes keep no order: rings in a row are a chain, and crossings in a row a rope."""
    salt, body = LACE[piece], set()
    for y in range(CELL_H):
        for x in range(CELL_W):
            share, bow = _shape(piece, x)
            share *= min(1.0, (x + 2) / 9, (CELL_W + 1 - x) / 9)
            up = FOOT + bow - y - 0.5
            high = (6.0 * soft_noise(x, 0, 9, salt + 40) + 3.6) * share
            low = (4.2 * soft_noise(x, 1, 7, salt + 41) + 0.4) * share
            if share > 0.1 and -low <= up <= high:
                body.add((x, y))
    holes = []
    for index in range(400):
        rx, ry = 1.4 + 6.0 * noise(index // 9, index % 9, salt + 42) ** 1.6, 0.6 + 0.8 * noise(index, salt + 43)
        x, y = noise(index, salt + 44) * CELL_W, FOOT - 9 + 13 * noise(index, salt + 45)
        if all(((x - ox) / (rx + ow + 1.2)) ** 2 + ((y - oy) / (ry + oh + 0.8)) ** 2 > 1 for ox, oy, ow, oh in holes):
            holes.append((x, y, rx, ry))
    for hx, hy, rx, ry in holes:
        body -= {(x, y) for x, y in body if ((x + 0.5 - hx) / rx) ** 2 + ((y + 0.5 - hy) / ry) ** 2 < 1}
    for x, y in body:
        beside = sum((x + dx, y + dy) in body for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        if beside:
            dot(art, x, y, "w" if beside == 4 else "C" if beside > 1 else "z")


DRAW = {"rises": _rises, "curls": _curls, "falls": _falls, "lace": _lace}


def piece(name, frame):
    art = canvas(CELL_W, CELL_H)
    DRAW[frame](art, name, 100 * (1 + PIECES.index(name)))
    return art


# ---- what they throw at a hull and at a swimmer (drawn for breakers to the right; mirrored for the left)

HULL_W, HULL_H, HULL_FRAMES = 24, 48, 3
## The column of the hull's cell that stands on the hull's side, and the row on the hull's middle.
HULL_SIDE, HULL_MIDDLE = 8, 26
SWIM_W, SWIM_H, SWIM_FRAMES = 32, 16, 3
## The point of the swimmer's cell that stands on the middle of the swimmer's own ring.
SWIM_AT = (15, 7)

# (its foot, degrees from upright with less than 0 in over the planks, how long and how thick): jets of every size from
# the bow to the stern, none like the next, or a row of them is a row of teeth.
JETS = ((11, 14, 22, 7, 1.7), (9, 18, -30, 10, 2.1), (12, 22, 34, 6, 1.6), (10, 28, -16, 16, 3.0),
        (13, 31, 24, 10, 2.2), (9, 35, -46, 9, 1.9), (11, 39, 6, 8, 2.0), (9, 44, -32, 13, 2.7), (13, 45, 30, 7, 1.8))


def _skirt(frame):
    """The foam that lies along the side: in heaps, never a band of one width."""
    body = set()
    for y in range(8, HULL_H - 1):
        heap = max(0.0, _heap(y) - 0.22) * min(1.0, (y - 6) / 7, (HULL_H - y) / 5)
        left = HULL_SIDE + 2 - round((1.5, 3.0)[frame] * soft_noise(y, 2, 4, 901))
        for x in range(left, left + round((9.0, 11.0)[frame] * heap)):
            body.add((x, y))
    return body


def _heap(y):
    return soft_noise(y, 1, 7, 900)


def hull_spray(frame):
    """The crest meets the side, goes up and in over it in jets, and falls back in flecks."""
    if frame == 2:
        return _fallen()
    art = canvas(HULL_W, HULL_H)
    body = _skirt(frame)
    for x, y in body:
        beside = sum((x + dx, y + dy) in body for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
        shade = (x + 1, y) not in body or (x, y + 1) not in body
        dot(art, x, y, "z" if beside < 2 else "C" if shade else "w")
    grown = (0.45, 1.0)[frame]
    for x, y, lean, tall, thick in JETS:
        way = (math.sin(math.radians(lean)), -math.cos(math.radians(lean)))
        for step in range(round(tall * grown * 2)):
            share = step / (tall * grown * 2)
            wide = max(0.6, thick * (0.75 + 0.25 * grown) * (1 - share) ** 0.7)
            for across in range(-3, 4):
                if abs(across) <= wide:
                    key = "C" if across > wide - 1.1 and wide > 1 else "w"
                    dot(art, round(x + way[0] * step / 2 + across), round(y + way[1] * step / 2), key)
        # The drops off its tip, higher and farther in.
        for off, key in ((2.5, "w"), (5.0, "C")) if frame == 1 else ():
            reach = tall + off
            if noise(x, y, 970 + int(off)) > 0.3:
                dot(art, round(x + way[0] * reach), round(y + way[1] * reach), key)
    return art


## What the water falls back in: flecks along the side, where the foam was heaped, and drops farther out.
FLECKS = (("wwC", ".Cz"), (".wC", "wwC", ".Cz"), ("CwC", ".zC"), ("ww", "Cz"), ("Cw", ".C"), ("CwC",), ("wC",), ("Cz",))
DROPS = (("w", "C"), ("C", "z"), ("C",), ("w",))
FLECK_COUNT, DROP_COUNT = 22, 13
## The throw that left the best of twenty-four falls looked at.
FALL = 6110


def _fallen():
    """Loose water on its way down. No fleck is wider or taller than 3 px, touches another or starts right under one:
    joined they are boxes and letters."""
    art, laid = canvas(HULL_W, HULL_H), []

    def lay(rows, x, y, gap):
        wide, tall = len(rows[0]), len(rows)
        if x + wide > HULL_W or y + tall > HULL_H - 1:
            return
        for ox, oy, owide, otall in laid:
            beside = x < ox + owide + gap and ox < x + wide + gap
            if beside and y < oy + otall + gap and oy < y + tall + gap or ox == x and abs(oy - y) < 7:
                return
        laid.append((x, y, wide, tall))
        stamp(art, rows, x, y)
    for index in range(400):
        y = round(10 + 36 * noise(index, FALL + 1))
        if len(laid) < FLECK_COUNT and noise(index, FALL + 4) <= (_heap(y) - 0.2) * 1.5:
            x = round(HULL_SIDE - 1 + (2 + 7 * _heap(y)) * noise(index, FALL))
            lay(FLECKS[int(noise(index, FALL + 2) ** 1.3 * len(FLECKS))], x, y, 1)
    for index in range(400):
        out, down = noise(index, FALL + 6), noise(index, FALL + 8)
        if len(laid) < FLECK_COUNT + DROP_COUNT:
            # A few come down on the planks; the farther from the side, the lower the rest are.
            aboard = (3 + 3 * noise(index, FALL + 7), 14 + 30 * down)
            x, y = aboard if out < 0.16 else (13 + 9 * out, 8 + 34 * down + 4 * out)
            lay(DROPS[int(noise(index, FALL + 9) * len(DROPS))], round(x), round(y), 2)
    return art


# Round a swimmer: the crest comes up beside the head on its own side, goes by under the chin and leaves its lace. The
# head and the shoulders stand over row SWIM_AT[1], in columns 8 to 21: no frame has anything there, for it is drawn
# over them and a face in the foam is somebody going under.
ROUND = (
    (
        "................................",
        "................................",
        "..........................w.....",
        "........................w.......",
        "........................zCz..w..",
        ".......................CwwwCz...",
        ".......................wwwwwwCz.",
        "......................CwwwwwwwCz",
        ".....zz..............zwwwCwwwCCz",
        "....zCCz.....zCzzCCCwwwwCCCwCz..",
        "......zzCCzzCwwwwwwwwwCCz.zz....",
        ".........zzCCCCwCCCCCzz.........",
        "...............zzz..............",
        "................................",
        "................................",
        "................................",
    ),
    (
        "...........................w....",
        "................................",
        "...w........................w...",
        ".........................C......",
        ".....w.................zwwC..w..",
        ".......C...............CwwwC....",
        "...zwwCz..............zwwwwwC...",
        "..CwwwwCz.............CwwwwwwCz.",
        ".zwwwwCwwCz..z.....zCwwwwwCwwwCz",
        "..zCwCCwwwwCzCwCz.CwwwwwCCwwCCz.",
        "....zz.zCCwwwwwwCwwwwwCCz.zz....",
        ".........zzCCz.zCwwCCz..........",
        "...............zzz..............",
        "................................",
        "................................",
        "................................",
    ),
    (
        "................................",
        "................................",
        "................................",
        "................................",
        "................................",
        "................................",
        "......................z.........",
        "...z.................zCCz.......",
        "..zCCz..............CC..CCz.....",
        ".zC..CCz.........zCCC.....z.....",
        "..CC...zCCz...zCCwC..zCCCz......",
        "...zCCCwwC.CCCC..CCwCCz.........",
        ".......zCCz..zCCwCCz............",
        "...........zCCz.................",
        "................................",
        "................................",
    ),
)


def swim_wash(frame):
    art = canvas(SWIM_W, SWIM_H)
    stamp(art, ROUND[frame], 0, 0)
    return art


## Where the hull's and the swimmer's cells start in the sheet.
HULL_AT, WASH_AT = (0, CELL_H * len(PIECES)), (HULL_W * HULL_FRAMES, CELL_H * len(PIECES))


def sheet():
    out = canvas(CELL_W * len(FRAMES), CELL_H * len(PIECES) + HULL_H)
    for row, name in enumerate(PIECES):
        for column, frame in enumerate(FRAMES):
            over(out, piece(name, frame), column * CELL_W, row * CELL_H)
    for frame in range(HULL_FRAMES):
        over(out, hull_spray(frame), HULL_AT[0] + frame * HULL_W, HULL_AT[1])
    for frame in range(SWIM_FRAMES):
        over(out, swim_wash(frame), WASH_AT[0] + frame * SWIM_W, WASH_AT[1])
    return out


# ---- the rule that lays them (whole numbers, so that a builder's code finds the same)

ROW_PX, ROWS = 38, 10
STEP_PX, COLUMNS = 34, 10
## Hundredths of a second: what each frame lasts, how much later the next piece of a crest breaks, and how often a
## row breaks again.
LASTS = (50, 35, 45, 90)
PEEL = 18
PERIOD = 320
SALT = 0x90A
## The row of the screen where the crossing's sea begins, and what each frame of the thrown water lasts.
TOP = 4
THROWN = (14, 18, 24)


def mix32(value):
    """TerrainArt.mix32 of the game."""
    mixed = value & 0xFFFFFFFF
    mixed ^= mixed >> 16
    mixed = mixed * 0x85EBCA6B & 0xFFFFFFFF
    mixed ^= mixed >> 13
    mixed = mixed * 0xC2B2AE35 & 0xFFFFFFFF
    return mixed ^ mixed >> 16


def shown(now):
    """The pieces on the sea at `now` (hundredths of a second), north to south: (px out from the edge, foot's y down
    the sea, piece, frame)."""
    found = []
    for row in range(ROWS):
        place = mix32(SALT + row)
        for column in range(COLUMNS):
            since = now + PERIOD + (row * 5 % 8) * PERIOD // 8 + place % 40 - column * PEEL
            wave, age = divmod(since, PERIOD)
            dice = mix32(place ^ wave)
            own = mix32(dice ^ column * 0x9E3779B1)
            if column and own % 100 >= (85 if column < 3 else 55):
                continue
            frame = 0
            while frame < len(LASTS) and age >= LASTS[frame]:
                age -= LASTS[frame]
                frame += 1
            if frame == len(LASTS):
                # Where they begin the lace lies until the next one rises: a row is never without its end.
                if column:
                    continue
                frame -= 1
            slant = (dice >> 8) % 7 - 3
            out = (dice >> 12) % 13 + column * STEP_PX
            y = row * ROW_PX + (dice >> 20) % 17 + column * slant + (own >> 8) % 3
            name = "point" if not column else "tail" if own >> 12 & 1 or column > 4 else "run"
            if frame == 3:
                name = PIECES[(own >> 14) % 3]
            found.append((out, y, name, FRAMES[frame]))
    return sorted(found, key=lambda one: (one[1], one[0]))


def lay(view, now, edge, side=1, top=TOP, glow=(1.0, 1.0, 1.0)):
    """The breakers of `now` on a view of the sea: `edge` is the x where they begin, `side` 1 to the right."""
    for out, y, name, frame in shown(now):
        art = tinted(piece(name, frame), glow)
        if side < 0:
            art = mirrored(art)
        over(view, art, edge + out if side > 0 else edge - out - CELL_W, top + y - FOOT)
    return view


# ---- the boards (pictures for people; nothing below goes into the game)
#
# captures/rompientes_*.png are layers of solo crossings of the game of 2026-12-22, run in a copy of the project with
# the breakers drawn by the rule above: the open sea ("mar"); what the crossing draws over it, with the panels already
# on it by day; "_oscuro", the dark away from light; "_encima", the panels, with the rain under them in the squall. The
# three of the fog are whole pieces of screen, with the round of the change (5 and 4 tiles) and the marks over the fog,
# which the board draws again whole.

NIGHT, SQUALL, DAY = kit.HOURS["night"], (0.7, 0.72, 0.8), (1.0, 1.0, 1.0)
## The breakers' own light at night, on top of the night's tint; it may pass 1, as a node's `modulate` may.
MOONLIT = (1.62, 1.57, 1.35)
VIEW_W, VIEW_H, DECK = 640, 360, (320, 180)
## The raft's drawn hull from the deck's middle: left, top, right, bottom.
RAFT = (-42, -22, 42, 30)


@functools.lru_cache(maxsize=None)
def capture(name):
    """A layer of a screen of the game: the open sea ("mar"), or what a crossing draws over it."""
    return png.read_png(kit.CAPTURES / f"rompientes_{name}.png")


def tinted(image, tint):
    if tint == DAY:
        return image
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = image.get(x, y)
            if a:
                out.set(x, y, tuple(min(255, round(v * t)) for v, t in zip((r, g, b), tint)) + (a,))
    return out


def veiled(image, top):
    """`top` laid over the picture, its half-clear pixels mixed: the light, the dark, the rain and the panels."""
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = top.get(x, y)
            if a:
                under = image.get(x, y)
                image.set(x, y, tuple(round((v * a + u * (255 - a)) / 255) for v, u in zip((r, g, b), under)) + (255,))
    return image


def thrown(now, late=0):
    """Which frame of the thrown water shows at `now`, or -1: once a second, with the toll."""
    age = (now + late) % 100
    for frame, lasts in enumerate(THROWN):
        if age < lasts:
            return frame
        age -= lasts
    return -1


def at_hull(view, frame, side, glow=DAY, ride=0):
    """The thrown water on the raft's side."""
    if frame < 0:
        return view
    art, y = tinted(hull_spray(frame), glow), DECK[1] + (RAFT[1] + RAFT[3]) // 2 + ride - HULL_MIDDLE
    if side > 0:
        return over(view, art, DECK[0] + RAFT[2] - HULL_SIDE, y)
    return over(view, mirrored(art), DECK[0] + RAFT[0] + HULL_SIDE - HULL_W, y)


def screen(name, now, position, side, hour="day", ride=0):
    """A whole 640x360 view with the raft `position` tiles off its line. The order is the game's: sea, breakers, what
    the crossing draws, the thrown water, the night, the weather, the panels."""
    tint = {"day": DAY, "night": NIGHT, "squall": SQUALL}[hour]
    glow = tuple(t * m for t, m in zip(tint, MOONLIT)) if hour == "night" else tint
    view = lay(tinted(capture("mar"), tint).copy(), now, round(DECK[0] + (side * 7 - position) * 16), side, glow=glow)
    veiled(view, tinted(capture(name), tint))
    if side * position >= 5:
        at_hull(view, thrown(now), side, glow, ride)
    if hour == "night":
        veiled(view, capture(name + "_oscuro"))
    if hour != "day":
        veiled(view, capture(name + "_encima"))
    return view


def pieces_board():
    """Every drawing at 4x on the sea: the three pieces of crest in their four frames, with a rock, a fin and the raft
    with its rider for size; under them the first piece at night, inside the raft's circle and outside it."""
    day = kit.cut(capture("mar"), 0, 100, 396, 112).copy()
    for row in range(len(PIECES)):
        for column, frame in enumerate(FRAMES):
            over(day, piece(PIECES[row], frame), 6 + column * 58, 4 + row * 34)
    for name, box, x, y in (("linea", (270, 150, 92, 62), 252, 46), ("linea", (365, 168, 18, 20), 369, 72),
                            ("dentro", (254, 92, 38, 32), 290, 8)):
        veiled(day, _placed(kit.cut(capture(name), *box), 396, 112, x, y))
    glow = tuple(t * m for t, m in zip(NIGHT, MOONLIT))
    dark = tinted(kit.cut(capture("mar"), 0, 100, 396, 40), NIGHT).copy()
    for half in range(2):
        for column, frame in enumerate(FRAMES):
            over(dark, tinted(piece("point", frame), glow), 2 + half * 198 + column * 49, 4)
    for y in range(dark.height):
        for x in range(198, dark.width):
            r, g, b, _ = dark.get(x, y)
            dark.set(x, y, (round(r * 0.55), round(g * 0.55), round(b * 0.55 + 8 * 0.45), 255))
    return kit.scaled(kit.stacked([day, dark], 1), 4)


def _placed(image, width, height, x, y):
    return over(png.blank(width, height), image, x, y)


def moments_board():
    """The breakers' strip four times, a second and three tenths apart, at 2x: a crest keeps its row while it lasts,
    each breaks outward from the raft's end, and no two rows are at the same moment."""
    cells = []
    for now in (600, 730, 860, 990):
        view = lay(capture("mar").copy(), now, DECK[0] + 7 * 16)
        cells.append(kit.cut(view, 442 - 28, 4, 198, 336))
    return kit.scaled(kit.side_by_side(cells, 2), 2)


def thrown_board():
    """At 4x, the three frames of the water thrown at the hull and then the raft between two of them; the same at
    night; and the three frames round a swimmer beyond the line."""
    rows = []
    for name, position, hour, x, now in (("dentro", 5.6, "day", 330, 600), ("noche_dentro", -5.7, "night", 212, 600)):
        cells = []
        for frame in (0, 14, 32, 60):
            side = 1 if position > 0 else -1
            cells.append(kit.cut(screen(name, now + frame, position, side, hour, int(hour == "night")), x, 140, 98, 84))
        rows.append(kit.side_by_side(cells, 2))
    cells = []
    for frame in range(SWIM_FRAMES + 1):
        view = screen("nada", 1500 + frame * 20, 4.9, 1)
        if frame < SWIM_FRAMES:
            over(view, swim_wash(frame), RING[0] - SWIM_AT[0], RING[1] - SWIM_AT[1])
        cells.append(kit.cut(view, 338, 158, 98, 72))
    rows.append(kit.side_by_side(cells, 2))
    return kit.scaled(kit.stacked(rows, 2), 4)


def beside_board():
    """The white things of the sea side by side at 3x: the swell that comes, the last crossing's shore, a rock and its
    ring, something falling in, the wake, a fin, and the breakers."""
    sea = kit.ART / "sea"
    view = kit.cut(capture("mar"), 0, 40, 528, 128).copy()
    lay(view, 730, 352, top=-60)
    over(view, kit.cut(png.read_png(sea / "golpe_de_mar.png"), 0, 0, 48, 96), 8, 16)
    over(view, kit.cut(png.read_png(kit.SHEETS / "costa.png"), 80, 0, 112, 24), 72, 24)
    veiled(view, _placed(kit.cut(capture("dentro"), 254, 92, 38, 32), view.width, view.height, 204, 18))
    over(view, kit.cut(png.read_png(sea / "salpicon.png"), 48, 0, 48, 36), 104, 74)
    over(view, kit.cut(png.read_png(sea / "wake_stern.png"), 0, 0, 32, 24), 206, 82)
    veiled(view, _placed(kit.cut(capture("linea"), 365, 168, 18, 20), view.width, view.height, 280, 54))
    return kit.scaled(view, 3)


SCREENS = {
    "linea": (601, 0.0, 1, "day", 1), "izquierda": (631, -2.5, -1, "day", 1), "dentro": (622, 5.6, 1, "day", 0),
    "nada": (665, 5.5, 1, "day", 0), "noche": (1600, 3.0, 1, "night", 0), "lancha": (1550, -3.0, 1, "night", 0),
    "noche_dentro": (622, -5.7, -1, "night", 1), "turbonada": (1400, -2.0, -1, "squall", 0),
}
## The middle of the swimmer's own ring in the "nada" screen.
RING = (387, 203)


def whole(name):
    view = screen(name, *SCREENS[name])
    if name == "nada" and thrown(SCREENS[name][0], 50) >= 0:
        over(view, swim_wash(thrown(SCREENS[name][0], 50)), RING[0] - SWIM_AT[0], RING[1] - SWIM_AT[1])
    return view


## The lookout's mark over the fog: how wide each of its rows is, from the top, two pixels high each; and the middle of
## the first row of the two that stand in the captures of the bow.
MARK_ROWS, MARKS_AT = (7, 5, 3, 1), ((104, 44), (168, 64))
## HudStyle.SUN and OUTLINE.
SUN, OUTLINE = (251, 242, 54), (34, 32, 52)


def mark(view, at, light=DAY):
    """An arrowhead pointing down the lane, the middle of its first row at `at`. Without its last row it is a cup."""
    for key, grown in ((OUTLINE, 1), (SUN, 0)):
        colour = tuple(min(255, round(v * t)) for v, t in zip(key, light)) + (255,)
        for row, wide in enumerate(MARK_ROWS):
            for y in range(at[1] + row * 2 - grown, at[1] + row * 2 + 2 + grown):
                for x in range(at[0] - wide // 2 - grown, at[0] + wide // 2 + 1 + grown):
                    view.set(x, y, colour)
    return view


def fog_board():
    """The sea by a heading with fog, at 2x: alone, with a rock that is heard and half seen; with a friend at the
    bow, by day and at night, with the marks over the fog's edge."""
    cells = [capture("neblina_solo")]
    # The tint of a fog of the game, and at night the hour's and the light of the breakers' own with it.
    fog = (0.9, 0.93, 0.97)
    for name, light in (("proa", fog), ("noche", tuple(f * n * m for f, n, m in zip(fog, NIGHT, MOONLIT)))):
        view = capture("neblina_" + name).copy()
        for at in MARKS_AT:
            mark(view, at, light)
        cells.append(view)
    return kit.scaled(kit.side_by_side(cells, 4), 2)


def boards():
    kit.write(pieces_board(), "rompientes_piezas", kit.BOARDS)
    kit.write(moments_board(), "rompientes_momentos", kit.BOARDS)
    kit.write(beside_board(), "rompientes_al_lado", kit.BOARDS)
    kit.write(thrown_board(), "rompientes_salpicon", kit.BOARDS)
    kit.write(fog_board(), "rompientes_neblina", kit.BOARDS)
    for name in ("linea", "dentro", "noche"):
        kit.write(kit.scaled(whole(name), 2), "rompientes_pantalla_" + name, kit.BOARDS)
    rows = (("izquierda", "turbonada"), ("lancha", "noche_dentro"))
    kit.write(kit.stacked([kit.side_by_side([whole(name) for name in row], 4) for row in rows]),
              "rompientes_pantallas", kit.BOARDS)


## What names the sheet in the game: a node of the crossing, as every sheet of sea/ is on one.
IN_THE_CROSSING = """; The breakers' nodes, for game/scenes/crossing/crossing.tscn. The lines with a ; stay out.

; 1. After the last [ext_resource]:
[ext_resource type="Script" path="res://scenes/crossing/crossing_breakers_look.gd" id="46_breakers"]
[ext_resource type="Texture2D" path="res://assets/art/sea/rompientes.png" id="47_rompientes"]

; 2. After the last [node]:
[node name="Breakers" type="Node2D" parent="." groups=["art_view"]]
z_index = -37
z_as_relative = false
script = ExtResource("46_breakers")
texture = ExtResource("47_rompientes")

[node name="AtTheHull" type="Node2D" parent="Breakers"]
z_index = -17
z_as_relative = false

[node name="RoundSwimmers" type="Node2D" parent="Breakers"]
z_index = 1
z_as_relative = false
"""


def main():
    art = sheet()
    # Nothing here has an outline: it is all water and foam.
    found = kit.problems(art, (), "rompientes")
    if found:
        raise SystemExit("\n".join(found[:20]))
    kit.write(art, "rompientes")
    (kit.OUT / "data").mkdir(parents=True, exist_ok=True)
    (kit.OUT / "data" / "crossing_rompientes.txt").write_text(IN_THE_CROSSING, encoding="utf-8", newline="\n")
    boards()
    return 0


if __name__ == "__main__":
    sys.exit(main())
