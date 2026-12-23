"""Paints somebody's fifteenth birthday, where you can land (otros-cuatro-sitios): the golf course's lawn by a canal, an
arch of roses, the girl in a dress nobody can get near, her father who does what he can, the cake, six paper lanterns,
two couples, one more without a girl to dance with, and the aunt who counts them; its data and its boards.

Things are seen from the front and a little from above, light from the top left; a line of ink round a thing, a black
one round a person. The lawn is the golf course's (landfall_golf.png), laid with nothing on it.

Usage: python3 -I docs/v2/art/painters/caimos_quince.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import caimos_golf  # noqa: E402
import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, noise, outline, over, rect, stamp  # noqa: E402

NAME = "landfall_quince"
WIDE = 336


def drawn(rows, key):
    """Hand-set rows with one clear pixel round them for a line of `key`."""
    image = canvas(max(len(row) for row in rows) + 2, len(rows) + 2)
    stamp(image, rows, 1, 1)
    return outline(image, key)


def rows_as(rows):
    """Hand-set rows that bring their own line."""
    image = canvas(max(len(row) for row in rows), len(rows))
    stamp(image, rows, 0, 0)
    return image


# ---- the people

DRESS = (62, 48)
DRESS_X, WAIST, HEM = 31, 23, 46


def still_quinceanera():
    """The girl: a crown, two ringlets, a smile, and three ruffles and a hem round her at arm's length."""
    image = canvas(*DRESS)
    tall = HEM - WAIST
    edges = (0.25, 0.5, 0.74, 1.2)
    for y in range(WAIST, HEM):
        down = (y + 0.5 - WAIST) / tall
        half = 6 + 23.5 * math.sin(min(1, down * 1.12) * math.pi / 2) ** 0.8 - max(0, down - 0.85) * 14
        for x in range(DRESS[0]):
            across = (x + 0.5 - DRESS_X) / half
            if abs(across) > 1:
                continue
            turn = math.asin(across)
            # a ruffle hangs lower in front than at the sides, and its edge goes up and down in scallops
            at = down - 0.12 * math.cos(turn) * min(1, down * 3) + 0.11 - 0.035 * abs(math.sin(turn * 6))
            tier = sum(1 for edge in edges if at > edge)
            light = -0.62 * across - 0.12 * down + 0.18
            shine = light + 0.22 * math.sin(turn * 12 + tier * 2.1)
            key = "1" if shine > 0.55 else "m" if shine > -0.38 else "P"
            if (edges[min(tier, 3)] - at) * tall < 1.15:
                key = "w" if light > -0.2 else "C"
            if tier and (at - edges[tier - 1]) * tall < 1:
                key = "P"
            dot(image, x, y, key)
    for x in range(DRESS[0]):  # the lace of the hem
        low = max((y for y in range(DRESS[1]) if image.alpha(x, y)), default=None)
        if low is not None:
            dot(image, x, low, "w" if x % 3 else "m")
            if low > HEM - 6:
                dot(image, x, low - 1, "w")
    outline(image, "k")
    return over(image, rows_as([
        "......................k.....................",
        ".....................kyk....................",
        "..................kkkywykkk.................",
        "................kkybkywykbyk................",
        "...............kpyyyywwyyyypk...............",
        "..............kpbppppppppppbpk..............",
        "..............kbppppppppppppbk..............",
        ".............kBppp33333333pppBk.............",
        ".............kppp3333333333pppk.............",
        ".............kpp333333333333ppk.............",
        ".............kBb33kk3333kk33bBk.............",
        ".............kbB3kwk3333kwk3Bbk.............",
        ".............kBb33333333333t3Bk.............",
        "............kpbkt333bwwb333tkBbk............",
        "............kBbkkB333bb333Bkkppk............",
        ".............kbk.kkB33333kk.kbk.............",
        ".............kpk..kkB33kkkk.kpk.............",
        "..............k..k1mk33km1mk.k..............",
        "................k1mm1kk1mmmPk...............",
        "......kkkk.....kk1mmmmmmmmPPkkkkkkkkkkk.....",
        ".....k3333kkkkk33kmmm1mmmPkk3333333333k.....",
        ".....kk3333333333k1mmmmmPPk3BBBBBB3333k.....",
        "......kkkBBBBBBkkkwwwwwwwCkkkkkkkkkkkk......",
        ".........kkkkkk..k1mmmmmPk..................",
    ]), DRESS_X - 22, 0)


