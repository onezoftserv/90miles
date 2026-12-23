"""Paints what `el-frio-y-el-merengue` adds to Felo's things: the Russian fridge and the plaster cake.

docs/v2/art/el-frio-y-el-merengue.md says what each picture is for and where it stands. The cells themselves are
written by felo.py, at the end of its own four sheets, because a sheet has one painter: it asks this file for them
(cells, ropes, floats, signs). Run as `python3 -I docs/v2/art/painters/merengue.py`, this one checks them and
writes the boards, docs/v2/art/boards/frio_*.png and merengue_*.png.

Same cell, same point and same dark line as the six (felo.py). Letters are paint.KEYS.
"""
import functools
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import balsa  # noqa: E402
import felo  # noqa: E402
import kit  # noqa: E402
import letters  # noqa: E402
import paint  # noqa: E402
import png  # noqa: E402
import vecinos  # noqa: E402
from felo import CELL, LEFT, TOP, cell, closed, lay, put  # noqa: E402
from paint import dot, over, rect  # noqa: E402

## The cells this file adds to tareco.png, in order, after the thirteen of felo.THINGS.
THINGS = ("refrigerador", "cake", "cake_dos", "cake_uno", "cake_nada", "refrigerador_lleno")
BUSINESSES = ("refrigerador", "cake")
## The cake with 3, 2, 1 and no tiers.
CAKES = ("cake", "cake_dos", "cake_uno", "cake_nada")


# ---- the Russian fridge ------------------------------------------------------------------------------

# The box, round-shouldered, and in the open hand of its door the dark, two wire shelves and the wall's own rust.
BOX = (
    "........wwwwwwwxY.....",
    ".....wwwxxxxxxxxxxY...",
    "....wxxxxxxxxxxxxxxY..",
    "...wxxxxxxxxxxYYYYYxY.",
    "..wxxxxxxxxxxnnnnnnYN.",
    "..xxxxxxxxxxxnnnnnnnYN",
    "..xxxxxxxxxxxnnnnnnnYN",
    "..xxxxxxxxxxxnnnnnnnYN",
    "..xxxxxxxxxxxnnnnnnnYN",
    "..xxxxxxxxxxxnnnnnnnYN",
    "..xxxxxxxxxxxnnnnnnnYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnpppppp3N",
    "..xxxxxxxxxxxssssssso3",
    "..xxxxxxxxxxxndddddd3N",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxsssssssYN",
    "..xxxxxxxxxxxnddddddYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppYN",
    "..xxxxxxxxxxxnppppppN8",
    "..xxxxxxxxxxxCCCCCCsN.",
    "...88888888888888888..",
    "....aa..........aad...",
)
# Its door, hung on the left and a hand open: its free edge has come nearer to us, so it is lower.
DOOR = (
    "...www........",
    ".wwxxxwwww....",
    ".wxxxxxxxxww..",
    "wxxxxxxxxxxxw.",
    "wxwxxxxxxxxxYC",
    "wxwxxxxxxxxxYC",
    "wxwxxxxxwwwCYC",
    "wxxxxxxxwCCsNC",
    "wxxxxxxxxwCaNC",
    "wxxxxxxxxwCaNC",
    "wxxxxxxxxwCaNC",
    "wxxxxxxxxwCaNC",
    "wxxxxxxxxwCaNC",
    "wxxxxxxxxwCaNC",
    "wxxxxxxxwCCsNC",
    "wxxxxxxxCsssNC",
    "xxxxxxxxNoNNYC",
    "xxxxxxxxx3xxYC",
    "xxxxxxxxx3xxYC",
    "x3xxxxxxxxxxYC",
    "xo3xxxxxxxxYYC",
    "3oo3xxxxxxxYYs",
    "NBo3xxxxxxYYYs",
    ".NB3YYYxxYYY3s",
    "..NNNNYYYYYo3s",
    "......NNNNNNBs",
    "..........NNN.",
)
# All it has ever kept: somebody's sock, two bands at its cuff, its heel and its toe red.
SOCK = ("RR...", "ww...", "RR...", "ww...", "ww...", "wwwwR", "RwwwR")
# Filled by a squall: the sock afloat on its foot, rain to over the upper shelf, and what the sill cannot hold.
RAIN = ("RR...", "ww...", "RR..R", "wwwwR", "zzzMz", "cccMc", "MMMMM", "ssMMs", "MMMMM", "LMLLM", "LLLLL", "LLLLK",
        "KLLKK", "99K99", "KKKKK", "KKKKJ", "JKKJJ", "JJJJJ")
