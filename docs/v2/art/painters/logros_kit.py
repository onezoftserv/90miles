"""What the painters of the 27 achievement pictures ("los logros") share: one stamp, one night, one hand.

A picture is a png.Image of 64x64 in palette letters (tools/art/paint.py KEYS). A painter's module (logros_a.py to
logros_f.py) holds a dictionary LOGROS, and logros.py puts whatever modules there are together:

    from logros_kit import *

    def won():
        back = sky("noon", 42)                  # flat bands down to the horizon, and the sea under it
        thing = layer()                         # a clear 64x64: draw on it, then give it its line
        polygon(thing, [...], "R"); lit(thing, "R", "m", "r"); outline(thing, "k")
        return stamped(back, thing)             # on its paper; what is in `thing` may cross the edge

    def asleep():                               # not won yet: another picture, at night, with nobody in it
        back = night(40)
        dark = layer(); ...                     # shapes in NIGHT's three blues
        warm = layer(); ...                     # the one thing that keeps its light
        halo(back, 30, 20, 12); gleam(back, 30, 44, 60)
        return stamped(back, dark, warm, asleep=True)

    def small(cell):                            # the row of Recuerdos: draw on a clear 22x16; its sky is laid under it
        stamp(cell, (...), 3, 2)                # and its own shape, all dark, is the not-won one

    LOGROS = {"by_raft": Logro("noon", won, asleep, "day", small)}

Look at it while you work (8 times, then 64 px, then 32 px as a store makes it, on the store's dark):

    python3 -I docs/v2/art/painters/logros.py --look by_raft --to <folder>

and paint all of it with `python3 -I docs/v2/art/painters/logros.py`; `check` refuses what breaks the house rules
(the list is over that function). Standard library only; the same run always writes the same bytes.

What there is, to choose from (boards of it: python3 -I docs/v2/art/painters/logros_kit.py <folder>):
- shapes      layer, curve, blob, tone (paint inside), stroke, lit (the volume), inside, slid (a lean), cut_at, put, and
              paint.py's own: rect, line, ellipse, polygon, stamp, outline, over, dot, key_at, recoloured, mirrored
- the stamp   sky, bands, cloud, dashes, foam, drop, stamped (crosses=False keeps everything inside the paper)
- the night   night, halo, gleam, moonlit, dimmed, stamped(..., asleep=True)
- people      head (its chin on even x and y), arm (sleeve, forearm and hand under one outline), hand, neck, limb, finger,
              yarey (the straw hat); swimmer (a dolphin, a shark, a tail), rope
- to see it   look, shown, shrunk, mean_light, check

The hand, so that five painters are one:
- Silhouette first, `lit` for the volume (light top left, shade bottom right), `outline(im, "k")` on whatever acts,
  "n" on what stays a step behind, nothing on water and sky. Inside a thing, part it with its own darker tone.
- Lay one outlined layer over another (over(a, b)) and the lines between them come by themselves.
- People come from `head` (sizes "big", 26 px wide, and "mid", 18) and `arm`. A picture has one size of head. A "mid" one
  has no white in its eyes; dark skins get no white eyes at all but the soft one the kit gives.
- At 32 px every two pixels are one, in pairs from column and row 0: a detail under 2x2 is only texture, a line of 1 px goes
  grey, and a pupil, a knot or a gap counts only if it fills a pair (even column and row first). Look at the 32 before
  the 64: what is a face at 64 may be a skull, a mask or an ape at 32.
- A won one is about 130 to 160 light (mean_light), so its night may be 65 to 80: most of it "n", the middle blue only
  behind the shape that has to be read, and the lit thing small or not white all through. At night every outline is "n".
"""
import collections
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it also puts tools/art on the path)
import png  # noqa: E402
import vitrina  # noqa: E402
from paint import (KEY_OF, KEYS, RGBA, canvas, dot, ellipse, key_at, line, mirrored, noise, outline, over,  # noqa: E402,F401
                   polygon, recoloured, rect, stamp)

N = 64            # the source; Steam's 256 is this, four times as large
EDGE = 3          # the paper on each side, teeth included: the window is 58x58
TIMES = 4
PAGE = (0x17, 0x1a, 0x21, 255)   # the store's dark
ORDER = ("first_run by_raft last_island landing companion favours shark driven_off dolphins turtle almendron no_animal "
         "stamp scenes every_cay ways_off never_caught endings neighbours dailies album runs every_oficio landings "
         "every_companion stood_up caught").split()

## sky: the name in SKIES of the won one's sky (neighbours in ORDER never share one); won, asleep: no arguments, a
## stamped 64x64; mood: the small one's sky in SMALL_SKIES; small: draws on the clear 22x16 it is given.
Logro = collections.namedtuple("Logro", "sky won asleep mood small")


# ---- shapes

def layer():
    return canvas(N, N)


def curve(points, closed=True, steps=10):
    """A smooth line through the points (Catmull-Rom); a point given twice in a row is a corner."""
    pts, out, n = list(points), [], len(points)
    for i in range(n if closed else n - 1):
        p1, p2 = pts[i], pts[(i + 1) % n]
        if p1 == p2:
            continue
        p0 = pts[(i - 1) % n] if closed or i else p1
        p3 = pts[(i + 2) % n] if closed or i + 2 < n else p2
        for s in range(steps):
            t = s / steps
            out.append(tuple(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)
                             for a, b, c, d in zip(p0, p1, p2, p3)))
    if not closed:
        out.append(tuple(pts[-1]))
    return out


def blob(points, key, im=None):
    """A smooth closed shape, on a layer of its own or on `im`."""
    im = im or layer()
    polygon(im, curve(points), key)
    return im


def tone(im, points, key, only=None):
    """Paints a smooth shape inside what is drawn already (`only`: over these keys and no other)."""
    top = blob(points, key, canvas(im.width, im.height))
    for y in range(im.height):
        for x in range(im.width):
            if top.alpha(x, y) and im.alpha(x, y) and (only is None or key_at(im, x, y) in only):
                dot(im, x, y, key)
    return im


def inside(base, top, x=0, y=0):
    """Lays `top` on `base` only where `base` is drawn."""
    for yy in range(top.height):
        for xx in range(top.width):
            if top.alpha(xx, yy) and 0 <= x + xx < base.width and 0 <= y + yy < base.height and base.alpha(x + xx, y + yy):
                base.set(x + xx, y + yy, top.get(xx, yy))
    return base


def stroke(im, points, key, wide=1, closed=False):
    """A smooth line of `wide` px through the points."""
    pts = curve(points, closed)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(1, int(max(abs(x1 - x0), abs(y1 - y0)) * 3))
        for i in range(n + 1):
            x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
            if wide == 1:
                dot(im, math.floor(x), math.floor(y), key)
            else:
                ellipse(im, x, y, wide / 2, wide / 2, key)
    return im


def lit(im, base, light=None, dark=None, deep=1, glow=1):
    """The volume of a flat shape: its `base` pixels near the lower right edge turn `dark` (`deep` px of them), those
    near the upper left one `light` (`glow` px). Do it before outline()."""
    mask = [[key_at(im, x, y) == base for x in range(im.width)] for y in range(im.height)]
    solid = [[im.alpha(x, y) > 0 for x in range(im.width)] for y in range(im.height)]

    def out(x, y):
        return not (0 <= x < im.width and 0 <= y < im.height) or not solid[y][x]
    for y in range(im.height):
        for x in range(im.width):
            if not mask[y][x]:
                continue
            if dark and any(out(x + d, y) or out(x, y + d) for d in range(1, deep + 1)):
                dot(im, x, y, dark)
            elif light and any(out(x - d, y) or out(x, y - d) for d in range(1, glow + 1)):
                dot(im, x, y, light)
    return im