def still_padre():
    """Her father: a white guayabera, a tear and a smile at once, and her hand from as near as the dress lets him."""
    return rows_as([
        "....................kkkkkk..........",
        "..................kknnnnnnkk........",
        ".................knnqqnnnnnqk.......",
        "................knnqnnnnnnnnk.......",
        "................kn33333nnnnnk.......",
        "................k333333333nnk.......",
        "...............kk3bb33bb333nk.......",
        "...............kC3wk33wk33Bnk.......",
        "...............kz33333333BBBk.......",
        "...............kz3333333332Bk.......",
        "................kk3nnnn333Bk........",
        "................k33BwwB33Bkk........",
        ".................kk33333Bkkwkk......",
        "...................kk3BkkwwwwCk.....",
        "..kk..............kwwkwwwwwwwCCk....",
        ".k33kkkkkkkkkkkkkkwwwwwwwwCwwCCsk...",
        ".k333wwwwwwwwwwwwwwwwCwwCwCwwkCsk...",
        "..k33CCCCCCCCCCCCwwwwCwwCwCwwkCsk...",
        "...kkkkkkkkkkkkkkkwwwCwwCwCwwkCsk...",
        ".................kwssCwwCwssCkCsk...",
        ".................kwwwCwwCwCwwkCsk...",
        ".................kwwwCwwCwCwwkCsk...",
        ".................kwssCwwCwssCk33k...",
        ".................kwwwCwwCwCwwk3Bk...",
        ".................kCCCCCCCCCCsskk....",
        "..................kbbbbbbbbpkk......",
        "..................kbbbbkbbbpk.......",
        "..................kbbbk.kbbpk.......",
        "..................kbbbk.kbbpk.......",
        ".................kqqqk..kqqk........",
        ".................kkkkk..kkkk........",
    ])


def still_tia():
    """The aunt who counts the couples on her fingers, twice, and gets thirteen and a half."""
    return rows_as([
        "............kkkkkkkk............",
        "..........kkRooooooRkk..........",
        ".........koyoooRooooork.........",
        "........koyooooooRooooRk........",
        "........kooooRoooooooork........",
        ".......kRooooooooooooorRk.......",
        ".......koooRooTTTTooRoork.......",
        ".......koorTTTTTTTTTTRork.......",
        ".......kRrTPPPTTTTPPPTrRk.......",
        ".......krrPwkwPPPwkwPTrrk.......",
        "........krPwkwPTTwkwPTrk........",
        ".kk.k...kyTPPPT22TPPPTyk........",
        "kTkkTk.k.kTTTTTTTTTT2kk.........",
        "kTkkTkkTk.kTTTkBBTT2k...........",
        "kTTkTkTTk..kkTTTTT2kk...........",
        "kTTTTTTTk...kwCwCwCkk...........",
        "kTTTTTTkkkkkkGGgGGGGek..........",
        ".kTTTTTTT333kgGGGRGGGek.........",
        ".kTTTT2kkkkTT3GGGGGGGGek........",
        "..kTT2kgGkkkkTT2kGGRGGeek.......",
        "..kGGkkgGGGkkkT22kGGGGk2k.......",
        "..kGGGgGGkgGRGkT222kkkT2k.......",
        "...kGGGGkkGGGGGkkT2222T2k.......",
        "....kkkk.kGgGGGRGkkkkkkk........",
        ".........kGGGGGGGGGek...........",
        ".........kgGRGGGGRGeek..........",
        "........kgGGGGGGGGGGeek.........",
        "........kGGGGRGGGGRGGek.........",
        "........kkkkkkkkkkkkkkk.........",
        "...........kTTkkT2k.............",
        "...........kPPkkPPk.............",
        "...........kkk..kkk.............",
    ])