SPILL = ("zwzcz", "zMwzc", "czcz.", ".c.z.")


def refrigerador(filled=False):
    """Mint enamel, big as a car and as rusty, a lever for a handle and a latch that no longer latches."""
    image = cell()
    put(image, BOX)
    if filled:
        put(image, RAIN, 15, 8)
        put(image, SPILL, 15, 26)
    else:
        put(image, SOCK, 15, 4)
    return lay(closed(image), DOOR, 0, 3)


# ---- the plaster cake --------------------------------------------------------------------------------

# Two plastic people who stay together come what may.
COUPLE = (
    ".wwC.nnn",
    "wbbbnn22",
    "wb22nn22",
    "wwwwwnwr",
    "wwRmwnnn",
    ".wwwCnnn",
    "wwwwCnDn",
)
# The same two, up to the chest in it, and he a little lower.
SUNK = (
    ".wwC....",
    "wbbb.nnn",
    "wb22nn22",
    "wwwwnn22",
    "wwRmwnwr",
    "wwwwwnnn",
)
TOP_TIER = (
    "..wwwwwwww..",
    ".wwwwwwwwwC.",
    "mwwwwwwwwwCm",
    "1m11mm11mmCE",
    "11mm11mm11CE",
    "111111111CCE",
    "mR1mR1mR1mRE",
)
MIDDLE_TIER = (
    "...wwwwwwwwwwwww...",
    ".wwwwwwwwwwwwwwww.",
    "wwwwwwwwwwwwwwwwwC",
    "wmwwmmwwmwwwmmwwCm",
    "mmmwmmmwmmwmmmmwCR",
    "mmmmmmmmmmmmmmmmmR",
    "RmmmmmmmmmmmmmmmRR",
    "w1w1w1w1w1w1w1w1CE",
)
LOW_TIER = (
    "..wwwwwwwwwwwwwwwwww..",
    ".wwwwwwwwwwwwwwwwwwwC.",
    "mwwwwmwwwwmwwwwmwwwwCm",
    "1mwwm1mwwm1mwwm1mwwmCE",
    "11mm111mm111mm111mmCCE",
    "1111111111111111111CEE",
    "1111111111111111CCCEEF",
    "mR1mR1mR1mR1mR1mR1mREF",
)
TRAY = ("tTTTTTTTTTTTTTTTTTTT5.", "6BBBBBBBBBBBBBBBBBBBb.")
# Where the coat has gone and the plaster shows. "-" is a bite out of the cake's own outline.
LOW_CHIP = ("---", "--EE", "-EEFa", "EEFaF", "Faa1F")
MIDDLE_CHIP = ("..---", "aE--", "FaEF-", "1aFFa", "m.aFa", "m..aF")
MIDDLE_STUMP = ("FEEEEEEEEEEF", ".aFFFEFFFFa.")
LOW_STUMP = ("...FEEEEEEEEEF....", "...aFFEEEEEFFa....")
LUMP = (
    "......wwww............",
    "....wwwFEEEww.........",
    "...wwEEEEEEEaw..EEE...",
    "..wwmEEEEEEEaEEEEEEF..",
    "..wmEEEEEEEFamEEEEFF..",
    ".EwEEEEEEEFaEmmEEEFa..",
    "EEmEEEEEFFaEEEmEEFFaaa",
    "EEEEEEFFaaEEEEEmFFFaaa",
    "wEEEFFaEEEEEEEEFFFFaaa",
    "wwEEFaEEEEEEwwFFFaaaww",
    "1w1mm1w1FFww1w1mw1w11C",
)
# What closes over them, with no line of its own: they are in it and not on it.
OVER_THEM = ("wwFEEEEEww", "wEEEEEEEaw")


