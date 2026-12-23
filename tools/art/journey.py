#!/usr/bin/env python3
"""Paints the end of a run (en-que-paro): the Strait from shore to shore, and what a run ended of.

- `journey_strait.png` (560x36): the ninety miles from the side, night over Havana on the left and the sun
  coming up behind Miami on the right. `scenes/shell/journey_strip.gd` sails the raft over it.
- `journey_isles.png` (132x24): six stops, 22x12 each; the second row is the same ones not reached yet.
- `journey_raft.png` (15x14) and `journey_flag.png` (8x19): the run's raft and the best run's flag.
- `journey_ends.png` (224x16): what a player died of, when it is no animal: 16x16 each, in ENDS' order.
- `journey_marks.png` (110x11): the pictures beside the totals and beside what the next run is like.

No outside pack. Usage: python3 -I tools/art/journey.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, key_at, line, noise, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
SIZE = (560, 36)
# Where the water starts, and the two beaches (`journey_strip.gd`'s SHORE_PX from each end).
HORIZON = 21
SHORE = 46
# The sky from the dead of night to the sun's edge, and the sea under it.
SKY = "nni7PPRoo5TT4"
SEA_FAR = "i7u8KKLM"
SEA_NEAR = "n7uuJJKK"
SUN = (497, HORIZON)
MOON = (92, 7)


def steps(ramp, value):
    """The colour `value` (0 to 1) of the way along `ramp`."""
    return ramp[int(max(0.0, min(0.9999, value)) * len(ramp))]


def streak(x, y, long, salt):
    """How far a band's edge is pushed at x, y: whole runs of pixels together, -0.5 to 0.5. No dithering."""
    return noise((x + int(noise(y, salt) * long)) // long, y, salt) - 0.5


def sky(image):
    w = SIZE[0]
    for y in range(HORIZON):
        for x in range(w):
            east = x / (w - 1)
            down = y / (HORIZON - 1)
            value = east ** 1.35 * (0.42 + 0.58 * down) + 0.16 * down * (1.0 - east)
            dot(image, x, y, steps(SKY, value + 0.045 * streak(x, y, 14, 41)))
    for i in range(46):
        x, y = 48 + int(noise(i, 3) * 230), 2 + int(noise(i, 4) * 13)
        if noise(i, 5) > x / 330 + y / 40 and math.hypot(x - MOON[0], y - MOON[1]) > 7:
            dot(image, x, y, "w" if noise(i, 6) > 0.7 else "C" if noise(i, 6) > 0.35 else "s")
    # The moon, a day or two old.
    for y in range(-4, 5):
        for x in range(-4, 5):
            if math.hypot(x, y) < 4.3 and math.hypot(x + 2.2, y + 1.4) > 3.6:
                dot(image, MOON[0] + x, MOON[1] + y, "w" if x + y > 1 else "C")
    # The sun, half out of the water.
    for y in range(-9, 1):
        for x in range(-10, 11):
            far = math.hypot(x, y)
            if far < 9.4 and y < 0:
                dot(image, SUN[0] + x, SUN[1] + y, "y" if far > 7.5 else "W" if far > 5 else "w")
    clouds(image)


def clouds(image):
    """Long thin clouds, their undersides lit by what is under them."""
    for x0, y, long, light, body in ((196, 6, 34, "P", "i"), (236, 11, 44, "R", "P"), (300, 5, 40, "m", "P"),
                                     (338, 13, 52, "T", "R"), (396, 8, 46, "4", "R"), (436, 15, 30, "W", "5")):
        for dx in range(long):
            edge = min(dx, long - 1 - dx)
            puff = 1 if noise(x0, dx // 5) > 0.45 and edge > 4 else 0
            if puff:
                dot(image, x0 + dx, y - 1, body)
            if edge > 1:
                dot(image, x0 + dx, y, body)
            if edge > 5 or (edge > 2 and noise(x0 + dx, 8) > 0.5):
                dot(image, x0 + dx, y + 1, light)


def sea(image):
    w, h = SIZE
    for y in range(HORIZON, h):
        for x in range(w):
            east = x / (w - 1)
            deep = (y - HORIZON) / (h - HORIZON)
            ramp = SEA_FAR if deep < 0.4 + 0.05 * math.sin(x / 9.0) else SEA_NEAR
            dot(image, x, y, steps(ramp, east + 0.12 * streak(x, y, 18, 43)))
    for i in range(150):
        x, y = int(noise(i, 11) * w), HORIZON + 2 + int(noise(i, 12) * (h - HORIZON - 4))
        east = x / w
        key = steps("7u8KMzx", east * 0.9 + 0.05)
        for dx in range(3 + int(noise(i, 13) * 6)):
            dot(image, x + dx, y, key)
    # What the moon and the sun leave on the water.
    for cx, keys, wide in ((MOON[0], "wCsl", 7), (SUN[0], "Wy4To", 13)):
        for y in range(HORIZON, h - 1):
            row = y - HORIZON
            reach = wide * (0.35 + 0.65 * row / (h - HORIZON))
            for x in range(int(cx - reach), int(cx + reach) + 1):
                off = abs(x - cx) / reach
                if noise(x // 3, y, 17) > 0.35 + 0.5 * off:
                    dot(image, x, y, keys[min(int(off * len(keys)), len(keys) - 1)])


def havana(image):
    """The Malecón in a blackout: roofs against the night, one window with light, and the Morro's lamp."""
    base = HORIZON + 2
    # (left, top, width, face): the city's blocks, dark, with the moon on their edges.
    for x, top, wide, face in ((1, 11, 6, "q"), (7, 8, 5, "i"), (12, 12, 4, "q"), (22, 10, 5, "i"), (27, 13, 4, "q")):
        rect(image, x, top, wide, base - top, face)
        rect(image, x, top, wide, 1, "d")
        rect(image, x + wide - 1, top, 1, base - top, "d")
        for y in range(top + 2, base - 2, 3):
            for xx in range(x + 1, x + wide - 1, 2):
                dot(image, xx, y, "n")
    # The Capitolio's dome.
    rect(image, 15, 14, 8, base - 14, "D")
    rect(image, 16, 11, 6, 3, "d")
    rect(image, 17, 9, 4, 2, "a")
    rect(image, 18, 7, 2, 2, "s")
    dot(image, 18, 5, "C")
    dot(image, 18, 6, "a")
    for x in range(16, 22, 2):
        rect(image, x, 15, 1, 5, "a")
    # The only house with light: it has a plant of its own.
    rect(image, 8, 14, 2, 2, "y")
    dot(image, 8, 14, "w")
    # The sea wall, and the rock with the lighthouse.
    rect(image, 1, base - 2, 33, 1, "s")
    rect(image, 1, base - 1, 33, 2, "a")
    for x in range(4, 33, 6):
        dot(image, x, base, "d")
    for x in range(31, SHORE + 1):
        lift = [0, 1, 3, 4, 5, 5, 5, 5, 4, 4, 3, 2, 1, 1, 0, 0][x - 31]
        rect(image, x, base + 1 - lift, 1, lift + 1, "D" if x % 3 else "d")
        dot(image, x, base + 1 - lift, "F")
    rect(image, 36, 8, 3, 11, "1")
    rect(image, 38, 8, 1, 11, "5")
    rect(image, 36, 12, 3, 1, "R")
    rect(image, 36, 16, 3, 1, "R")
    rect(image, 35, 7, 5, 1, "n")
    rect(image, 36, 5, 3, 2, "y")
    dot(image, 37, 5, "w")
    rect(image, 36, 4, 3, 1, "r")
    # Its beam, over the water: three steps of light, each wider and dimmer.
    for x, top, tall, key in ((40, 5, 1, "4"), (46, 5, 2, "5"), (52, 5, 3, "6")):
        rect(image, x, top, 6, tall, key)


def miami(image):
    """La Yuma: glass towers with every light on, palms, and the sun behind."""
    w = SIZE[0]
    base = HORIZON + 2
    for x, top, wide, face, lit in ((519, 13, 5, "P", "R"), (524, 8, 6, "i", "l"), (531, 3, 6, "u", "c"), (538, 9, 5, "P", "m"),
                                    (544, 5, 7, "i", "l"), (552, 11, 7, "u", "c")):
        rect(image, x, top, wide, base - top, face)
        rect(image, x, top, 1, base - top, lit)
        rect(image, x, top, wide, 1, lit)
        for y in range(top + 2, base - 1, 2):
            for xx in range(x + 2, x + wide - 1, 2):
                dot(image, xx, y, "y" if noise(xx, y, 5) > 0.25 else "4" if noise(xx, y, 6) > 0.5 else face)
    rect(image, 534, 0, 1, 3, "C")
    dot(image, 534, 1, "R")
    rect(image, 547, 2, 2, 3, "i")
    # The beach and its palms.
    for x in range(w - SHORE - 2, w - 1):
        up = 0 if x < w - SHORE + 1 else 1 if x < w - SHORE + 5 else 2
        rect(image, x, base + 1 - up, 1, up + 2, "W")
        dot(image, x, base + 2, "5")
        if x > w - SHORE + 7:
            dot(image, x, base - 2, "G" if noise(x // 2, 9) > 0.4 else "e")
            dot(image, x, base - 1, "e")
    for x, top in ((517, 13), (541, 14)):
        rect(image, x, top, 1, base - top - 1, "b")
        for dx, dy in ((-3, 1), (-2, 0), (-1, -1), (0, 0), (1, -1), (2, 0), (3, 1), (-2, 2), (2, 2)):
            dot(image, x + dx, top + dy, "G" if dy < 1 else "e")


def frame(image):
    w, h = SIZE
    for x in range(w):
        dot(image, x, 0, "n")
        dot(image, x, h - 1, "n")
    for y in range(h):
        dot(image, 0, y, "n")
        dot(image, w - 1, y, "n")
    for x, y in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        image.set(x, y, (0, 0, 0, 0))


def strait():
    image = canvas(*SIZE)
    sky(image)
    sea(image)
    havana(image)
    miami(image)
    frame(image)
    return image


# The six stops, each as it looks from the water: a bare bar, a cay with palms, a reef's rocks, a
# mangrove, a key with cliffs, and the last bar with its wreck of a pier.
ISLES = (
    (
        "......................",
        "......................",
        "...........pp.........",
        "..........pGGpp.......",
        ".........pGpBGGp......",
        "..........ppBppp......",
        "...........pBp........",
        "......ppppppBpppp.....",
        "....ppWWWWWWWWWWWpp...",
        "..ppWWSSSSSSSSSSSWWpp.",
        ".pSSSZZZZSSSZZZSSSSZZp",
        "..xxwxxxxwwxxxxxwxxxx.",
    ),
    (
        ".....ppp...pp.........",
        "...ppGGGpppGGpp.......",
        "..pGGpBpGGGpBpGp......",
        "...pppBppGppBpp.......",
        ".....pBpGeGpBp..pp....",
        "...pppBppBppBpppGGp...",
        "..pGGGBGGBGGBGGGeeGp..",
        ".pGeGGeeGGeeGGeeGGeep.",
        "ppeeeeWWeeeeWWWeeeeWpp",
        "pWWWWSSSSWWSSSSSWWSSSp",
        ".pSZZZSSSZZZSSSZZZSSp.",
        "..xwwxxxxxwxxxxwwxxx..",
    ),
    (
        "......................",
        "......................",
        "......................",
        "..............ppp.....",
        ".....ppp.....pEEFp....",
        "....pEEFp...pEFFFp....",
        "...pEFFFFp.pEEFFdFp...",
        "..pEFFFdFFpEFFdFFFFp..",
        ".pEFFdFFFFpEFFFFdFFFp.",
        ".pFFFFFdFFFFdFFFFFdFp.",
        "..pddFFddddFFdddFFdp..",
        "..xwxxxwwxxxxxwwxxxx..",
    ),
    (
        "......................",
        "......pppp...ppp......",
        "...pppGGGGpppGGGppp...",
        "..pGGGGeGGGGGGeGGGGp..",
        ".pGGeeGGGeeGGGGGeeGGp.",
        ".pGeeeeGGeeeeGGeeeeep.",
        "pGeeveeeeeveeeeeeveeep",
        "peevvveevvvveeevvvveep",
        ".pvbvpvbvpvbvvpbvpvbp.",
        "..pbp.pb.pbp.pb.pbp...",
        "..b.p.b.p.b.p.b.p.b...",
        "..xwxxxwwxxxxxwwxxxx..",
    ),
    (
        "...........pppp.......",
        "..........pGGGGpp.....",
        ".....ppp.pGGeeGGGp....",
        "....pGGGppEEEEEEEp....",
        "...pGeeGGpEFFFFFFdp...",
        "...pEEEEEpEFFdFFFdp...",
        "..pEFFFFFpEFFFFFddp...",
        "..pEFFdFFFFFFdFFFdpp..",
        ".pEFFFFFdFFFFFFFddWWp.",
        ".pFFdFFFFFFdFFFddWSSSp",
        "..pddddFdddddFddpZZZp.",
        "..xwwxxxxxwxxxxwwxxx..",
    ),
    (
        "......................",
        "......................",
        "..............pp......",
        ".......pp.....pRRp....",
        "......pGGpp...pRRRp...",
        ".....pGpBGGp..pppp....",
        "......ppBppp..p.......",
        ".......pBp....p...p...",
        "....ppppBppp.pbpppbpp.",
        "..ppWWWWWWWWpBBBBBBBBp",
        ".pSSSZZZZSSSSpb.pb.pb.",
        "..xxwxxxxwwxxxxxwxxxx.",
    ),
)
# A stop the run has not reached: its shape against the sky, in the blue of what is far.
FAR_LIGHT, FAR_DARK = "u", "i"

RAFT = (
    ".......p.......",
    "......pbp......",
    ".....p1bp......",
    "....p11bp......",
    "...p11RRbp.....",
    "..p111RRbp.....",
    ".p11144rbp.....",
    ".pppppppbp..p..",
    "......pBbpppOp.",
    "..pp..pBbp3BRp.",
    ".pTTpppBbpTRRpp",
    "pTtTtTtTtTtTtBp",
    "pbBbBbBbBbBbBbp",
    ".pqqp.pqqp.pqp.",
)

FLAG = (
    "pp......",
    "p1pppp..",
    "p1RRRRp.",
    "p1RRRRRp",
    "p1RRRRp.",
    "p1rrrp..",
    "p1ppp...",
    "p1p.....",
    "p1p.....",
    "p1p.....",
    "p1p.....",
    "p1p.....",
    "p1p.....",
    "p1p.....",
    "p1p.....",
    "p1pp....",
    "pooop...",
    "powwop..",
    ".pppp...",
)

# What a player died of, in the order `summary_art.tres` counts them.
ENDS = {
    "thirst": (
        "................",
        "......pppp......",
        "......puup......",
        "......pppp......",
        ".....pCwwCp.....",
        "....pCw..sCp....",
        "...pCw....sCp...",
        "...pCw....sCp...",
        "...pCw....sCp...",
        "...ps......sp...",
        "...pCw....sCp...",
        "...pCw....sCp...",
        "...pCwc...sCp...",
        "...pslclccUsp...",
        "....pppppppp....",
        "................",
    ),
    "hunger": (
        "................",
        "....pppppppp....",
        "..ppwwwwwwwwpp..",
        ".pwwCCCCCCCCwwp.",
        ".pwCCssssssCCwp.",
        "pwCCsCCCCCCsCCwp",
        "pwCsCCCCCCCCsCwp",
        "pwCsCCpppCCCsCwp",
        "pwCsCpTTtpCCsCwp",
        "pwCCsCpppCCsCCwp",
        ".pwCCssssssCCwp.",
        ".psCCCCCCCCCCsp.",
        "..ppssssssssspp.",
        "....pppppppp....",
        "................",
        "................",
    ),
    "drowning": (
        "................",
        ".........pp.....",
        "....pp.ppTp.....",
        "...pTTpTpTpp....",
        "...pTTpTpTpTp...",
        "...pTTTTTTTTp...",
        "....pTTTTTTTp...",
        ".....pTTTTTp....",
        "..z...ptTTp.....",
        ".zwz..pTTtp..zz.",
        "zwllzzpTTtpzzwwz",
        "wllUllzwwzllUllw",
        "lUUlllllllllUUll",
        "UUJJUUUlUUUUJJUU",
        ".JJJJUUUUUJJJJJ.",
        "...JJJJJJJJJ....",
    ),
    "removed": (
        "................",
        "................",
        ".pp.............",
        "pddp............",
        ".pddpp..........",
        "..ppddp.........",
        "....pddpppp.....",
        ".....pdssssp....",
        "......psaaspss..",
        "......psaasp....",
        "......psaaspss..",
        "......pssssp....",
        ".......pppp..y..",
        "...........y....",
        "............y.y.",
        "................",
    ),
    "other": (
        "................",
        ".....pppppp.....",
        "...pp111111pp...",
        "..p1114444111p..",
        "..p114pppp411p..",
        "..p11pp..p411p..",
        "...pp...pp411p..",
        ".......p1411p...",
        "......p1411p....",
        "......p141p.....",
        "......p411p.....",
        ".......ppp......",
        "......p11p......",
        "......p14p......",
        ".......pp.......",
        "................",
    ),
    "rock": (
        "................",
        "................",
        "......ppp.......",
        ".....pEEEpp.....",
        "....pEEFFFFp....",
        "...pEEFFFFFdp...",
        "...pEFFFdFFFdp..",
        "..pEEFFdFFFFdp..",
        "..pEFFFFFFFddp..",
        ".pEEFFFFdFFFddp.",
        ".pEFFdFFFFdFFdp.",
        "zpFFFFFFdFFFddpz",
        "wzwddFFdddddddwz",
        "zlwwzwwzzwwzwwzl",
        ".JllUllJJllUllJ.",
        "...JJJJ..JJJJ...",
    ),
    "debris": (
        "................",
        "................",
        "...........pp...",
        "..........ptBp..",
        ".pp......ptBp...",
        "ptBpp...ptBp....",
        ".pbtBpppBBp.....",
        "...pbttBbppp....",
        "....ppBbttBBppp.",
        "...ptBpppbbtttBp",
        "..ptBp...pppbbp.",
        "zpBbpzwz.zzwppz.",
        "wzppzwwzzwwzwwzw",
        "lllUllllUUlllUll",
        ".JUUUJJUUUJJUUJ.",
        "................",
    ),
    "rotten": (
        "................",
        "....O.....O.....",
        ".....O.....O....",
        "....O.....O.....",
        ".....O.....O....",
        "................",
        "..pppp.pp.pp.pp.",
        ".p1111pp1p1pp1p.",
        "p1pp111p1p1p11p.",
        "p1pp1111111111p.",
        "p111111p1p1p11p.",
        ".p4444pp4p4pp4p.",
        "..pppp.pp.pp.pp.",
        "................",
        "................",
        "................",
    ),
    "poison": (
        "................",
        ".......pp.......",
        "......pbp.ppp...",
        "......pbppGGGp..",
        "....pppbpGGeep..",
        "...pggggpgepp...",
        "..pgwwggggggGp..",
        ".pgwggGGGggGGGp.",
        ".pggGppGGppGGep.",
        ".pgGGppGGppGGep.",
        ".pgGGGGppGGGGep.",
        ".pGGGGGGGGGGeep.",
        "..pGGpGpGpGeep..",
        "...pGGGGGGeep...",
        "....pppppppp....",
        "................",
    ),
    "fall": (
        "................",
        "pppppppp........",
        "GGGGGGGGp.......",
        "eGeeGGeep..pp...",
        "EEEEEEEEp.pRRp..",
        "FFFFFFFdp.pRRp..",
        "FFdFFFddp.pRRp..",
        "FFFFFFFdppprppp.",
        "FFFFdFFdpRRRRRp.",
        "FdFFFFddppRRRp..",
        "FFFFFFFdp.pRp...",
        "FFFdFFddp..p....",
        "FFFFFFddpzwz.zwz",
        "ddFFdddzzwllzwll",
        "lllUllllllUUllll",
        "JJJUUUJJJJUUUUJJ",
    ),
    "hurricane": (
        "................",
        ".....pppppp.....",
        "...ppCCCCCCpp...",
        "..pCCwwwwwwCCp..",
        ".pCwwCppppCwwCp.",
        ".pCwCpCCCCpCwCp.",
        "pCwCpCwwwwCpppp.",
        "pCwCpCwppwCCp...",
        "...pCCwppwCpCwCp",
        ".ppppCwwwwCpCwCp",
        ".pCwCpCCCCpCwCp.",
        ".pCwwCppppCwwCp.",
        "..pCCwwwwwwCCp..",
        "...ppCCCCCCpp...",
        ".....pppppp.....",
        "................",
    ),
    "lightning": (
        "................",
        "....pppppp......",
        "..ppaaaaaapppp..",
        ".paassaaaaaaaap.",
        "paasaaaaaaaadddp",
        "pdaaaaddaaadddDp",
        ".pdddddpppddDDp.",
        "..pppppwypppppp.",
        "......pwyp......",
        ".....pwyppp.....",
        "....pwyyyyp.....",
        "....pppwyp......",
        "......pyyp......",
        ".....pyyp.......",
        ".....pop........",
        "......p.........",
    ),
    "waterspout": (
        "................",
        "pppppppppppppppp",
        "paassaaaaaaaaddp",
        ".ppddddddddddpp.",
        "...pCwCCCCsp....",
        "...psCwCCCsp....",
        "....pCwCCsp.....",
        "....psCwCsp.....",
        ".....pCwsp......",
        ".....psCsp......",
        "......pCsp......",
        "......pCsp......",
        "..zz.zpwsp.zzz..",
        ".zwwzwwwwwwzwwz.",
        "zllUlwwzzwwllUlz",
        ".JUUJJllllJJUUJ.",
    ),
    "guard": (
        "................",
        "....pppppppp....",
        "..pp11111111pp..",
        ".p111111111111p.",
        ".p111ppyypp114p.",
        ".p114pyyyyp444p.",
        "..puuuuyyuuuup..",
        "..puUuuuuuuuup..",
        "..pnnnnnnnnnnp..",
        ".pnniinnnnnnnnp.",
        "pnnnnnnnnnnnnnnp",
        ".pppppppppppppp.",
        "................",
        "................",
        "................",
        "................",
    ),
}


# The little pictures beside the totals and the lines about the next run, 11x11 each.
MARKS = {
    "islands": (
        "...pp.ppp..",
        "..pGGpGGGp.",
        ".pGppGGppGp",
        "..p.pBp.pp.",
        "....pBp....",
        "...pBp.....",
        "...pBp.....",
        ".ppWBWWpp..",
        "pWWWSSSSSp.",
        "pSSZZSSZZZp",
        ".ppppppppp.",
    ),
    "days": (
        ".....p.....",
        ".p..pyp..p.",
        "pypppppppyp",
        ".ppyyyyypp.",
        "..pywwyyp..",
        ".ppywyyop..",
        "pypyyyyopyp",
        ".ppyyyoopp.",
        "pyppppppppp",
        ".p..pyp..p.",
        ".....p.....",
    ),
    "time": (
        "ppppppppppp",
        "pTttttttBBp",
        ".pppppppppp",
        ".pC11111sp.",
        "..pC444sp..",
        "...pC4sp...",
        "..pC.4.sp..",
        ".pCC444ssp.",
        ".ppppppppp.",
        "pTttttttBBp",
        "ppppppppppp",
    ),
    "texts": (
        ".pppppppp..",
        "p11111111p.",
        "p1aaaaa1pp.",
        "p11111111p.",
        "p1aaaaaa1p.",
        "p11111111p.",
        "p1aaaa111p.",
        "p11111114p.",
        "p1aaa1RR4p.",
        "p44444RR4p.",
        ".pppppppp..",
    ),
    "album": (
        ".ppppppppp.",
        "pepGGGGGGGp",
        "pepGGGGGGGp",
        "pepGRGGRGGp",
        "pepRGRRGRGp",
        "pepGRRRRGGp",
        "pepRGRRGRGp",
        "pepGGGGGGGp",
        "pepGGGGGGGp",
        "peeeeeeeeep",
        ".ppppppppp.",
    ),
    "bag": (
        "....ppp....",
        "...pBBBp...",
        "...pp.pp...",
        "..ppBBBpp..",
        ".pttttttBp.",
        "ptTttttttBp",
        "ptRRRRRRRBp",
        "ptRrrrrrrBp",
        "pttttttttBp",
        ".pBBBBBBBp.",
        "..ppppppp..",
    ),
    "points": (
        "....ppp....",
        "..ppyyypp..",
        ".pyywyyyop.",
        ".pywyyyyop.",
        "pyywyppyyop",
        "pyyyyppyyop",
        "pyyyyppyyop",
        ".pyyyppyop.",
        ".pyyyyyoop.",
        "..ppooopp..",
        "....ppp....",
    ),
    "sea": (
        "...........",
        "....pppp...",
        "..ppwwwwp..",
        ".pwwlUppwp.",
        "pwwlUp..pp.",
        "pwlUp......",
        "pwlUUpp..pp",
        "pwlllUUppUp",
        "pwllllllUUp",
        "pUUUUUUUUUp",
        ".ppppppppp.",
    ),
    "ending": (
        "...........",
        "ppppppppppp",
        "p111111111p",
        "p1RRoottt1p",
        "p1Rooytyt1p",
        "p1oottttt1p",
        "p1KKKwKKK1p",
        "p1LLKKKLL1p",
        "p111111111p",
        "ppppppppppp",
        "...........",
    ),
    "unsaved": (
        ".....p.....",
        "....pyp....",
        "....pyp....",
        "...pyyyp...",
        "...pypyp...",
        "..pyypyyp..",
        "..pyypyyop.",
        ".pyyyyyyop.",
        ".pyyypyyyop",
        "pooooooooop",
        "ppppppppppp",
    ),
}


def isles():
    image = canvas(22 * len(ISLES), 24)
    for n, rows in enumerate(ISLES):
        stamp(image, rows, 22 * n, 0)
        for y, row in enumerate(rows[:11]):
            for x, key in enumerate(row):
                if key != ".":
                    over = y == 0 or rows[y - 1][x] == "."
                    dot(image, 22 * n + x, 12 + y, FAR_LIGHT if over else FAR_DARK)
    return image


def picture(rows):
    image = canvas(len(rows[0]), len(rows))
    stamp(image, rows, 0, 0)
    return image


def ends():
    image = canvas(16 * len(ENDS), 16)
    for n, rows in enumerate(ENDS.values()):
        stamp(image, rows, 16 * n, 0)
    return image


def marks():
    image = canvas(11 * len(MARKS), 11)
    for n, rows in enumerate(MARKS.values()):
        stamp(image, rows, 11 * n, 0)
    return image


PICTURES = {
    "journey_strait.png": strait,
    "journey_isles.png": isles,
    "journey_raft.png": lambda: picture(RAFT),
    "journey_flag.png": lambda: picture(FLAG),
    "journey_ends.png": ends,
    "journey_marks.png": marks,
}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, paint in PICTURES.items():
        png.write_png(out / name, paint())
    print(f"journey.py: wrote {len(PICTURES)} pictures to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