def still_pareja():
    """A couple at the distance the aunt allows."""
    return rows_as([
        ".....kkkkkk.................kkkk...........",
        "...kknnnnnnkk..............kbBBbkkk........",
        "..knnqnnnnnnnk..........kkkkbbbbBbbk.......",
        "..knqnnnnnnnnk.........kbBBBBBBBBbbbk......",
        "..knnnnnnnnnnk........kbBBBBBBBBBBbbk......",
        "..knnnnBBBB33k........kTTTTTBBBBBBbbk......",
        "..knnBB33k333k........kT1kTTTBBBBbbbk......",
        "..kBBnB33k333k........k11kTTTTBBTBbk.......",
        "...kBBB33w3333k......kT11TTTTT22TBk........",
        "...kkBBB3333Bk........k2TTTTT222kk.........",
        ".....kkBB33kk..........kkTTT22kk...........",
        ".....kwwPkk..............kk2Tk.............",
        "....kwwwwPkkkkkkkkkkkkkkkkTTTXk............",
        "....kwwCwwwwwww33kTTTTTTTTTTxXQk...........",
        "....kwCwwwwwwww33kTTTTTTTT2xxXQk...........",
        "....kwCkkkkkkkkkkkkkkkkkkkkxxXQk...........",
        "....kwCCwwwwwwww333kk....kxxXXQk...........",
        "....kwwCCCCCCCCC33Bkkk...kxxXQk............",
        "....kwwwCkkkkkkkkkkkkk..kwwwwwwk...........",
        "....kPmmPk.............kxxxXXXQQk..........",
        "....knnnnk............kxxxxXXXXQQk.........",
        "....knnnnk...........kxxxxxXXXXXQQk........",
        "....knnnnk...........kxwxxxXwXXXXQk........",
        "....knnqnnk.........kxxxxxxXXXXXXQQk.......",
        "....knnkqnk.........kxxxwxxXXXwXXQQk.......",
        "...knnk.kqnk.......kxxxxxxxXXXXXXXQQk......",
        "...knnk.kqnk.......kCxCxCxCXCXCXCQCQk......",
        "...kqqkk.kqqk.......kwkwkwkwkwkwkwkk.......",
        "...kkkkk.kkkk........k.k.k.k.k.k.k.........",
    ])


def still_vuelta():
    """The couple that knows how: he turns her under his arm."""
    return rows_as([
        "....................kkkk....................",
        "...................k33TTk...................",
        ".....kkkkkk........k33TTk...................",
        "...kkb66b66kk.......kkTTk...kkkkkk..........",
        "..kb66bb66bbbk.....kw3kTk.kknnnnnnkk........",
        "..kbb66bb66bbk....kww3kTTknnqqqnnnnnk.......",
        "..kb6bb66bbbbk...kwwCk.kTTknqnnnnnnnnk......",
        "..kbbbbTTTT11k..kwwCk..kTTknnn3333nnnk......",
        "..kbbTTT1k111k.kwwCk....kT2nn3333333nnk.....",
        "..kTTbTT1k111kkwwCk.....kT2n33kk33kk3nk.....",
        "...kTTTT1w1111wwCk.......kT233k333333kk.....",
        "...kkTTT1111Tkwwk........kkxB3333333Bk......",
        ".....kkTT11kkwwk..........kxxB33bb3Bk.......",
        ".....kwwPkkwwwk...........kXxxkBBBkxxk......",
        "....kwwwwPwwwk.............kkxxxxxxXXXkkk...",
        "....kwwCwwwCk................kxxxxXXXQk33k..",
        "....kwCwwwCk.................kxxxxXXXk333k..",
        "....kwCwwwk..................kkwwwwwwkk3k...",
        "....kwCwwwk..................kxxxxXXXQkk....",
        "....kwwCwwk................kkxxxxxXXXXQkk...",
        "....kwwwCk...............kkxxxwxxxXXwXXQQkk.",
        "....kPmmPk.............kkxxxxxxxxxXXXXXXQQQk",
        "....knnnnk............kxxxwxxxxwxxXXwXXXXwQk",
        "....knnnnk............kCxxxxxxxxxxXXXXXXXQCk",
        "....knnqnnk............kwCxCxxCxxCxXCXXCQwk.",
        "....knnkqnk.............kkwwkwwkwwkwwkwwkk..",
        "...knnk.kqnk..............kkkkk33kk33kkk....",
        "...knnk.kqnk..................kTTkkTTk......",
        "...kqqkk.kqqk.................kwwkkwwk......",
        "...kkkkk.kkkk.................kkkkkkkk......",
    ])