def _broken(image, rows, x, y):
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key == "-":
                image.set(LEFT + x + dx, TOP + y + dy, paint.RGBA["."])
            elif key != ".":
                dot(image, LEFT + x + dx, TOP + y + dy, key)


def cake(tiers):
    """White and pink over grey plaster, on its tray. A squall takes the top tier and leaves its stump; the couple
    come down a floor and go on being married."""
    image = cell()
    put(image, TRAY, 0, 28)
    if not tiers:
        put(image, LUMP, 0, 17)
        lay(closed(image), SUNK, 6, 13)
        put(image, OVER_THEM, 4, 18)
        return image
    put(image, LOW_TIER, 0, 20)
    if tiers > 1:
        put(image, MIDDLE_TIER, 2, 13)
        _broken(image, MIDDLE_CHIP, 15, 13)
    if tiers > 2:
        put(image, TOP_TIER, 5, 7)
    _broken(image, LOW_CHIP, 0, 20)
    if tiers == 2:
        put(image, MIDDLE_STUMP, 3, 13)
    if tiers == 1:
        put(image, LOW_STUMP, 2, 20)
    return lay(closed(image), COUPLE, 7, {3: 0, 2: 6, 1: 13}[tiers])


# ---- the rope, the sea and the sign: felo.py's own ways, told of two things more --------------------------

## The rope goes low on both: round the door's rust and over the lowest tier, which is as wide in the lump as in
## the cake, so one drawing ties all four.
felo.TURNS.update({"refrigerador": (30, 17), "cake": (32, 19)})
SNOW = (".....u.....", "...u.u.u...", "u...uuu...u", "uu...u...uu", "..uu.u.uu..", "....uuu....", "..uu.u.uu..",
        "uu...u...uu", "u...uuu...u", "...u.u.u...", ".....u.....")
TWO_TIERS = ("......r......", ".....rRr.....", "...nnnrnnn...", "..nwwwwwwwn..", "..nwmwwmwCn..", "..nmmmmmmRn..",
             ".nwwwwwwwwCn.", ".n11111111En.", ".nmRmRmRmRRn.", "nnnnnnnnnnnnn")
felo.ICONS.update({"refrigerador": SNOW, "cake": TWO_TIERS})


## Where the sea cuts them: the fridge under its handle, the cake low, or its two would be two people in the sea.
felo.DRY.update({"refrigerador": 28, **dict.fromkeys(CAKES, 33)})
felo.WHOLE.update({"refrigerador": refrigerador, **{name: functools.partial(cake, 3 - lost)
                                                    for lost, name in enumerate(CAKES)}})
## What goes over: the fridge, and the cake with the tiers it has.
AFLOAT = ("refrigerador", *CAKES)


def cells():
    """THINGS, painted."""
    return [refrigerador(), cake(3), cake(2), cake(1), cake(0), refrigerador(True)]


def ropes():
    return [felo.soga("refrigerador", refrigerador()), felo.soga("cake", cake(3))]


def floats():
    return [felo.flota(name, beat) for name in AFLOAT for beat in (0, 1)]


def signs():
    return [felo.cartel(name) for name in BUSINESSES]


## Where the three drawn gulls stand on the cake with so many tiers: the middle of their cell's lower edge, from the
## thing's point, and the way each looks. The last place is the galleguito's on the crossing it rides. The feet of the
## two at the sides are on a shoulder of the cake: a px further out they stand on air.
GULLS = {
    "cake": ((0, -31, "down"), (-10, -8, "right"), (9, -15, "left")),
    "cake_dos": ((0, -25, "down"), (-10, -8, "right"), (10, -9, "left")),
    "cake_uno": ((0, -18, "down"), (-10, -8, "right"), (10, -6, "left")),
}
GULL = 16


def gull(way, frame=0):
    """A frame of the game's own gull at rest, looking that way."""
    sheet = png.read_png(kit.ART / "creatures" / "seagull.png")
    picture = kit.cut(sheet, frame * GULL, GULL if way == "down" else 0, GULL, GULL)
    return paint.mirrored(picture) if way == "left" else picture