def put(im, top, x, y):
    """`top` with its hold (see `head` and `hand`) at x, y; a picture without one is laid by its middle."""
    hx, hy = HOLDS.get((top.width, top.height), (top.width // 2, top.height // 2))
    return over(im, top, x - hx, y - hy)


def cut_at(im, y):
    """Nothing of the picture from row y down: what stands in the sea or behind the paper's lower edge."""
    for yy in range(max(0, y), im.height):
        for x in range(im.width):
            im.set(x, yy, (0, 0, 0, 0))
    return im


def slid(im, rise, every):
    """The picture leaning: every `every` columns it goes `rise` px down. A tilt with no turned pixels."""
    out = canvas(im.width, im.height)
    for x in range(im.width):
        down = (x - im.width // 2) // every * rise
        for y in range(im.height):
            if im.alpha(x, y) and 0 <= y + down < im.height:
                out.set(x, y + down, im.get(x, y))
    return out


# ---- the paper

def paper(asleep=False):
    """The stamp's paper with nothing in its window: eight teeth a side, the notches the palette's dark."""
    body, shade, cut = ("i", "i", "i") if asleep else ("1", "4", "t")
    im = canvas(N, N, "n")
    for y in range(N):
        for x in range(N):
            side = min(x, y, N - 1 - x, N - 1 - y)
            if side >= EDGE:
                im.set(x, y, (0, 0, 0, 0))
                continue
            low = x >= N - EDGE or y >= N - EDGE
            along = [t % 8 for t, deep in ((x, min(y, N - 1 - y)), (y, min(x, N - 1 - x))) if deep == side]
            if any((side == 0 and 2 <= t <= 5) or (side == 1 and 3 <= t <= 4) for t in along):
                continue
            dot(im, x, y, cut if low and side == 0 else shade if low else body)
    return im


def stamped(back, *things, asleep=False, crosses=True):
    """The finished stamp: `back` in the window, the paper round it, and then the things, which may cross the paper.
    crosses=False keeps them all in the window; crosses=1 lets only the last one out, crosses=2 the last two."""
    im = canvas(N, N, "n")
    held = len(things) if crosses is False else 0 if crosses is True else max(0, len(things) - crosses)
    over(im, back)
    for thing in things[:held]:
        over(im, thing)
    over(im, paper(asleep))
    for thing in things[held:]:
        over(im, thing)
    return im


# ---- skies

## Bands from the top to the horizon (key, share), then the ground's or the sea's from the horizon down.
SKIES = {
    "noon": ((("c", 5), ("z", 5), ("C", 3)), (("K", 2), ("L", 3), ("M", 4))),
    "turquoise": ((("M", 2), ("X", 4), ("x", 5), ("C", 2)), (("L", 3), ("N", 3), ("X", 3))),
    "morning": ((("z", 6), ("C", 4), ("w", 2)), (("L", 2), ("M", 3), ("X", 3))),
    "dawn": ((("m", 3), ("2", 2), ("4", 5), ("1", 4)), (("L", 2), ("M", 3), ("x", 2))),
    "early": ((("C", 5), ("1", 4), ("4", 2)), (("9", 2), ("M", 2), ("x", 2))),
    "orange": ((("o", 3), ("T", 6), ("4", 5)), (("B", 1), ("9", 3), ("8", 3))),
    "afternoon": ((("c", 3), ("z", 4), ("4", 4), ("T", 3)), (("u", 2), ("K", 3), ("L", 3))),
    "sunset": ((("i", 3), ("P", 4), ("R", 5), ("o", 5), ("T", 2)), (("7", 2), ("u", 3), ("K", 4))),
    "dusk": ((("n", 3), ("i", 4), ("P", 4), ("m", 3)), (("n", 2), ("7", 3), ("u", 3))),
    "party": ((("n", 5), ("i", 6), ("P", 3)), (("n", 2), ("i", 3))),
    "storm": ((("d", 2), ("a", 3), ("s", 7), ("C", 2)), (("7", 2), ("u", 3), ("8", 4))),
    "grey": ((("a", 3), ("s", 5), ("C", 4)), (("8", 2), ("9", 3), ("s", 2))),
    "yellow": ((("y", 7), ("W", 3)), (("X", 2), ("N", 3), ("L", 2))),
    "cream": ((("S", 5), ("W", 7)), (("X", 2), ("L", 4))),
    "leaf": ((("g", 8), ("y", 4)), (("G", 3),)),
    "office": ((("e", 9), ("G", 1)), (("v", 4),)),
    "pink": ((("m", 9), ("2", 3)), (("R", 3),)),
    "rose": ((("R", 8), ("m", 5)), (("r", 3),)),
    "magenta": ((("P", 1), ("m", 11)), (("P", 3),)),
}


def bands(im, rows, top, foot):
    """Flat bands of (key, share) that fill the rows from `top` to `foot`."""
    whole, y, run = sum(share for _, share in rows), top, 0
    for key, share in rows:
        run += share
        low = top + round((foot - top) * run / whole)
        rect(im, 0, y, im.width, low - y, key)
        y = low
    return im


def sky(name, horizon=42):
    """The back of a won one: sky down to `horizon`, then its sea or its floor. horizon=64 is all sky."""
    im = layer()
    high, low = SKIES[name]
    bands(im, high, 0, horizon)
    bands(im, low, horizon, N)
    return im


CLOUD = ("....www.......", "..wwwwwww.ww..", ".wwwwwwwwwwww.", "CwwwwCCwwwwwwC", ".CCCCCCCCCCCC.")


def cloud(im, x, y, light="w", dark="C"):
    stamp(im, [row.replace("w", light).replace("C", dark) for row in CLOUD], x, y)


# ---- water

def dashes(im, rows):
    """Flat glints of light on water: (x, y, length, key)."""
    for x, y, long, key in rows:
        rect(im, x, y, long, 1, key)
    return im


def foam(im, tops, foot, keys=("w", "x", "C")):
    """A bank of foam: `tops` is a smooth line of (x, y) along its crest, `foot` the row it ends at. White on top, a
    turquoise lip under it, then the colour of the water it stands on, "" for nothing. The crest is scalloped."""
    crest = curve(tops, closed=False, steps=24)
    for x in range(im.width):
        near = min(crest, key=lambda p: abs(p[0] - x - 0.5))
        if abs(near[0] - x - 0.5) > 1.2:
            continue
        top = round(near[1] + (0, -1, -1, 0, 1, 0)[x % 6])
        for y in range(top, foot):
            deep = y - top
            key = keys[0] if deep < 3 + (x // 3) % 2 else keys[1] if deep < 5 + (x // 2) % 2 else keys[2]
            if key:
                dot(im, x, y, key)
    return im


DROP = (".z.", ".z.", "zcL", "wcL", ".L.")
DROP_BIG = ("..z..", "..z..", ".zcc.", "zwccL", "zwcLL", "zccLL", ".LLL.")


def drop(im, x, y, big=False, line_key="k"):
    """A drop of water with its top left at x, y (3x5, or 5x7), long and pointed above: a squat one is a cut diamond."""
    one = canvas(9, 10)
    stamp(one, DROP_BIG if big else DROP, 1, 1)
    if line_key:
        outline(one, line_key)
    return over(im, one, x - 1, y - 1)


# ---- the night

## The three blues: what is near and dark, the air, and what the light touches. The paper is "i".
NIGHT = ("n", "7", "8")


def night(horizon=40, sea=True, floor="7", stars=True):
    """The back of a not-won one: the deep blue above, the middle one down to the horizon and on the sea (or a `floor`
    key; floor="n" is black water). What stands on it is "n" with the moon on its edge (moonlit), so it reads by its shape."""
    im = canvas(N, N, "n")
    if horizon > 0:
        rect(im, 0, round(horizon * 0.7), N, N, "7")
    if stars:
        for x, y in ((9, 6), (22, 11), (37, 5), (52, 9), (45, 15), (14, 17), (30, 19)):
            if y < horizon * 0.7 - 1:
                dot(im, x, y, "9")
    if horizon < N:
        rect(im, 0, horizon, N, N - horizon, floor)
    if sea and horizon < N:
        rect(im, 0, horizon, N, 1, "8")
        for y in range(horizon + 3, N, 3):
            for x in range((y * 7) % 9 - 4, N, 9):
                if noise(x, y, 31) > 0.45:
                    rect(im, x, y, 3 + int(noise(x, y, 5) * 5), 1, "7" if floor == "n" else "8" if noise(x, y, 8) > 0.4 else "n")
    return im


UP = {"n": "7", "7": "8", "8": "9", "i": "8", "k": "n"}


def halo(im, cx, cy, radius, squash=1.0):
    """What stands near the light is one blue lighter, with a hard edge (no gradient)."""
    for y in range(im.height):
        for x in range(im.width):
            if (x + 0.5 - cx) ** 2 + ((y + 0.5 - cy) / squash) ** 2 <= radius ** 2:
                key = key_at(im, x, y)
                if key in UP:
                    dot(im, x, y, UP[key])
    return im


def gleam(im, cx, top, foot, wide=9, keys=("y", "o"), salt=1):
    """The light's road on the water: broken dashes under it, every other row, wider as they come nearer."""
    for i, y in enumerate(range(top, foot, 2)):
        long = max(2, round(wide * (0.45 + 0.55 * (y - top) / max(1, foot - top - 1)) * (0.6 + 0.4 * noise(i, salt))))
        shift = round((noise(i, salt, 3) - 0.5) * 3)
        rect(im, round(cx - long / 2) + shift, y, long, 1, keys[0] if i % 3 != 2 else keys[1])
    return im


def dimmed(im, ramp="n78", cuts=(90, 170)):
    """A won drawing's own shape in the night's blues, by its lightness: for a thing that waits in the dark."""
    out = canvas(im.width, im.height)
    for y in range(im.height):
        for x in range(im.width):
            if im.alpha(x, y):
                dot(out, x, y, ramp[sum(1 for cut in cuts if light_of(im.get(x, y)) > cut)])
    return out


def moonlit(im, key="8", sides=((-1, 0), (0, -1))):
    """The moon on the upper left edge of a dark shape, so that it stands off the night."""
    source = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            if source.alpha(x, y) and any(0 <= x + a < im.width and 0 <= y + b < im.height and not source.alpha(x + a, y + b)
                                          for a, b in sides):
                dot(im, x, y, key)
    return im


# ---- people

## light, base, shade, deep (ears, nose, folds), line (mouth, lids), and the white of an eye.
SKINS = {
    "clara": ("1", "T", "2", "3", "b", "w"),
    "triguena": ("T", "t", "6", "3", "b", "w"),
    "canela": ("t", "3", "B", "b", "p", "1"),
    "negra": ("3", "B", "b", "p", "n", "4"),
}
BLUSH = {"clara": "2", "triguena": "2", "canela": "", "negra": ""}
## light, base, shade of a head of hair.
HAIRS = {
    "black": ("i", "n", "n"), "brown": ("B", "b", "p"), "chestnut": ("t", "B", "b"), "fair": ("W", "t", "h"),
    "grey": ("C", "s", "a"), "white": ("w", "C", "s"), "red": ("o", "3", "b"),
}
## In a face: A light, S base, D shade, E deep. The chin's middle is the hold.
FACES = {
    "big": (
        ".......SSSSSSSSSSSS.......",
        ".....SSSSSSSSSSSSSSSS.....",
        "....SSSSSSSSSSSSSSSSSS....",
        "...SSSSSSSSSSSSSSSSSSSD...",
        "...SSAASSSSSSSSSSSSSSSD...",
        "..SSAAASSSSSSSSSSSSSSSDD..",
        "..SSAASSSSSSSSSSSSSSSSDD..",
        "..SSASSSSSSSSSSSSSSSSSDD..",
        ".SSSSSSSSSSSSSSSSSSSSSDDD.",
        "SSESSSSSSSSSSSSSSSSSSSDEDD",
        "SEESSSSSSSSSSSSSSSSSSSDEED",
        "SSESSSSSSSSSSSSSSSSSSSDEDD",
        ".SSSSSSSSSSSSSSSSSSSSSDDD.",
        "..SSSSSSSSSSSSSSSSSSSDDD..",
        "..SSSSSSSSSSSSSSSSSDDD..",
        "...SSSSSSSSSSSSSSSSSDDD...",
        "...SSSSSSSSSSSSSSSSSDDD...",
        "....SSSSSSSSSSSSSSSDDD....",
        ".....SSSSSSSSSSSSDDDD.....",
        ".......DDDDDDDDDDDD.......",
    ),
    "mid": (
        ".....SSSSSSSS.....",
        "...SSSSSSSSSSSS...",
        "..SSSSSSSSSSSSSD..",
        "..SAASSSSSSSSSSD..",
        "..SASSSSSSSSSSSD..",
        ".SSSSSSSSSSSSSSDD.",
        "SESSSSSSSSSSSSSDED",
        "SESSSSSSSSSSSSSDED",
        ".SSSSSSSSSSSSSSDD.",
        "..SSSSSSSSSSSSDD..",
        "..SSSSSSSSSSSSDD..",
        "...SSSSSSSSSSDD...",
        ".....DDDDDDDD.....",
    ),
}
## Where the features go on each size: the row and the columns the two eyes start at, the nose, the mouth (its middle).
SPOTS = {"big": dict(eyes=(8, 5, 16), brows=5, nose=(12, 11), mouth=(13, 14), cheeks=(13, 3, 19)),
         "mid": dict(eyes=(6, 3, 11), brows=3, nose=(8, 8), mouth=(9, 9), cheeks=(9, 2, 13))}
## L line, W white, K pupil, D the lid's skin, E deep, S skin. Two rows of a pupil at least: at 32 px it is one dot. The
## "mid" ones have no white: at 32 px a white with a dark dot in it is a socket, and the face a skull.
EYES = {
    "big": {
        "open": (".LLL.", "LWKKL", ".WKK.", ".WKK."),
        "half": ("DDDDD", "LLLLL", ".WKK.", ".DDD."),
        "up": ("WKKW.", "WKKW.", ".LLL."),
        "laugh": (".LLL.", "LLLLL", "L...L"),
        "shut": ("L...L", "LLLLL", ".LLL."),
        "wide": (".LLL.", "LWWWL", "LWKKL", "LWKKL", ".WWW."),
        "": (".....",),
    },
    "mid": {
        "open": (".KK.", ".KK.", ".KK."),
        "half": ("DDDD", "KKKK", ".KK."),
        "up": (".KK.", ".KK.", "...."),
        "laugh": (".KK.", "KKKK", "K..K"),
        "shut": ("K..K", "KKKK", ".KK."),
        "wide": ("WWWW", "WKKW", "WKKW"),
        "": ("....",),
    },
}
## No teeth and no lips in any of them: a line, or a red mouth. They start at the row of SPOTS. A smile's ends are one pair
## of rows higher than its middle, or at 32 px it is a straight line, and the face cross.
MOUTHS = {
    "big": {
        "smile": ("LL....LL", ".LLLLLL.", "..LLLL.."),
        "half": ("......LL", ".LLLLLL."),
        "flat": ("......", "LLLLLL", "DDDDDD"),
        "grin": ("LLLLLLLLLL", ".LppppppL.", "..LRRRRL..", "...LLLL..."),
        "oh": (".LL.", "LppL", ".LL."),
        "tongue": ("LL....L.", ".LLLLLL.", "...RR...", "...RR..."),
        "": (),
    },
    "mid": {
        "smile": ("L....L", ".LLLL."),
        "half": ("....LL", ".LLLL."),
        "flat": ("....", "LLLL"),
        "grin": ("......", "LRRRRL", ".LRRL."),
        "oh": ("..", "LL", "LL"),
        "tongue": ("....", "LLLL", ".RR."),
        "": (),
    },
}
NOSES = {"big": {"": ("DD", ".D"), "large": (".SDD", "ASSD", ".EE.")}, "mid": {"": ("D",), "large": ("SD", "DD")}}
HEAD_BOX = {"big": (44, 44), "mid": (34, 34)}
## Where a head is held: the row of the chin, and the column that makes both pupils a whole pixel at 32 px when x is EVEN.
HOLDS = {(44, 44): (22, 39), (34, 34): (16, 30)}


def head(skin="canela", hair="short", hue="black", eyes="open", mouth="smile", look=0, turn=0, nose="", brows="calm",
         size="big", blush=True, moustache="", old=False, ears=True):
    """Somebody's head, outlined, looking out of the picture. Lay it with put(im, head(...), x, y): x, y is the chin, and
    both are even, so that eyes, brows and mouth are whole at 32 px (a turn is 2 or -2 for the same reason).

    skin: SKINS. hair: "short", "curls", "afro", "parted", "bun", "long", "bald", "" (a hat goes on). hue: HAIRS.
    eyes: open, half, up, laugh, shut, wide, "" (glasses go on). look: -1 or 1 moves the pupils to a side. turn: -2 to 2 turns the face to a side
    (the features move and the far ear goes). mouth: smile, half, flat, grin, oh, tongue, "". nose: "" or "large".
    brows: calm, up, sad, "". moustache: a hue of HAIRS. old: the folds of a face that has laughed a lot. ears=False for one with something pulled
    down over them: round ears beside a dark face and two raised fists were read as a toy monkey."""
    ramp = dict(zip("ASDELW", SKINS[skin]), K="n", R="R", p="p")
    wide, tall = HEAD_BOX[size]
    im, face = canvas(wide, tall), canvas(wide, tall)
    rows, spot = FACES[size], SPOTS[size]
    x0, y0 = HOLDS[(wide, tall)][0] - (13 if size == "big" else 8), HOLDS[(wide, tall)][1] - len(rows) + 1

    def keyed(shape):
        return ["".join("." if c == "." else ramp[c] for c in row) for row in shape]
    middle = len(rows[0]) / 2
    for dy, row in enumerate(rows):
        for dx, c in enumerate(row):
            side = dx + 0.5 - middle
            ear = abs(side) > middle - 2
            if c == "." or (ear and not ears) or (ear and turn >= 2 and side > 0) or (ear and turn <= -2 and side < 0):
                continue
            dot(face, x0 + dx, y0 + dy, ramp[c])
    light, base, shade = HAIRS[hue]
    _hair(im, face, hair, light, base, shade, x0, y0, middle, size)
    top, left, right = spot["eyes"]
    shape = EYES[size][eyes]
    for n, column in enumerate((left, right)):
        rows_of = keyed(shape)
        one = canvas(8, 8)
        stamp(one, [r if look >= 0 or eyes in ("laugh", "shut") else r[::-1] for r in rows_of], 0, 0)
        if size == "mid" and look and eyes in ("open", "half"):
            column += look
        if look == 0 and n == 1 and eyes in ("open", "half"):
            one = canvas(8, 8)
            stamp(one, [r[::-1] for r in rows_of], 0, 0)
        over(face, one, x0 + column + turn, y0 + top - (1 if eyes == "wide" else 0))
    if brows:
        long = 5 if size == "big" else 4
        for n, column in enumerate((left, right)):
            for i in range(long):
                inner = i if n else long - 1 - i          # how far from the middle of the face
                lift = {"calm": 0, "up": 1, "sad": 1 if inner < 2 else 0}[brows]
                dot(face, x0 + column + i + turn, y0 + spot["brows"] - lift, shade if hue not in ("white", "grey") else base)
                if size == "big" and 0 < i < 4:
                    dot(face, x0 + column + i + turn, y0 + spot["brows"] + 1 - lift, shade if hue not in ("white", "grey") else base)
    n = keyed(NOSES[size][nose])
    stamp(face, n, x0 + spot["nose"][0] + turn - (1 if nose else 0), y0 + spot["nose"][1] - (1 if nose else 0))
    if blush and BLUSH[skin]:
        row, a, b = spot["cheeks"]
        for c in (a, b):
            rect(face, x0 + c + turn, y0 + row, 3 if size == "big" else 2, 2 if size == "big" else 1, BLUSH[skin])
    if old:
        for column, step in ((left, -1), (right + len(shape[0]) - 1, 1)):
            for dy in (0, 2):
                dot(face, x0 + column + turn + step, y0 + top + 1 + dy, ramp["E"])
            dot(face, x0 + column + turn + (3 if step < 0 else -3) + step, y0 + spot["mouth"][1], ramp["E"])
    m = keyed(MOUTHS[size][mouth])
    if m:
        stamp(face, m, x0 + spot["mouth"][0] - len(m[0]) // 2 + turn, y0 + spot["mouth"][1])
    if moustache:
        a, b, c = HAIRS[moustache]
        rows_of = ("..bbb..bbb..", ".bbbbbbbbbb.", "bbc......ccb") if size == "big" else (".bbbbbb.", "bbbbbbbc")
        shift = y0 + spot["mouth"][1] - (2 if size == "big" else 0)
        stamp(face, ["".join({"b": b, "c": c, ".": "."}[ch] for ch in r) for r in rows_of],
              x0 + spot["mouth"][0] - len(rows_of[0]) // 2 + turn, shift)
    over(im, face)
    _fringe(im, hair, light, base, shade, x0, y0, middle, size)
    return outline(im, "k")


def _hair(im, face, hair, light, base, shade, x0, y0, middle, size):
    """What of the hair is behind the face."""
    k = 1.0 if size == "big" else 0.68
    cx = x0 + middle
    if hair == "afro":
        ellipse(im, cx, y0 + 5 * k, 16 * k, 13 * k, base)
        for a in range(0, 360, 24):
            ellipse(im, cx + math.cos(math.radians(a)) * 14.5 * k, y0 + 5 * k + math.sin(math.radians(a)) * 11.5 * k, 2.6 * k, 2.4 * k, base)
        for dx, dy in ((-9, -4), (-5, -7), (0, -6), (-12, 1), (5, -4)):
            rect(im, round(cx + dx * k), round(y0 + dy * k), 3 if k == 1 else 2, 1, light)
    elif hair == "long":
        polygon(im, curve([(cx - 13 * k, y0 + 4 * k), (cx - 8 * k, y0 - 4 * k), (cx + 8 * k, y0 - 4 * k), (cx + 13 * k, y0 + 4 * k),
                           (cx + 15 * k, y0 + 21 * k), (cx + 15 * k, y0 + 21 * k), (cx - 15 * k, y0 + 21 * k), (cx - 15 * k, y0 + 21 * k)]), base)
        for dx in (-13, 12):
            rect(im, round(cx + dx * k), round(y0 + 7 * k), 1, round(11 * k), light if dx < 0 else shade)
    elif hair == "bun":
        ellipse(im, cx + 1, y0 - 5 * k, 5.5 * k, 5 * k, base)
        rect(im, round(cx - 2 * k), round(y0 - 8 * k), round(3 * k), 1, light)


def _fringe(im, hair, light, base, shade, x0, y0, middle, size):
    """What of the hair is in front of the face, by the shape of its lower edge."""
    k = 1.0 if size == "big" else 0.68
    cx = x0 + middle
    top = canvas(im.width, im.height)
    half = middle - 1
    if hair in ("short", "bun", "long", "parted", "afro", "curls"):
        lift = {"short": 3, "bun": 2, "long": 4, "parted": 4, "afro": 2, "curls": 5}[hair]
        polygon(top, curve([(cx - half, y0 + 8 * k), (cx - half - 0.6, y0 + 3 * k), (cx - half * 0.6, y0 - lift * k), (cx, y0 - (lift + 1) * k),
                            (cx + half * 0.6, y0 - lift * k), (cx + half + 0.6, y0 + 3 * k), (cx + half, y0 + 8 * k), (cx + half, y0 + 8 * k),
                            (cx + half - 2 * k, y0 + 4 * k), (cx + half * 0.5, y0 + 2.6 * k), (cx, y0 + 2.4 * k), (cx - half * 0.5, y0 + 2.6 * k),
                            (cx - half + 2 * k, y0 + 4 * k), (cx - half, y0 + 8 * k)]), base)
        if hair == "curls":
            for i in range(9):
                a = math.radians(190 + i * 20)
                ellipse(top, cx + math.cos(a) * half, y0 + 3 * k + math.sin(a) * 7.5 * k, 3.4 * k, 3.2 * k, base)
            for i in range(5):
                ellipse(top, cx - half * 0.7 + i * half * 0.35, y0 + 2.6 * k, 2.2 * k, 2.2 * k, base)
        if hair in ("parted", "long"):
            tone(top, [(cx - half, y0 + 3 * k), (cx - half * 0.6, y0 - lift * k), (cx - 2 * k, y0 - lift * k), (cx - 5 * k, y0), (cx - 8 * k, y0 + 3 * k)], light)
            line(top, round(cx - 3 * k), round(y0 - lift * k), round(cx - 5 * k), round(y0 + 2 * k), shade)
        elif hair in ("short", "bun"):
            tone(top, [(cx - half * 0.8, y0 + 1 * k), (cx - half * 0.4, y0 - lift * k), (cx + 1, y0 - (lift + 1) * k), (cx - 2 * k, y0 - 1 * k)], light)
        elif hair == "curls":
            for dx, dy in ((-7, 0), (-3, -3), (2, -4), (-10, 3), (6, -1), (-1, 1)):
                stamp(top, (light * 2, "." + light) if k == 1 else (light,), math.floor(cx + dx * k), round(y0 + dy * k))
        lit(top, base, None, shade)
    elif hair == "bald":
        for side in (-1, 1):
            blob([(cx + side * half, y0 + 4 * k), (cx + side * (half + 1.6), y0 + 6 * k), (cx + side * (half + 1), y0 + 10 * k), (cx + side * (half - 1), y0 + 9 * k)],
                 base if side < 0 else shade, top)
    elif hair == "rolos":
        polygon(top, curve([(cx - half, y0 + 7 * k), (cx - half, y0 + 1 * k), (cx - half * 0.5, y0 - 3 * k), (cx + half * 0.5, y0 - 3 * k),
                            (cx + half, y0 + 1 * k), (cx + half, y0 + 7 * k), (cx + half, y0 + 7 * k), (cx + half * 0.6, y0 + 2 * k),
                            (cx - half * 0.6, y0 + 2 * k)]), base)
        # rows of curlers, parted by a dark violet: black between them would swallow them at 32 px
        wide, tall = (7, 5) if size == "big" else (5, 4)
        for many, lift in ((2, -9 * k), (3, -4 * k)):
            for i in range(many):
                x = round(cx + (i - (many - 1) / 2) * (wide + 1) - wide / 2)
                y = round(y0 + lift + (1 if many == 3 and i != 1 else 0))
                rect(top, x - 1, y - 1, wide + 2, tall + 2, "p"); rect(top, x, y, wide, tall, "m"); rect(top, x, y, wide, 1, "1")
                rect(top, x, y + tall - 1, wide, 1, "P")
        for side in (-1, 1):
            wide, tall = (5, 7) if size == "big" else (4, 5)
            x, y = round(cx + side * (half + 0.5) - wide * 0.55), round(y0 + 2 * k)
            rect(top, x - 1, y - 1, wide + 2, tall + 2, "p"); rect(top, x, y, wide, tall, "m"); rect(top, x, y, 1, tall, "1")
            rect(top, x + wide - 1, y, 1, tall, "P")
    over(im, top)


def yarey(cx, brim, half=18, tall=10, keys="W4Z6", band=("B", "b"), line_key="k"):
    """The guano-palm hat of the fields, on a layer of its own: its crown pinched at the top, its brim a little loose at the
    edge. `brim` is the row of the brim's middle, `half` half its width. On a "big" head half=18, on a "mid" one 12. A plain
    round crown with a red band is somebody else's hat: keep the pinch, and keep the band off red. Set it high on the head, so
    that a strip of forehead shows between the brim and the eyes."""
    shine, light, dark, low = keys
    im = layer()
    ellipse(im, cx, brim, half, max(2.0, half / 6), light)
    ellipse(im, cx + half / 6, brim + 1, half * 0.84, max(1.4, half / 9), dark)
    ellipse(im, cx + half / 4, brim + 1.6, half * 0.6, max(1.0, half / 14), low)
    for step in (-0.97, -0.62, 0.7, 0.98):            # loose straw
        dot(im, math.floor(cx + half * step), math.floor(brim + (2 if abs(step) > 0.9 else 3)), dark)
    crown = half * 0.55
    over(im, blob([(cx - crown, brim), (cx - crown, brim), (cx - crown * 0.98, brim - tall * 0.56), (cx - crown * 0.72, brim - tall * 0.96), (cx - crown * 0.34, brim - tall * 0.86),
                   (cx + crown * 0.3, brim - tall * 1.04), (cx + crown * 0.94, brim - tall * 0.62), (cx + crown, brim), (cx + crown, brim)], light))
    tone(im, [(cx + crown * 0.3, brim - tall * 0.95), (cx + crown, brim - tall * 0.9), (cx + crown * 1.1, brim - 1), (cx + crown * 0.45, brim - 1)], dark)
    stroke(im, [(cx - crown * 0.34, brim - tall * 0.8), (cx - crown * 0.14, brim - tall * 0.66), (cx + crown * 0.1, brim - tall * 0.6)], low)
    high = max(1, round(tall / 5))
    rect(im, round(cx - crown), round(brim - tall * 0.36), round(crown * 2), high, band[1])
    rect(im, round(cx - crown), round(brim - tall * 0.36), round(crown), high, band[0])
    rect(im, round(cx - half * 0.86), round(brim - 1), round(half * 0.3), 1, shine)
    rect(im, round(cx - crown * 0.8), round(brim - tall * 0.74), max(1, round(half / 9)), max(2, round(tall * 0.32)), shine)
    return outline(im, line_key)


def neck(im, x, y, skin, wide=9, tall=5):
    """A neck under a chin at x, y (lay it before the head)."""
    ramp = SKINS[skin]
    one = canvas(im.width, im.height)
    rect(one, x - wide // 2, y - 1, wide, tall + 1, ramp[2])
    rect(one, x - wide // 2, y - 1, 2, tall + 1, ramp[1])
    return over(im, outline(one, "k"))


def swimmer(spine, halves, keys, cuts, steps=26):
    """A smooth long body (a dolphin, a shark, a tail) round the line `spine`, `halves` px thick to each side at each of
    its points. Across it, from its back to its belly (left to right of the way it swims, reversed for one that swims
    left), it takes `keys`, the next one from each share of `cuts` on. Give it fins and an outline after."""
    im = layer()
    line_of = curve(spine, closed=False, steps=steps)
    wide = curve([(i, h) for i, h in enumerate(halves)], closed=False, steps=steps)
    for y in range(N):
        for x in range(N):
            best = None
            for i, (px, py) in enumerate(line_of):
                d = (x + 0.5 - px) ** 2 + (y + 0.5 - py) ** 2
                if best is None or d < best[0]:
                    best = (d, i)
            d, i = math.sqrt(best[0]), best[1]
            half = max(0.4, wide[min(i, len(wide) - 1)][1])
            if d > half:
                continue
            (ax, ay), (bx, by) = line_of[max(0, i - 1)], line_of[min(len(line_of) - 1, i + 1)]
            side = (bx - ax) * (y + 0.5 - line_of[i][1]) - (by - ay) * (x + 0.5 - line_of[i][0])
            share = 0.5 + (d if side > 0 else -d) / (2 * half)
            dot(im, x, y, keys[sum(1 for cut in cuts if share >= cut)])
    return im


def limb(points, wide, ramp, line_key="k", glow=1):
    """An arm, a leg, a rail: a round tube along the points, on a layer of its own. ramp: (light or "", base, shade)
    keys, or a skin's name. For anything twisted there is rope()."""
    light, base, dark = SKINS[ramp][:3] if ramp in SKINS else ramp
    im = stroke(layer(), points, base, wide)
    lit(im, base, light or None, dark, 2 if wide >= 7 else 1, glow if wide >= 5 else 0)
    return outline(im, line_key) if line_key else im


def rope(im, points, keys=("W", "6"), line_key="b", wide=2):
    """A laid rope along the points: its strands turn, so that it never looks like a stick. Let it hang a little, and
    give it a loose end; a straight one is an oar, one with an elbow and a ball for a knot a bone. keys: the rope, paler than
    any skin, and the strand in shade."""
    one = stroke(canvas(im.width, im.height), points, keys[0], wide)
    line_of, run = [], 0.0
    pts = curve(points, closed=False)
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        long = math.hypot(x1 - x0, y1 - y0) or 1.0
        line_of.append((x0, y0, (x1 - x0) / long, (y1 - y0) / long, run))
        run += long
    turn = 2.2 + wide * 0.9
    for y in range(im.height):
        for x in range(im.width):
            if one.alpha(x, y):
                px, py = x + 0.5, y + 0.5
                x0, y0, ux, uy, at = min(line_of, key=lambda p: (p[0] - px) ** 2 + (p[1] - py) ** 2)
                along, side = (px - x0) * ux + (py - y0) * uy + at, (py - y0) * ux - (px - x0) * uy
                if (along + side) % turn < turn * 0.38:
                    dot(one, x, y, keys[1])
    return over(im, outline(one, line_key) if line_key else one)


def finger(points, wide, skin, nail=False):
    """One finger of a large hand from its root to its tip, on a layer of its own; what holds something in front goes over
    what it holds, finger by finger. An open hand is better drawn as one shape (see favours in logros_a.py)."""
    im = limb(points, wide, skin)
    if nail:
        (x0, y0), (x1, y1) = points[-2], points[-1]
        ellipse(im, x1, y1, wide / 3.4, wide / 3.4, SKINS[skin][0])
    return im


## Hands of the two sizes of head, the hold at the wrist. A light, S base, D shade (the folds between the fingers), E deep.
## The other hand is flip=True. Never a hand alone: arm() joins it to its forearm under one outline.
HANDS = {
    "big": {
        # thumb up, the four fingers shut and their ends bent towards us
        "thumb": ("..SS.......", ".ASSD......", ".ASSD......", ".ASSD......", ".ASSD......", ".ASSDSSSS..", ".ASSSSSSSS.", ".SSSSDDDDSD", ".SSSSASSSSD",
                  ".SSSSDDDDSD", ".SSSSASSSSD", ".SSSSDDDDD.", "..SSSASSD..", "...SSDDD..."),
        # an open hand that waves, its thumb to the left; the gaps between the fingers are clear, so the outline parts them
        "wave": (".....SS......", "..SS.SS.SS...", "..AS.AS.AS...", "..AS.AS.AS.SS", "..AS.AS.AS.SS", "..AS.AS.AS.SS", "..ASDASDASDSS", "..ASSSSSSSSSD",
                 "SS.ASSSSSSSSD", "ASSASSSSSSSSD", ".ASSSSSSSSSD.", "..SSSSSSSSDD.", "...SSSSSSDD.."),
        # a fist round something that goes up and down: draw it before, and again its lower end after. Thumb to the right
        "fist": ("...SSSSS...", ".SSASSSSSS.", "SASSSSSSSSD", "SSSSSSDASSD", ".DDDDDDSSSD", "SASSSSDSSD.", "SSSSSSSDD..", ".DDDDDDDSD.", "SASSSSSSSD.",
                 ".DDDDDDDD..", ".SASSSSSD..", "..SSSSDD..."),
        # a hand that lies on something, seen from its back, the fingers to the right
        "rest": ("...SSSSSS...", ".SSASSSSSSS.", "SSSSSSSSDDD.", "SSSSSSSASSSS", "SSSSSSSSDDD.", "SSSSSSSASSS.", ".SSSSSSDDD..", "..DDDDDSS..."),
    },
    "mid": {
        "thumb": ("..SS....", "..SSD...", "..SSD...", "..SSD...", "..SSDSS.", ".ASSSSSS", ".SSSDDDS", ".SSSASSD", ".SSSDDDS", ".SSSASSD", "..SSDDD."),
        "wave": ("...SS......", "SS.SS.SS...", "SS.SS.SS.S.", "SS.SS.SS.S.", "ASDASDASDS.", ".SSSSSSSSD.", "S.SASSSSSD.", "SSSSSSSSSD.", ".SSSSSSSD..", "..SSSSDD..."),
        "fist": ("..SSSS..", ".SASSSS.", "SSSSSASD", ".DDDDSSD", "SASSSDD.", ".DDDDDS.", "SASSSSD.", "..SSDD.."),
        "rest": ("..SSSS...", "SSASSSSS.", "SSSSSDDD.", "SSSSSASSS", ".SSSSDDD.", "..DDSSS.."),
    },
    # a hand that is the hero of its picture, with no head beside it
    "huge": {
        # a fist round something upright, its arm from below: four fingers one over another, and the thumb shut across them.
        # (A thumb laid by itself over what it holds, with a nail in pink, was no thumb to whoever looked quickly.)
        "fist": (".....SSSSSSS..........", "...SSAAAASSSSSS.......", "..SAAASSSSSSSSSSSS....", "..SAASSSSSSSSDDSSSSS..", "..SSSSSSSSSSDSSAASSSS.", "..DDDDDDDDDDDSAASSSSS.",
                 ".SAAASSSSSSSDSSSSSSSSS", ".SAASSSSSSSDSSSSSSSSSD", ".SSSSSSSSSSDSSSSSSSSSD", ".DDDDDDDDDDDSSSSDSSSSD", "SSAAASSSSSSSDDDDSSSSSD", "SSAASSSSSSSSSSDSSSSSDD",
                 "SSSSSSSSSSSSSSDSSSSSD.", ".DDDDDDDDDDDDDSSSSSSD.", ".SSAASSSSSSSSDSSSSSDD.", ".SSASSSSSSSSSDSSSSSD..", "..SSSSSSSSSSDSSSSSDD..", "...DDDDDDDDDSSSSSDD..."),
        # the same with its arm from the right: the back of the hand, and four fingers that go round to the left
        "side": (".....SSSSSSSSS........", "...SSAAAASSSSSSS......", ".SSAAASSSSSSSSDSSS....", "SSAASSSSSSSSSSDSSSS...", "SSSSSSSSSSSSSSDSSSSS..", ".EEEEEEEEEEEEDSSSSSSS.",
                 "SAAASSSSSSSSSSSSSSSSS.", "SSASSSSSSSSSSSDSSSSSS.", "SSSSSSSSSSSSSSDSSSSSS.", ".EEEEEEEEEEEEDSSSSSSS.", "SAAASSSSSSSSSSSSSSSSS.", "SSASSSSSSSSSSSDSSSSSD.",
                 "SSSSSSSSSSSSSSDSSSSDD.", ".EEEEEEEEEEEDSSSSSDD..", ".SAASSSSSSSSSSSSSDDD..", ".SSASSSSSSSSSDSSDDD...", "..SSSSSSSSSSSDDDDD....", "...DDDDDDDDDDDDD......"),
    },
}
HAND_BOX = {"big": (18, 18), "mid": (14, 15), "huge": (28, 26)}
HOLDS[HAND_BOX["big"]] = (9, 15)
HOLDS[HAND_BOX["mid"]] = (7, 12)
HOLDS[HAND_BOX["huge"]] = (14, 22)


def hand(kind, skin, flip=False, size="big", line_key="k"):
    """A hand of HANDS; lay it with put(im, hand(...), x, y): x, y is the wrist. line_key="" for one that arm() outlines."""
    ramp = dict(zip("ASDE", SKINS[skin]))
    wide, tall = HAND_BOX[size]
    im = canvas(wide, tall)
    rows = HANDS[size][kind]
    hold = HOLDS[(wide, tall)]
    stamp(im, ["".join("." if c == "." else ramp[c] for c in row) for row in rows], hold[0] - len(rows[0]) // 2, hold[1] - len(rows) + 1)
    if line_key:
        outline(im, line_key)
    if flip:
        out = canvas(wide, tall)
        over(out, mirrored(im), hold[0] * 2 + 1 - wide, 0)
        return out
    return im


def arm(points, skin, kind="", flip=False, size="mid", sleeve=None, cuff=0, wide=0, line_key="k"):
    """A whole arm on a layer of its own: from the shoulder (points[0]) to the wrist (points[-1]), and its hand, under one
    outline. sleeve: (light or "", base, shade) keys down to points[cuff] (0 is none; 1 an elbow, if points[1] is it).
    Lay it so that points[0] is hidden by the shirt or the hat: an arm that starts nowhere is somebody else's."""
    wide = wide or (7 if size == "big" else 5)
    im = limb(points, wide, skin, "")
    if kind:
        put(im, hand(kind, skin, flip, size, ""), round(points[-1][0]), round(points[-1][1]))
    if line_key:
        outline(im, line_key)
    if sleeve and cuff:
        over(im, limb(points[:cuff + 1], wide + 2, sleeve, line_key))
    return im


# ---- the small ones of Recuerdos

SMALL = vitrina.CELL
## The glass case's own skies, and a few of ours for what happens on a wall: a row a key, ten of sky and six of ground.
SMALL_SKIES = dict(vitrina.SKIES, **{
    "lights": "nnniiiPPPm" + "nn7u7u",
    "yellow": "TTyyyyyyyy" + "yyytTt",
    "pink": "mmmmmmm222" + "2RRRRR",
    "magenta": "PPPPmmmmmm" + "mmmPPP",
    "office": "eeeeeeeeee" + "Gvvvvv",
    "rose": "RRRRRRmmmm" + "mmrrrr",
    "sunset": "iPPRRRoooT" + "7uuKuK",
    "leaf": "gggggggyyy" + "yyGGGG",
    "sand": "ccczzzCCCw" + "xWSSSZ",
})


def small_sky(mood):
    """The 22x16 cell before anything stands on it."""
    im = canvas(*SMALL)
    if mood in vitrina.SKIES:
        vitrina.background(im, mood)
    else:
        for y, key in enumerate(SMALL_SKIES[mood]):
            rect(im, 0, y, SMALL[0], 1, key)
    return im


def small_thing(logro):
    thing = canvas(*SMALL)
    logro.small(thing)
    return thing


def small_won(logro):
    return over(small_sky(logro.mood), small_thing(logro))


def small_asleep(logro):
    """Its dark shape, as tools/art/vitrina.py makes it: whatever stands on the cell, in the darkest key."""
    drawn = small_thing(logro)
    im = canvas(SMALL[0], SMALL[1], vitrina.UNSEEN_SKY)
    rect(im, 0, vitrina.HORIZON, SMALL[0], SMALL[1] - vitrina.HORIZON, vitrina.UNSEEN_SEA)
    for y in range(SMALL[1]):
        for x in range(SMALL[0]):
            if drawn.alpha(x, y):
                dot(im, x, y, vitrina.UNSEEN)
    return im


# ---- how it is seen

def light_of(pixel):
    """The lightness of a colour, 0 to 255."""
    return (pixel[0] * 3 + pixel[1] * 6 + pixel[2]) / 10


def mean_light(im):
    return sum(light_of(im.get(x, y)) for y in range(im.height) for x in range(im.width)) / (im.width * im.height)


def shrunk(im, times):
    """What a store makes of it smaller: the mean of each square of `times` px, over the page's dark."""
    out = png.blank(im.width // times, im.height // times)
    for y in range(out.height):
        for x in range(out.width):
            seen = [im.get(x * times + i, y * times + j) for j in range(times) for i in range(times)]
            seen = [p if p[3] else PAGE for p in seen]
            out.set(x, y, tuple((sum(p[c] for p in seen) + len(seen) // 2) // len(seen) for c in range(3)) + (255,))
    return out


def page(width, height):
    out = png.blank(width, height)
    out.pixels[:] = bytes(PAGE) * (width * height)
    return out


def shown(images, gap=8, cols=99):
    """Pictures in rows on the store's dark."""
    rows = [images[i:i + cols] for i in range(0, len(images), cols)]
    out = page(max(sum(i.width + gap for i in row) for row in rows) + gap, sum(max(i.height for i in row) + gap for row in rows) + gap)
    y = gap
    for row in rows:
        x = gap
        for im in row:
            over(out, im, x, y)
            x += im.width + gap
        y += max(i.height for i in row) + gap
    return out


def look(im, path):
    """The work board of one stamp: 8 times; and beside it 64 px, 32 px, and both again larger."""
    small = shrunk(im, 2)
    side = shown([im, small, kit.scaled(im, 2), kit.scaled(small, 4)], cols=1)
    pathlib.Path(path).parent.mkdir(parents=True, exist_ok=True)
    png.write_png(path, shown([kit.scaled(im, 8), side]))


# ---- the checks

LIGHTS = "y"


def check(name, logro, won, asleep, row, dark):
    """What breaks the house rules in one achievement, in words. An empty list is what is wanted.

    Only palette colours and no half-clear pixel; the stamp 64x64 and all of it filled, the row 22x16; enough of the
    paper to be a stamp; the not-won one at most half as light as the won one, and yellow on a tenth of it at most; the
    small one is not empty and leaves some of its sky."""
    found = []
    for what, im, size in (("won", won, (N, N)), ("not won", asleep, (N, N)), ("row", row, SMALL), ("dark row", dark, SMALL)):
        if (im.width, im.height) != size:
            found.append(f"{name}, {what}: {im.width}x{im.height}, not {size[0]}x{size[1]}")
            continue
        for y in range(im.height):
            for x in range(im.width):
                r, g, b, a = im.get(x, y)
                if a != 255:
                    found.append(f"{name}, {what}: ({x},{y}) is not filled (alpha {a})")
                elif (r, g, b) not in KEY_OF:
                    found.append(f"{name}, {what}: ({x},{y}) is not a palette colour")
    if found:
        return found
    for what, im, sheet in (("won", won, paper()), ("not won", asleep, paper(True))):
        edge = [(x, y) for y in range(N) for x in range(N) if sheet.alpha(x, y)]
        kept = sum(1 for x, y in edge if im.get(x, y) == sheet.get(x, y)) / len(edge)
        if kept < 0.5:
            found.append(f"{name}, {what}: only {kept:.0%} of the paper is seen (half at least)")
    a, b = mean_light(won), mean_light(asleep)
    if b > a / 2:
        found.append(f"{name}: the not-won one is {b:.0f} light and the won one {a:.0f} (half at most)")
    yellow = sum(1 for y in range(N) for x in range(N) if key_at(asleep, x, y) in LIGHTS) / (N * N)
    if yellow > 0.1:
        found.append(f"{name}: {yellow:.1%} of the not-won one is yellow (a tenth at most)")
    shape = sum(1 for y in range(SMALL[1]) for x in range(SMALL[0]) if key_at(dark, x, y) == vitrina.UNSEEN) / (SMALL[0] * SMALL[1])
    if not 0.12 <= shape <= 0.8:
        found.append(f"{name}, dark row: the shape takes {shape:.0%} of the cell")
    return found


def check_large(name, image):
    """Steam's file: 256x256 and every pixel of the drawing the same 4x4."""
    if (image.width, image.height) != (N * TIMES, N * TIMES):
        return [f"{name}: {image.width}x{image.height}"]
    return [f"{name}: ({x},{y}) is not on the grid of {TIMES}" for y in range(image.height) for x in range(image.width)
            if image.get(x, y) != image.get(x - x % TIMES, y - y % TIMES)][:3]


# ---- what goes out

def export(logros, sheets=None, boards=None, store=None):
    """Paints and writes everything for the achievements there are ({id: Logro}); a missing one leaves its place empty.
    With `store`, a folder, the two pictures a store asks of each too, by the names Steamworks reads. Raises SystemExit with every broken rule before a single file is written."""
    sheets, boards = pathlib.Path(sheets or kit.SHEETS), pathlib.Path(boards or kit.BOARDS)
    unknown = [name for name in logros if name not in ORDER]
    found = [f"{name} is not in ORDER" for name in unknown]
    done = {}
    for name in ORDER:
        if name in logros:
            logro = logros[name]
            done[name] = (logro.won(), logro.asleep(), small_won(logro), small_asleep(logro))
            found += check(name, logro, *done[name])
    for a, b in zip(ORDER, ORDER[1:]):
        if a in logros and b in logros and logros[a].sky == logros[b].sky:
            found.append(f"{a} and {b} are neighbours and share the sky {logros[a].sky}")
    large = {(name, i): kit.scaled(done[name][i], TIMES) for name in done for i in (0, 1)}
    for (name, i), image in large.items():
        found += check_large(name, image)
    if found:
        raise SystemExit("logros: refused\n  " + "\n  ".join(found))
    row, stamps = canvas(SMALL[0] * len(ORDER), SMALL[1] * 2), canvas(N * len(ORDER), N * 2)
    for n, name in enumerate(ORDER):
        if name in done:
            won, asleep, small, dark = done[name]
            stamps.paste(won, n * N, 0)
            stamps.paste(asleep, n * N, N)
            row.paste(small, n * SMALL[0], 0)
            row.paste(dark, n * SMALL[0], SMALL[1])
    kit.write(row, "logros", sheets)
    kit.write(stamps, "logros_sello", sheets)
    for (name, i), image in large.items() if store else ():
        kit.write(image, name + ("_UNACHIEVED" if i else "_ACHIEVED"), pathlib.Path(store))
    _boards(done, boards)
    return done


def _empty(width, height):
    """The place of one not drawn yet."""
    im = page(width, height)
    for x in range(width):
        for y in range(height):
            if min(x, y, width - 1 - x, height - 1 - y) == 0 and (x + y) % 4 < 2:
                dot(im, x, y, "i")
    return im


def _boards(done, folder):
    size, cols, gap = N * 2, 9, 8
    empty = _empty(size, size)
    pairs = []
    for name in ORDER:
        two = [kit.scaled(done[name][i], 2) for i in (0, 1)] if name in done else [empty, empty]
        pair = page(size, size * 2 + 4)
        over(pair, two[0]); over(pair, two[1], 0, size + 4)
        pairs.append(pair)
    kit.write(shown(pairs, gap, cols), "logros", folder)
    parts = []
    for i in (0, 1):
        for times, side in ((1, N), (2, N // 2)):
            parts.append(shown([shrunk(done[name][i], times) if name in done else _empty(side, side) for name in ORDER], 6, 14 if times == 1 else 27))
    for i in (2, 3):
        parts.append(shown([done[name][i] if name in done else _empty(*SMALL) for name in ORDER], 6))
    for i in (2, 3):
        parts.append(shown([kit.scaled(done[name][i] if name in done else _empty(*SMALL), 3) for name in ORDER], 6, 14))
    whole = page(max(p.width for p in parts), sum(p.height for p in parts))
    y = 0
    for part in parts:
        over(whole, part, 0, y)
        y += part.height
    kit.write(whole, "logros_chicos", folder)


# ---- the kit at a glance: python3 -I docs/v2/art/painters/logros_kit.py <folder>

def catalogue(folder):
    """Every head of hair, pair of eyes, mouth, hand and sky there is, on boards to choose from."""
    def tile(key, *things):
        im = canvas(48, 50, key)
        for thing, x, y in things:
            put(im, thing, x, y)
        return im
    hairs = ("short", "curls", "afro", "parted", "bun", "long", "rolos", "bald")
    heads = [[tile("M", (head(skin, hair, hue, "open", "smile", size=size), 24, 44)) for hair, skin, hue in
              zip(hairs, ("clara", "negra", "canela", "triguena", "negra", "triguena", "canela", "clara"),
                  ("brown", "black", "black", "fair", "black", "chestnut", "black", "white"))] for size in ("big", "mid")]
    moods = [tile("S", (head(skin, "short", "black", eyes, "smile"), 24, 44)) for eyes, skin in
             zip(("open", "half", "up", "laugh", "shut", "wide"), ("triguena", "negra", "canela", "clara", "canela", "triguena"))]
    says = [tile("4", (head("canela", "curls", "black", "laugh", mouth), 24, 44)) for mouth in ("smile", "half", "flat", "grin", "oh", "tongue")]
    more = [tile("m", (head("triguena", "bald", "grey", "laugh", "smile", nose="large", moustache="grey", old=True), 24, 44)),
            tile("m", (head("negra", "short", "grey", "half", "smile", nose="large", old=True), 24, 44)),
            tile("m", (head("clara", "parted", "red", "open", "flat", look=1, brows="up"), 24, 44)),
            tile("m", (head("canela", "bun", "black", "open", "smile", turn=2), 24, 44)),
            tile("m", (head("clara", "long", "white", "shut", "smile", turn=-2, old=True), 24, 44))]
    hats = canvas(48, 50, "m")
    put(hats, head("triguena", "short", "black", "half", "half"), 24, 46)
    over(hats, cut_at(yarey(24, 30, 18, 12), 50))
    hands = []
    for size in HANDS:
        row = []
        for kind in HANDS[size]:
            for skin, flip in (("canela", False), ("clara", True)):
                im = canvas(48, 50, "X")
                over(im, arm([(24, 52), (24, 34)], skin, kind, flip, size))
                row.append(im)
        hands.append(row)
    skies = [kit.cut(sky(name), 0, 0, 48, 64) for name in SKIES]
    nights = [kit.cut(im, 0, 0, 48, 64) for im in (night(), night(floor="n"), night(54, sea=False, floor="n", stars=False), halo(night(), 24, 30, 16),
                                                   gleam(halo(night(floor="n"), 24, 30, 14), 24, 44, 62, 14))]
    for name, rows in (("cabezas", heads + [moods, says, more + [hats]]), ("manos", hands), ("cielos", [skies[:9], skies[9:], nights])):
        kit.write(kit.stacked([shown([kit.scaled(im, 3) for im in row], 4) for row in rows], 0), name, folder)
    print("cabezas.png, a row each: hair " + " ".join(hairs) + "; the same, mid; eyes open half up laugh shut wide; mouths smile half flat "
          "grin oh tongue; two old, look=1, turn=2, turn=-2, a hat on\nmanos.png, a row each and each with its flip: " + "; ".join(size + " " + " ".join(HANDS[size]) for size in HANDS) +
          "\ncielos.png: " + " ".join(SKIES) + "; and five nights")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        raise SystemExit("logros_kit.py <folder>: the boards to choose heads, hands and skies from")
    catalogue(sys.argv[1])