def still_solo():
    """The half that is left over. He dances it whole, with his eyes shut and nobody in his arms."""
    return rows_as([
        "............kkkkkk..........",
        "..........kkVVVVVVkk........",
        ".........kVVhVVVVVVVk.......",
        "........kVhhVVVVVVVVk.......",
        "........kVVVVVVVVVVVVk......",
        "..kkk...kTTTTTVVVVVVVk......",
        ".kT2kk..kTTTTTTTTVVVVk......",
        ".kTTTk..kkkTTTkkkTTVVk......",
        ".kTT2k.kTTTTTTTTTT2Tk.......",
        "..kwwkkkTTTTTTTT22Tkk.......",
        "..kwwwkkkTTkTTk222kk........",
        "...kwwwkkkTTkkT2kkk.........",
        "....kwwwwkkkkwwCkk..........",
        ".....kwwwwwkPwwwwCk.........",
        "......kCwwwwwwwwwCCk........",
        ".......kkCwwwwwwwCCCk.......",
        "..kkk....kkwwwwwwCCCk.......",
        ".kTTkkkkkkwwwwwwwCCCk.......",
        ".kTTTTwwwwwwwwwwCCCCk.......",
        "..k222CCCCCCCCwwwCCCk.......",
        "...kkkkkkkkkkwwwwCCk........",
        "...........kPmmmmPPk........",
        "...........knnnnnnqk........",
        "...........knnnnnnqk........",
        "..........knnnkknnnkk.......",
        "..........knnk..knnnnkk.....",
        "..........kRRk...kknnnRk....",
        ".........knnnk.....kkkRnk...",
        ".........kkkkk.......knnk...",
        "......................kk....",
    ])


# ---- the party

LEAVES = ((".gG..", "gGGe.", "GGeev", ".evv."), ("..gg.", ".GGGe", "gGeev", "evv.."), (".gGg.", "GGeGe", ".eevv"))
ROSES = ((".mm.", "m1mP", "mmPP", ".PP."), (".ww.", "w1wm", "wwmm", ".mm."), (".RR.", "RmRr", "RRrr", ".rr."))
ARCH = (84, 68)
## The hoop's middle and its half height; under it the two posts.
HOOP_Y, HOOP_RY = 31, 25