def perched(image, name, x, y, places=3, frames=(0, 0, 0)):
    """The gulls on the cake `name` whose point is at (x, y), the ones lower down over the ones behind."""
    spots = [(spot[1], spot, frame) for spot, frame in list(zip(GULLS[name], frames))[:places]]
    for _row, (dx, dy, way), frame in sorted(spots):
        over(image, gull(way, frame), x + dx - GULL // 2, y + dy - GULL)
    return image


## Ashore: where a gull's swoop at the cake ends, from the thing's point, on the side it comes from; and how far over
## its place the game draws the lower edge of a gull in the air.
SWOOP, LIFTED = (-12, 1), 10

## Where the galleguito's bite is seen: the last of the three places. Its picture leaves the head, pecks twice and then
## looks at us; the words come when it is back. A peck is its cell so much further, and on any cake its beak is then on
## the groom.
BITE = 2
PECK = (-1, 2)


# ---- the boards --------------------------------------------------------------------------------------

LONGEST = "¡Muerde, muerde! ...Yeso. Eso te pasa por fresco."
SMALL = felo.SMALL


def rope_of(name):
    return felo.soga("cake", cake(3)) if name in CAKES else felo.soga("refrigerador", refrigerador())


def on_raft(name, sheet, players, gulls=0, frames=(0, 0, 0), **more):
    """felo.raft() with one of ours tied on it, and so many of the drawn gulls on the cake."""
    def sit(image, x, y):
        over(image, rope_of(name), x - CELL // 2, y + felo.FOOT_PX - CELL)
        if gulls:
            perched(image, name, x, y, gulls, frames)
    return felo.raft(name, sheet, players, also=sit, **more)


def speech(image, x, tip, text):
    """The game's bubble with a line in as many rows as it takes: its tail ends at (x, tip)."""
    rows = balsa.rows_of(text, balsa.WORDS_PX)
    wide, tall = max(letters.width_of(row, SMALL) for row in rows) + 6, 10 * len(rows) + 3
    left, top = x - wide // 2, tip - 2 - tall
    rect(image, left + 1, top, wide - 2, tall, "1")
    rect(image, left, top + 1, wide, tall - 2, "1")
    rect(image, left + 1, top + 1, wide - 2, tall - 2, "n")
    for row in range(3):
        rect(image, x - 3 + row, top + tall - 1 + row, 7 - 2 * row, 1, "1")
        rect(image, x - 2 + row, top + tall - 1 + row, 5 - 2 * row, 1, "n")
    dot(image, x, top + tall + 2, "1")
    for index, row in enumerate(rows):
        letters.draw(image, row, x - letters.width_of(row, SMALL) // 2, top + 10 + index * 10, SMALL, paint.RGBA["1"])


def window(image, rows, top):
    """A thin window of the HUD in the middle of the screen, its first row at `top`."""
    wide = max(letters.width_of(row, SMALL) for row in rows) + 6
    rect(image, 320 - wide // 2, top, wide, 10 * len(rows), "n")
    for index, row in enumerate(rows):
        letters.draw(image, row, 320 - letters.width_of(row, SMALL) // 2, top + 8 + index * 10, SMALL, paint.RGBA["1"])


def head_top(sheet):
    """How many px over a standing person's point their drawn head ends."""
    cell_of = kit.pose(sheet)
    return 27 - min(y for y in range(32) if any(cell_of.alpha(x, y) for x in range(32)))


def board_things(sheet):
    """The six cells beside a person, by day, by night and in fog."""
    things = [sheet[name] for name in ("refrigerador", "refrigerador_lleno", *CAKES)]
    return kit.scaled(kit.stacked([kit.line_up(things, hour=hour, gap=2) for hour in ("day", "night", "fog")]), 5)


def the_eight(sheet):
    six = {"sillon": felo.sillon, "bicicleta": felo.bicicleta, "colchon": felo.colchon, "taza": felo.taza,
           "telon": felo.telon, "busto": felo.busto}
    return [six[name]() for name in felo.BUSINESSES[:6]] + [sheet[name] for name in BUSINESSES]


def board_eight(sheet):
    """Felo's eight things in a row, to be told apart: by day, by night and in fog."""
    things = the_eight(sheet)
    return kit.scaled(kit.stacked([kit.line_up(things, hour=hour, gap=0) for hour in ("day", "night", "fog")]), 4)


def board_fridges(sheet):
    """The three fridges of the game at one size: the wreck's on the reef, Felo's, the ice seller's in the sea."""
    land = kit.ground("reef", 104, 56)
    wreck = png.read_png(kit.ART / "structures" / "refri.png")
    for picture, x, y in ((kit.pose(felo.crew()[0]), 4, 18), (wreck, 30, 10), (sheet["refrigerador"], 64, 11)):
        over(land, picture, x, y)
    sea = kit.ground("sea", 72, 56)
    over(sea, vecinos.hielo(0), 4, 4)
    return kit.scaled(kit.stacked([kit.side_by_side([land, sea], 0)]), 7)


def board_ropes(sheet):
    """Each of them tied, as it goes on the deck."""
    tied = [over(sheet[name].copy(), rope_of(name)) for name in ("refrigerador", "refrigerador_lleno", *CAKES)]
    return kit.scaled(kit.line_up(tied, "planks", gap=2), 5)


def board_beach(sheet):
    """Felo by his sign with each of the two; and one gull at the cake, another one coming, and a coconut on the sand
    that neither looks at."""
    at = {"felo": (64, 82), "sign": (32, 82), "thing": (96, 82)}
    palm = png.read_png(kit.ART / "structures" / "palm.png")
    man, looker, panels = felo.felo(), felo.crew()[0], []
    for name in (*BUSINESSES, "cake"):
        image = kit.ground("beach", 150, 102)
        over(image, palm, 76 - palm.width // 2, 64 - palm.height)
        bitten = len(panels) == 2
        if bitten:
            over(image, png.read_png(kit.ART / "items" / "coco.png"), 104, 86)
            felo.shade(image, 96 + SWOOP[0], 82 + SWOOP[1] + 4, (12, 7))
        felo.set_down(image, name, sheet, man, [(looker, 134, 92, "down")], at)
        if bitten:
            sky = png.read_png(kit.ART / "creatures" / "seagull.png")
            felo.shade(image, 122, 70, (12, 7))
            over(image, paint.mirrored(kit.cut(sky, 5 * GULL, 0, GULL, GULL)), 114, 36)
            over(image, kit.cut(sky, 6 * GULL, 0, GULL, GULL),
                 96 + SWOOP[0] - GULL // 2, 82 + SWOOP[1] - LIFTED - GULL)
        panels.append(image)
    return kit.scaled(kit.stacked([kit.side_by_side(panels, 4)]), 3)


def board_deck(sheet):
    """The raft with everything it can have and each of the six cells tied on it."""
    players = felo.crew()
    panels = [on_raft(name, sheet, players, companions=("papo", "dayana"), sail=index % 2,
                      leaks=felo.LEAKS if index % 2 else ())
              for index, name in enumerate(("refrigerador", "refrigerador_lleno", *CAKES))]
    return kit.scaled(kit.stacked([kit.side_by_side(panels[:3], 4), kit.side_by_side(panels[3:], 4)]), 4)


def board_gulls(sheet):
    """The three drawn gulls on three tiers, two and one: near, and on the raft of one rider and of four."""
    near = []
    for name, frames in zip(CAKES, ((0, 0, 3), (3, 0, 0), (0, 3, 0))):
        image = kit.ground("sea", 77, 60)
        over(image, sheet[name], 18, 19)
        near.append(perched(image, name, 38, 57, frames=frames))
    rafts = []
    for riders in (1, 4):
        rafts.append(kit.side_by_side([on_raft(name, sheet, felo.crew(), 3, riders=riders,
                                               companions=() if riders == 1 else ("papo", "dayana"), sail=riders % 2,
                                               leaks=() if riders == 1 else felo.LEAKS) for name in CAKES[:3]], 4))
    return kit.stacked([kit.scaled(kit.side_by_side(near, 3), 6), kit.scaled(kit.stacked(rafts), 4)])


def bite(image, name, x, y, moment):
    """The galleguito at the cake `name` whose point is at (x, y): the peck (1) or the look (2)."""
    dx, dy, way = GULLS[name][BITE]
    lean, dip = PECK if moment == 1 else (0, 0)
    return over(image, gull(way, 0 if moment == 1 else 3), x + dx + lean - GULL // 2, y + dy + dip - GULL)


def board_bite(sheet):
    """The galleguito on the last crossing, alone with one rider: on their head, the peck, the look, back and the
    words. Under it, near, the peck and the look on three tiers, two and one."""
    man, panels = felo.crew()[0], []
    for moment in range(4):
        image, (cx, cy) = kit.ground("sea", 190, 146), (108, 102)
        on_raft("cake_dos", sheet, [man], riders=1, on=(image, (cx, cy)))
        head = (cx - 12, cy - head_top(man))
        if moment in (0, 3):
            over(image, gull("down"), head[0] - GULL // 2, head[1] - GULL)
        else:
            bite(image, "cake_dos", cx + felo.POINT[0], cy + felo.POINT[1], moment)
        if moment == 3:
            speech(image, head[0], head[1] - GULL - 1, LONGEST)
        panels.append(image)
    near = []
    for name in CAKES[:3]:
        for moment in (1, 2):
            image = kit.ground("sea", 41, 44)
            over(over(image, sheet[name], 0, 3), rope_of(name), 0, 3)
            near.append(bite(image, name, CELL // 2, 41, moment))
    return kit.stacked([kit.scaled(kit.stacked([kit.side_by_side(panels[:2], 4), kit.side_by_side(panels[2:], 4)]), 4),
                        kit.scaled(kit.side_by_side(near, 2), 6)], 16)


def board_loose(sheet):
    """Loose, a swell called: what each says over itself."""
    panels = []
    for name in ("refrigerador", *CAKES):
        panels.append(felo.raft(name, sheet, felo.crew()[:1], riders=1, says="¡Sin amarrar!",
                                on=(kit.ground("sea", 134, 144), (62, 100))))
    return kit.scaled(kit.stacked([kit.side_by_side(panels, 4)]), 2)


def board_overboard():
    """What goes over, on both frames, by day and by night, beside a person."""
    rows = []
    for beat, hour in ((0, "day"), (1, "day"), (0, "night")):
        row = kit.ground("sea", 262, 44)
        over(row, kit.pose(felo.crew()[0]), 4, 7)
        for index, name in enumerate(AFLOAT):
            over(row, felo.flota(name, beat), 42 + 43 * index, 2)
        rows.append(kit.at_hour(row, hour))
    return kit.scaled(kit.stacked(rows), 6)


# ---- whole screens, over the captures ----------------------------------------------------------------

## The pieces of the captured HUD at sea, by day.
SEA_HUD = ((5, 4, 131, 56), (189, 4, 15, 11), (206, 4, 228, 26), *felo.NIGHT_HUD[1][1])
## The nested palm whose gull has gone for the cake: its picture's corner on the captured crescent, and the gull's box.
NEST, GONE = (352, 592), (396, 596, 13, 17)


## The bushes of the captured crescent whose cell's middle the thing's picture covers, where Felo lays it: their cells,
## and the colours of their leaves, their line and their fruit.
BUSHES, LEAVES = ((21, 34), (20, 35), (20, 36), (21, 36)), "gGevqP"


def bare_ground(island):
    """The captured crescent with no bush under the thing nor behind it: the dune's own sand in their place, laid as the
    game lays it."""
    sand, leaves = kit.ground("dune", 64, 64), [paint.RGBA[key][:3] for key in LEAVES]
    for column, row in BUSHES:
        for y in range(row * 16, row * 16 + 16):
            for x in range(column * 16, column * 16 + 16):
                if island.get(x, y)[:3] in leaves:
                    island.set(x, y, sand.get(x % 64, y % 64))
    return island


def screens_ashore(sheet):
    """By Felo: one is about to haul the fridge, its prompt up, and another one shouts; and the first gull of the run
    has just tried the cake."""
    island = bare_ground(png.read_png(kit.CAPTURES / "sandbar_plain_1.png"))
    view = felo.screen("refrigerador", sheet, felo.felo(), island)
    left, top = felo.PLAYER[0] - 320, felo.PLAYER[1] - 180
    x, y = felo.CRESCENT["thing"][0] - left, felo.CRESCENT["thing"][1] - top
    players = felo.crew()
    for who, px, py, pose in ((players[1], x + 4, y + 18, "up"), (players[2], x + 10, y + 70, "up")):
        felo.shade(view, px, py)
        over(view, kit.pose(who, pose), px - 16, py - 27)
    speech(view, x + 10, y + 70 - head_top(players[2]) - 1, "¡Dale!")
    balsa.prompt(view, f"{balsa.KEY} Cargar el refrigerador ruso", x, y - prompt_over(sheet["refrigerador"]) - 10)
    x0, y0, wide, tall = GONE
    over(island, kit.cut(island, x0, y0 + 64, wide, tall), x0, y0)
    for name in ("palm", "palm_coconuts_1", "palm_nest"):
        over(island, png.read_png(kit.ART / "structures" / f"{name}.png"), *NEST)
    bitten = felo.screen("cake", sheet, felo.felo(), island)
    flying = kit.cut(png.read_png(kit.ART / "creatures" / "seagull.png"), 5 * GULL, 0, GULL, GULL)
    over(bitten, paint.mirrored(flying), x - 30, y - 40)
    window(bitten, ("La gaviota probó el cake y se fue. Lo encontró un poco seco.",), 306)
    return kit.stacked([view, bitten], 2)


def screen_at_sea(sheet, name, hour, says, riders=4, **more):
    """Our own raft on the sea in the middle of the screen, under the game's HUD. `hour` is "day", "night" (the
    galleguito on somebody's head) or "squall"; `says` is the line of the row, or who has the gull says it."""
    view, (cx, cy) = kit.ground("sea", 640, 360), felo.RAFT_AT
    players = felo.crew()
    on_raft(name, sheet, players, riders=riders, on=(view, (cx, cy)),
            companions=("papo", "dayana") if riders == 4 else (), **more)
    head = (cx - 12 + 8, cy - head_top(players[1]))
    if hour == "night":
        over(view, gull("down"), head[0] - GULL // 2, head[1] - GULL)
        view = kit.at_hour(view, "night")
        felo.dark(view, [(cx, cy, 96)])
    if hour == "squall":
        view = _squall(view)
    shot = png.read_png(kit.CAPTURES / "sea_leak.png")
    for x, y, width, height in SEA_HUD:
        over(view, kit.cut(shot, x, y, width, height), x, y)
    if hour == "night":
        night = png.read_png(kit.CAPTURES / f"{felo.NIGHT_HUD[0][0]}.png")
        for x, y, width, height in felo.NIGHT_HUD[0][1]:
            over(view, kit.cut(night, x, y, width, height), x, y)
        speech(view, head[0], head[1] - GULL - 1, says)
    elif says:
        window(view, balsa.rows_of(says, 240), 82)
    return view


def _squall(view):
    """A squall over the whole view: the planes of the game's rain_overlay.tscn, and squall.tres's light on it all."""
    for name, share, shift in (("far", 0.8, (0, 0)), ("far", 0.9, (37, 21)), ("near", 0.75, (0, 0)),
                               ("near", 0.9, (71, 53))):
        tile = png.read_png(kit.ART / "fx" / f"rain_{name}.png")
        for y in range(view.height):
            for x in range(view.width):
                drop = tile.get((x - shift[0]) % tile.width, (y - shift[1]) % tile.height)
                if drop[3]:
                    under = view.get(x, y)
                    view.set(x, y, tuple(round(u + (v - u) * share) for u, v in zip(under[:3], drop)) + (255,))
    for y in range(view.height):
        for x in range(view.width):
            r, g, b, a = view.get(x, y)
            view.set(x, y, (int(r * 0.7), int(g * 0.72), int(b * 0.8), a))
    return view


def prompt_over(picture):
    """How far over the thing's point the lower edge of its prompt is: 2 px clear of the drawing."""
    top = min(y for y in range(CELL) if any(picture.alpha(x, y) for x in range(CELL)))
    return CELL - felo.FOOT_PX - top + 2


# ---- the last picture --------------------------------------------------------------------------------

## thing_at of each ending's own picture, in its px: the thing's point.
SPOTS = {"todos": (106, 84), "llegamos": (148, 78), "solo": (234, 101), "nino": (236, 86)}
## The hour each picture is drawn at (its .tres `tint`), over everything in it.
TINTS = {"todos": (1, 0.87, 0.76), "llegamos": (1, 0.98, 0.95), "solo": (0.96, 0.74, 0.72), "nino": (1, 0.9, 0.66)}


def landed(ending, thing, capture, times=1):
    """A picture of the game with a thing on its spot: nobody stands before any of the four, so it goes on top."""
    image, (x, y) = png.read_png(kit.CAPTURES / f"final_{ending}_{capture}.png"), SPOTS[ending]
    tinted = thing.copy()
    for yy in range(CELL):
        for xx in range(CELL):
            r, g, b, a = thing.get(xx, yy)
            tinted.set(xx, yy, tuple(int(v * t + 0.5) for v, t in zip((r, g, b), TINTS[ending])) + (a,))
    return over(image, kit.scaled(tinted, times), (x - CELL // 2) * times, (y + felo.FOOT_PX - CELL) * times)


def board_endings(sheet):
    """The four last pages as they are read, each with the thing that is funniest there."""
    cards = [landed("todos", sheet["cake_dos"], "card", 2), landed("llegamos", felo.telon(), "card", 2),
             landed("solo", sheet["refrigerador"], "card", 2), landed("nino", felo.taza(), "card", 2)]
    return kit.stacked([kit.side_by_side(cards[:2], 4), kit.side_by_side(cards[2:], 4)])


def board_spots(sheet):
    """Each of the eight on each of the four spots: *Todos*, *Los que llegamos* and *El niño* with one person and with
    nine, *Solo* with its one."""
    rows = []
    for ending, crowds in (("todos", "19"), ("llegamos", "19"), ("nino", "19"), ("solo", "1")):
        x, y = SPOTS[ending]
        for crowd in crowds:
            rows.append(kit.side_by_side([kit.cut(landed(ending, thing, crowd), min(x - 56, 224), y - 48, 96, 64)
                                          for thing in the_eight(sheet)], 3))
    return kit.scaled(kit.stacked(rows, 3), 2)


def main():
    sheet = dict(zip(THINGS, cells()))
    boards = {"merengue_cosas": board_things(sheet), "merengue_los_ocho": board_eight(sheet),
              "frio_refris": board_fridges(sheet), "merengue_sogas": board_ropes(sheet),
              "merengue_playa": board_beach(sheet), "merengue_balsa": board_deck(sheet),
              "merengue_gaviotas": board_gulls(sheet), "merengue_mordida": board_bite(sheet),
              "merengue_sin_amarrar": board_loose(sheet), "merengue_al_agua": board_overboard(),
              "merengue_finales": board_endings(sheet), "merengue_finales_ocho": board_spots(sheet)}
    boards["merengue_pantalla_playa"] = kit.scaled(screens_ashore(sheet), 2)
    boards["merengue_pantalla_mar"] = kit.scaled(screen_at_sea(sheet, "cake_dos", "day", "", gulls=3), 2)
    boards["merengue_pantalla_noche"] = kit.scaled(screen_at_sea(sheet, "cake_uno", "night", LONGEST), 2)
    boards["frio_pantalla_turbonada"] = kit.scaled(screen_at_sea(
        sheet, "refrigerador_lleno", "squall",
        "El refrigerador se llenó de lluvia. Nunca había guardao más que una media.", 1), 2)
    for name, board in boards.items():
        kit.write(board, name, kit.BOARDS)
    found = []
    for name, picture in sheet.items():
        found += kit.problems(picture, ("n",), name)
    for name, picture in zip(BUSINESSES, ropes()):
        found += kit.problems(picture, ("n",), f"soga {name}")
    for index, picture in enumerate(floats()):
        # The sea closes it from below, as it does the six.
        found += kit.problems(picture, ("n",), f"flota {AFLOAT[index // 2]}", ("w", "C", "x", "M", "J"))
    for name, picture in zip(BUSINESSES, signs()):
        found += kit.problems(picture, ("p",), f"cartel {name}")
    print("\n".join(found) or "merengue: no problems", file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