def arch():
    """The arch: two posts and a hoop thick with roses, pale cloth tied back at each side, and a bow on top."""
    image = canvas(*ARCH)
    middle = ARCH[0] // 2
    for x in (7, 74):
        rect(image, x, HOOP_Y, 3, ARCH[1] - HOOP_Y - 5, "w")
        rect(image, x + 2, HOOP_Y, 1, ARCH[1] - HOOP_Y - 5, "s")
    for y in range(HOOP_Y - HOOP_RY + 4, ARCH[1] - 5):
        hoop = 32 * math.sqrt(max(0.0, 1 - ((HOOP_Y - min(y, HOOP_Y)) / HOOP_RY) ** 2))
        # tied back a little under the hoop: it opens to there and falls in again
        open_at = 3 + 24 * ((y - 10) / 32) ** 0.8 if y <= 42 else 27 - 4 * (y - 42) / 21
        for off in range(round(open_at), round(hoop)):
            fold = (off * 2 + y // 7) % 11
            key = "1" if fold < 7 else "m" if fold < 9 else "1"
            if off == round(hoop) - 1:
                key = "m"
            dot(image, middle - 1 - off, y, key)
            dot(image, middle + off, y, "m" if fold == 9 else key)
    for x in (middle - 1 - 31, middle + 27):
        rect(image, x, 42, 5, 2, "P")
    points = [(8, y) for y in range(ARCH[1] - 6, HOOP_Y, -3)]
    points += [(round(middle - 0.5 + math.cos(math.pi + math.pi * i / 21) * 33),
                round(HOOP_Y + 1 + math.sin(math.pi + math.pi * i / 21) * HOOP_RY)) for i in range(22)]
    points += [(75, y) for y in range(HOOP_Y + 1, ARCH[1] - 4, 3)]
    for index, (x, y) in enumerate(points):
        for clump in range(2):
            dx = round((noise(index, clump, 3) - 0.5) * 7)
            dy = round((noise(index, clump, 4) - 0.5) * 5)
            stamp(image, LEAVES[(index + clump) % 3], x + dx - 2, y + dy - 2)
    for index, (x, y) in enumerate(points):
        dx, dy = round((noise(index, 9) - 0.5) * 6), round((noise(index, 10) - 0.5) * 4)
        if index % 3 != 2:
            stamp(image, ROSES[(index * 2) % 3], x + dx - 2, y + dy - 2)
    bow = ("ww.....ww", "wCww.wwCw", "wCCwwwCCw", "wwwwCwwww", "..wwCww..", ".wC...Cw.", ".w.....w.")
    stamp(image, bow, middle - 5, 2)
    return outline(image, "n")


TABLE = (62, 52)
## The cake's floors from the ground up: how wide and how tall.
FLOORS = ((34, 8), (26, 7), (18, 6), (10, 5))
CAKE_FOOT = 38


def cake():
    """A cake of four floors, white, with pink roses where each floor stands on the next, and a girl on top."""
    image = canvas(*TABLE)
    middle, foot = TABLE[0] // 2, CAKE_FOOT
    for wide, tall in FLOORS:
        for x in range(wide):
            across = (x + 0.5) / wide * 2 - 1
            bow = round(1.6 * math.sqrt(1 - across * across))
            for y in range(tall + 1):
                key = "C" if across < -0.82 else "w" if across < 0.3 else "C" if across < 0.68 else "s"
                if y == tall:
                    key = "m" if across < 0.5 else "P"
                elif y >= tall - 2 and (x + y) % 4 == 1:
                    key = "m" if across < 0.6 else "P"
                dot(image, middle - wide // 2 + x, foot - 1 - tall + y + bow - 1, key)
            for y in range(2):
                dot(image, middle - wide // 2 + x, foot - 2 - tall + y, "w" if across < 0.5 or y else "C")
        foot -= tall
    stamp(image, [".yy.", ".bb.", ".33.", "3mm3", ".mm.", "m1mP", "mmmP"], middle - 2, foot - 8)
    return outline(image, "n")


def table():
    """The table: a pink cloth to the grass, the cake, the plates of whoever stays and the foil of whoever takes some
    home, which is everybody."""
    image = canvas(*TABLE)
    for x in range(1, 61):
        far = 1 - ((x - 30.5) / 30) ** 2
        rect(image, x, 36 - round(3 * math.sqrt(max(0, far))), 1, 6 + round(3 * math.sqrt(max(0, far))), "m")
        fold = (x * 2 + 3) % 13
        for y in range(41, 50 + round(far)):
            dot(image, x, y, "P" if fold in (0, 1) or x > 56 else "m")
    for x in range(1, 61):
        low = 41 + round(2.4 * abs(math.sin((x - 1) / 60 * math.pi * 6)))
        rect(image, x, 40, 1, low - 40, "w" if x < 52 else "C")
    outline(image, "n")
    over(image, cake())
    plates = canvas(*TABLE)
    for y in range(4):
        rect(plates, 4, 37 - y * 2, 7, 1, "s")
        rect(plates, 3, 36 - y * 2, 9, 1, "w")
    over(image, outline(plates, "n"))
    foil = canvas(*TABLE)
    for y in (33, 28):
        stamp(foil, ["...wCs....", ".wCsCCsa..", "CwCCsCsaa.", "wwwwwwwwwC"], 50, y)
    return over(image, outline(foil, "n"))


STRING = (128, 40)
## The lanterns of a wire: the column of each one's middle and its colours: light, rib, paper and shade.
LANTERNS = ((22, "1mmP"), (64, "1455"), (106, "4toB"))
PAPER = (
    "......n......",
    "....bbbbb....",
    "..ppLLLLLpp..",
    ".prrrrrrrrrp.",
    "pLLLLLLLLLLps",
    "pLLLLLLLLLLps",
    "prrrrrrrrrrps",
    "pLLLLLLLLLLps",
    "pLLLLLLLLLpss",
    ".prrrrrrrrps.",
    "..pppppppss..",
    "....bbbbb....",
)


def wire_at(x):
    """How low the wire hangs at a column."""
    return 2 + round(5 * (1 - ((x - 64) / 60) ** 2))


def string():
    """A wire between two poles with three round paper lanterns on it, lit."""
    image = canvas(*STRING)
    for x in (2, 124):
        rect(image, x, 1, 2, 37, "6")
        rect(image, x + 1, 1, 1, 37, "B")
    outline(image, "n")
    for x in range(4, 124):
        dot(image, x, wire_at(x), "n")
    for x, colours in LANTERNS:
        ball = canvas(*STRING)
        named = dict(zip("Lrps", colours)) | {"b": "B", "n": "n", ".": "."}
        stamp(ball, ["".join(named[key] for key in row) for row in PAPER], x - 6, wire_at(x))
        over(image, outline(ball, "n"))
    return image


# ---- the ground: all flat

CANAL = (336, 40)
## Where the two strings of lanterns stand, and between them the table.
STRINGS = ((64, 38), (256, 38))
TABLE_AT = (160, 52)


def canal():
    """The canal behind the garden: dark still water, its far wall with the tide's mark, and this side's coping."""
    image = canvas(*CANAL)
    for x in range(CANAL[0]):
        for y in range(CANAL[1]):
            key = "7"
            if y < 5:
                key = "a" if y < 4 else "d"
            elif y < 8:
                key = "D"
            elif y < 10:
                key = "i"
            elif y >= 32:
                key = "wEFFFaen"[y - 32] if y < 38 else "."
            dot(image, x, y, key)
        if x % 42 == 20:
            rect(image, x, 0, 1, 8, "D")
        if (x + 9) % 38 == 0:
            rect(image, x, 32, 1, 5, "a")
    for i in range(70):
        x, y, long = int(noise(i, 1) * 336), 10 + int(noise(i, 2) * 21), 3 + int(noise(i, 3) * 7)
        rect(image, x, y, long, 1, "u" if i % 4 else "i")
    for left, _foot in STRINGS:
        for x, colours in LANTERNS:
            # each lantern on the water, in strokes that break up as they come nearer
            x += left - STRING[0] // 2 + (CANAL[0] - stage.VIEW[0]) // 2
            for y, from_x, to_x in ((25, -3, 3), (27, -2, 0), (27, 2, 5), (29, -4, -1), (30, 1, 2)):
                rect(image, x + from_x, y, to_x - from_x + 1, 1, "6" if colours[3] == "5" else colours[3])
    return image


FLOOR = (124, 62)


def floor():
    """A dance floor laid on the grass for one night: long boards, one tone, so that whoever dances on it stands out."""
    image = canvas(*FLOOR)
    for y in range(FLOOR[1] - 3):
        for x in range(FLOOR[0]):
            joint = (x + 17 * (y // 6)) % 42 == 0
            dot(image, x, y, "t" if y % 6 == 5 or joint else "5")
    rect(image, 0, 0, FLOOR[0], 1, "T")
    rect(image, 0, 0, 1, FLOOR[1] - 3, "T")
    rect(image, 0, FLOOR[1] - 3, FLOOR[0], 2, "B")
    rect(image, 0, FLOOR[1] - 1, FLOOR[0], 1, "b")
    return image


## The way they came: up the beach, where the game's own footprints mark it (`trail`), over the grass and straight
## across the dance floor, between the couples.
BEACH_WALK = ((302, 170), (301, 148))
LAWN_WALK = ((301, 138), (300, 122), (292, 108), (282, 92), (268, 78), (250, 72), (228, 71), (208, 75), (190, 78),
             (172, 80), (162, 80))
## Where the prints lie in the picture: left, top, width, height.
PRINTS = (160, 66, 150, 76)


def prints():
    """Bare feet that come off a beach leave sand, on the grass and on the boards: the golf course's own."""
    image = canvas(*PRINTS[2:])
    carried, side = 0.0, -1
    for (x0, y0), (x1, y1) in zip(LAWN_WALK, LAWN_WALK[1:]):
        length = math.hypot(x1 - x0, y1 - y0)
        dx, dy = (x1 - x0) / length, (y1 - y0) / length
        eighth = round(math.atan2(dx, -dy) / (math.pi / 4)) % 8
        while carried <= length:
            x, y = x0 + dx * carried, y0 + dy * carried
            rows = caimos_golf.FOOT[eighth % 2]
            if side > 0 and eighth % 2:
                rows = ["".join(row[::-1]) for row in zip(*rows)][::-1]
            elif side > 0:
                rows = [row[::-1] for row in rows]
            for _ in range(eighth // 2):
                rows = caimos_golf.turned(rows)
            stamp(image, rows, math.floor(x - dy * 2 * side - len(rows[0]) / 2 + 0.5) - PRINTS[0],
                  math.floor(y + dx * 2 * side - len(rows) / 2 + 0.5) - PRINTS[1])
            carried, side = carried + caimos_golf.STRIDE, -side
        carried -= length
    return image


# ---- the picture

PARTY = {"at": (152, 80), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"}
ROWS = ["." * 20] * 10 + ["-........--------...", "-" * 20]
GLYPHS = {"-": 1, ".": 3}
SHEET, SHADOW, RADIO = f"endings/{NAME}.png", "shadows/shadow_12x7.png", "structures/boda_radio.png"
GIRL_AT = (44, 102)
FATHER_AT = (75, 90)
ARCH_AT = (44, 87)
FLOOR_AT = (268, 104)
FEET = {"tia": (222, 96), "solo": (252, 98), "pareja": (240, 62), "vuelta": (290, 66)}
HOSTS = {"quinceanera": "quinceanera", "padre": "padre_quince", "tia": "tia_quince"}
## The people's cells end on their soles: the cell's bottom this far under their point, they stand as the party does.
FOOT_AT = 4
## Each pair of soles: whose, how far from the middle of their cell.
SOLES = (("tia", -1), ("solo", 1), ("pareja", -11), ("pareja", 9), ("vuelta", -12), ("vuelta", 14))


def props():
    """(node, texture, region, at, flat, flip), in the order the flat ones are laid."""
    found = [("lawn", caimos_golf.SHEET, "lawn", (160, 147), True, False),
             ("canal", SHEET, "canal", (160, 40), True, False),
             ("floor", SHEET, "floor", FLOOR_AT, True, False),
             ("prints", SHEET, "prints", (PRINTS[0] + PRINTS[2] // 2, PRINTS[1] + PRINTS[3]), True, False),
             ("shadow_girl", "shadows/shadow_64x12.png", None, (GIRL_AT[0] + 2, GIRL_AT[1] + 3), True, False),
             ("shadow_table", "shadows/shadow_64x12.png", None, (TABLE_AT[0] + 2, TABLE_AT[1] + 3), True, False),
             ("shadow_padre", SHADOW, None, (FATHER_AT[0] + 5, FATHER_AT[1] + 2), True, False)]
    found += [(f"shadow_{index}", SHADOW, None, (FEET[who][0] + off, FEET[who][1] + stage.SHADOW_AT), True, False)
              for index, (who, off) in enumerate(SOLES)]
    found += [(f"string_{i}", SHEET, "string", at, False, False) for i, at in enumerate(STRINGS)]
    found += [("table", SHEET, "table", TABLE_AT, False, False),
              ("arch", SHEET, "arch", ARCH_AT, False, False),
              ("quinceanera", SHEET, "quinceanera", GIRL_AT, False, False),
              ("padre", SHEET, "padre", FATHER_AT, False, False),
              ("radio", RADIO, None, (306, 100), False, False)]
    found += [(who, SHEET, who, (x, y + FOOT_AT), False, False) for who, (x, y) in FEET.items()]
    return found


def lamps():
    """The middle of each lantern, in the picture."""
    return tuple((left - STRING[0] // 2 + x, foot - STRING[1] + wire_at(x) + 5)
                 for left, foot in STRINGS for x, _colours in LANTERNS)


def built():
    """The finished sheet and where each piece lies on it, the lawn on the golf course's own."""
    sheet, regions = stage.sheet_of({
        "canal": (canal(), 0, 0), "arch": (arch(), 0, 40), "table": (table(), 84, 40), "string": (string(), 146, 40),
        "quinceanera": (still_quinceanera(), 274, 40), "floor": (floor(), 146, 80), "padre": (still_padre(), 274, 90),
        "pareja": (still_pareja(), 86, 92), "vuelta": (still_vuelta(), 0, 108), "tia": (still_tia(), 46, 122),
        "solo": (still_solo(), 80, 122), "prints": (prints(), 112, 142)}, WIDE)
    return sheet, regions | {"lawn": (0, 0) + caimos_golf.LAWN}


def composed(count, made=None):
    sheet, regions = made or built()
    lawn = canvas(*caimos_golf.LAWN)
    over(lawn, caimos_golf.lawn())
    return stage.picture(NAME, props(), {SHEET: sheet, caimos_golf.SHEET: lawn}, regions, PARTY, count, lamps(),
                         trail=BEACH_WALK)


## What has no dark line round it on purpose: the ground, and the sand their feet leave on it.
OPEN = {"canal": "aDwFEe", "floor": "tT5Bb", "prints": "WS"}
## What the card says in the board of the whole screen: the first page and the first of its first scene (lines.md).
SAID = (
    "Todos.",
    "Detrás de la arena, un jardín con un arco de flores, casi catorce parejas y un vals que siempre vuelve a empezar.",
    "Una tía cuenta las parejas y le salen trece y media. Mira pa' la playa: «¡Ahí viene la mitad que falta!»")


def boards(made):
    """The picture with 1, 4 and 9 people and the box of the words; a whole screen with the game's landing card; the
    sheet; everything close."""
    for count in (1, 4, 9):
        kit.write(kit.scaled(stage.with_words(composed(count, made)), 4), f"caimos_quince_{count}", kit.BOARDS)
    screen = kit.scaled(composed(4, made), 2)
    over(screen, png.read_png(kit.CAPTURES / f"{caimos_a.CARD}.png"))
    caimos_a.words(screen, SAID[0], SAID[1:])
    kit.write(kit.scaled(screen, 2), "caimos_quince_pantalla", kit.BOARDS)
    sheet, regions = made
    back = canvas(sheet.width, sheet.height, "q")
    over(back, sheet)
    kit.write(kit.scaled(back, 4), "caimos_quince_hoja", kit.BOARDS)
    grass = kit.cut(caimos_golf.lawn(), 0, 0, 280, 90)
    part = {name: kit.cut(sheet, *regions[name]) for name in regions if name != "lawn"}
    player = kit.pose(kit.person(hair="hair_1"), "down")
    kit.write(kit.scaled(kit.stacked([
        stage.on_ground(grass, [player] + [part[name] for name in ("quinceanera", "padre", "tia", "solo")], 7),
        stage.on_ground(grass, [player] + [part[name] for name in ("pareja", "vuelta", "table")]),
        stage.on_ground(grass, [player] + [part[name] for name in ("arch", "string")], 2)], 2), 5),
        "caimos_quince_cerca", kit.BOARDS)


def main():
    made = built()
    caimos_a.check((made[0], {name: where for name, where in made[1].items() if name != "lawn"}), OPEN)
    kit.write(made[0], NAME)
    stage.write_data(NAME, ROWS, GLYPHS, props(), made[1], PARTY, lamps(), HOSTS, BEACH_WALK)
    if (stage.DATA / f"{NAME}_ground.png").is_file():
        boards(made)
    return 0


if __name__ == "__main__":
    sys.exit(main())
