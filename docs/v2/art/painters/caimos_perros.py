"""Paints the dog beach, one of the four places to land (donde-caimos): a big striped parasol, a row of bowls with ice,
towels, a sign with a paw, a dachshund, a fat dog and a poodle, and the lady who bends over hers; its data and boards.

Things are seen from the front and a little from above, light from the top left. A thing has a line of ink round it, an
animal and a person a black one. The plants in the corners are cells of the game's own sheets.

Usage: python3 -I docs/v2/art/painters/caimos_perros.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, noise, outline, over, polygon, rect, stamp  # noqa: E402

NAME = "landfall_perros"
WIDE = 192


def drawn(rows, key):
    """Hand-set rows with one clear pixel round them for a line of `key`."""
    image = canvas(max(len(row) for row in rows) + 2, len(rows) + 2)
    stamp(image, rows, 1, 1)
    return outline(image, key)


# ---- the beach things

HEM = []  # where the parasol's ribs end: its little lamps hang there (filled by parasol())


def parasol():
    """Five gores in sight, pink and cream, ribs that end in a point, a pole and the sand heaped at its foot."""
    wide, tall = 82, 66
    image = canvas(wide, tall)
    cx, crown, rim, rx, ry, sag = 40.5, 5, 31, 38.5, 26, 6.5
    # The pole first: the cloth hangs in front of it.
    for y in range(rim, tall - 4):
        for col, key in enumerate("wCs"):
            dot(image, 39 + col, y, key if y > rim + 11 else {"w": "s", "C": "a", "s": "d"}[key])
    cloth = canvas(wide, tall)
    HEM.clear()
    for x in range(wide):
        across = (x + 0.5 - cx) / rx
        if abs(across) > 1:
            continue
        lon_rim = math.degrees(math.asin(across))
        gore = (lon_rim + 90) / 36
        front = rim + sag * math.sqrt(1 - across * across)
        foot = front - 3.0 * math.sin(math.pi * (gore % 1))
        for y in range(tall):
            up = (rim - (y + 0.5)) / ry
            if up > 1 or y + 0.5 > foot:
                continue
            half = rx * math.sqrt(1 - up * up) if up > 0 else rx
            if abs(x + 0.5 - cx) > half:
                continue
            lon = math.degrees(math.asin(max(-1, min(1, (x + 0.5 - cx) / half))))
            pink = int((lon + 90) / 36) % 2 == 0
            light = 0.62 * max(up, 0) - 0.5 * math.sin(math.radians(lon)) * math.sqrt(1 - max(up, 0) ** 2) + 0.34
            level = 0 if light < (-0.02 if pink else 0.1) else (1 if light < 0.66 else 2)
            key = ("P", "m", "m") if pink else ("E", "W", "w")
            key = key[level]
            at = (lon + 90) / 36 % 1
            if min(at, 1 - at) * 36 < 34 / max(half, 1) and abs(lon) < 80:
                key = "P" if pink else "E"  # the rib under the cloth
            if y + 1.5 > foot:
                key = "P" if pink else "F"
            dot(cloth, x, y, key)
    for index in range(1, 5):
        across = math.sin(math.radians(index * 36 - 90))
        HEM.append((round(cx + across * rx - 0.5), round(rim + sag * math.sqrt(1 - across * across))))
    # A bright patch on the lit gores, and the knob on top.
    for x, y in ((24, 13), (25, 12), (26, 11), (27, 11), (22, 16), (23, 14), (21, 18)):
        if key_at(cloth, x, y) == "m":
            dot(cloth, x, y, "1")
    over(image, cloth)
    stamp(image, ["oy", "oo"], 39, crown - 2)
    # The weight it stands on, half sunk.
    ellipse(image, 40.5, tall - 4.5, 8, 2.8, "F")
    ellipse(image, 40.5, tall - 5.5, 8, 2.6, "E")
    ellipse(image, 39.5, tall - 6, 6, 1.4, "W")
    for col, key in enumerate("wCs"):
        rect(image, 39 + col, tall - 9, 1, 4, key)
    rect(image, 39, tall - 5, 3, 1, "a")
    return outline(image, "p")


# Whose bowl it is goes by its colour: rim, side, shade. No red beside a blue.
BOWLS = ("1Rr", "WGe", "1mP", "CUi", "4oB")
BOWL = [
    "...............",
    "...LLLLLLLLL...",
    "..LNNNNNNNNNL..",
    ".LNNNXXXXXNNNL.",
    ".LLNXXXXXXXNLL.",
    "..DLLLLLLLLLD..",
    "..BBBBBBBBBBD..",
    ".BBwBBBBBwBBDD.",
    ".BBBwwwwwBBBDD.",
    "BBBwBBBBBwBBBDD",
    "DDDDDDDDDDDDDDD",
]


def bowls():
    """Five dog bowls in a ruled line, a bone on each, water to the brim and two cubes of ice that stand out of it side
    by side: apart they are a frog's eyes. The middle one gets a slice of lime."""
    step = 18
    image = canvas(step * 5 - 1, 13)
    ice = (((6, 1), (3, 0)), ((9, 0), (6, 1)), ((3, 1), (6, 0)), ((8, 1), (5, 0)), ((4, 0), (7, 1)))
    for index, (rim, side, shade) in enumerate(BOWLS):
        bowl = canvas(17, 13)
        keys = {"L": rim, "B": side, "D": shade}
        stamp(bowl, ["".join(keys.get(key, key) for key in row) for row in BOWL], 1, 1)
        for x, y in ice[index]:
            stamp(bowl, ["www", "wCs", "CCs"], x + 1, y + 1)
        if index == 2:
            stamp(bowl, [".ee.", "egGe", "eGge", ".ee."], 12, 1)
        over(image, outline(bowl, "n"), index * step, 0)
    return image


def towels():
    """Four thick towels folded the same way, one on another; the top one has let a corner go."""
    image = canvas(26, 24)
    pile = (("m", "P", "1", 19, 2), ("W", "E", "w", 21, 1), ("x", "N", "w", 20, 2), ("m", "P", "1", 22, 1))
    for index in range(len(pile) - 1, -1, -1):
        body, shade, light, width, left = pile[index]
        x, y = left, 2 + index * 5
        rect(image, x + 1, y, width - 2, 5, body)
        rect(image, x, y + 1, width, 3, body)
        rect(image, x + 2, y, width - 6, 1, light)
        dot(image, x + 1, y + 1, light)
        # Two layers, one folded into the other: the seam starts at the round back and stays open at the end.
        rect(image, x + 4, y + 2, width - 4, 1, shade)
        dot(image, x + 3, y + 3, shade)
        rect(image, x + width - 1, y + 1, 1, 3, shade)
        rect(image, x + 1, y + 4, width - 2, 1, "p")
    # The loose corner, over the front of the two under it.
    polygon(image, [(15, 4), (22, 4), (21.4, 14), (18, 11)], "m")
    line(image, 16, 5, 20, 13, "P")
    line(image, 21, 5, 21, 13, "P")
    line(image, 17, 5, 19, 9, "1")
    return outline(image, "p")


def spread():
    """The towel laid out, seen from above: broad hems, a bone in the middle, one corner turned."""
    wide, tall = 66, 24
    image = canvas(wide, tall)
    for y in range(tall):
        lean = (tall - 1 - y) * 5 // tall
        for x in range(lean, wide - 5 + lean):
            at = x - lean
            key = "W"
            if at in (4, 5, 6, 9, wide - 15, wide - 12, wide - 11, wide - 10):
                key = "m"
            elif y in (0, tall - 1) or at in (0, wide - 6):
                key = "E"
            elif (x + y * 2) % 9 == 0:
                key = "1"
            dot(image, x, y, key)
    for x in range(1, wide - 6, 2):  # the fringe's shade on the sand
        dot(image, x, tall - 1, "Z")
    stamp(image, [
        ".oo........oo.",
        "otto......otto",
        "otttooooootto.",
        ".otttttttttto.",
        "otttooooootto.",
        "otto......otto",
        ".oo........oo.",
    ], 15, 8)
    return image


def paw_sign():
    """Two posts and a board: a paw, four toes and a pad. It is the whole of the law here."""
    image = canvas(34, 38)
    for x in (6, 25):
        rect(image, x, 15, 3, 21, "6")
        rect(image, x, 15, 1, 21, "t")
        rect(image, x + 2, 15, 1, 21, "B")
    rect(image, 2, 3, 30, 20, "T")
    rect(image, 2, 3, 30, 1, "4")
    rect(image, 2, 3, 1, 20, "4")
    rect(image, 2, 21, 30, 2, "6")
    rect(image, 31, 3, 1, 20, "6")
    for y in (9, 15):
        rect(image, 3, y, 28, 1, "t")
    for i in range(16):
        x, y = 4 + int(noise(i, 5) * 25), 5 + int(noise(i, 6) * 15)
        rect(image, x, y, 2 + int(noise(i, 7) * 3), 1, "t")
    stamp(image, [
        "....pp...pp....",
        "...pppp.pppp...",
        "...pppp.pppp...",
        ".pp.pp...pp.pp.",
        "pppp.......pppp",
        "pppp.ppppp.pppp",
        ".pp.ppppppp.pp.",
        "...ppppppppp...",
        "..ppppppppppp..",
        "..ppppppppppp..",
        "...pppp.pppp...",
    ], 9, 7)
    for x in (4, 29):
        dot(image, x, 5, "d")
        dot(image, x, 20, "d")
    return outline(image, "n")


def radio():
    """A small wireless, turned down low, with its aerial out."""
    return drawn([
        "............d",
        "...........d.",
        "..........d..",
        ".........d...",
        "xxxxxxxxxxxxx",
        "xEEEEExNNNNNN",
        "EaDaDEYwwwowN",
        "EDaDaEYNNNNNN",
        "EaDaDEYyNRNoN",
        "xEEEEEYYYYYYN",
        "NNNNNNNNNNNNN",
    ], "n")


def toy():
    """A chewed green ball, waiting for somebody to throw it."""
    return drawn([".gyg.", "gygGg", "yggGG", "GgGGe", ".Gee."], "k")


# ---- the dogs

def dachshund():
    """The star: as long as two bowls and as low as one, his nose up at her, his collar better than any watch."""
    return drawn([
        "...................333.....",
        ".................3333333...",
        "................3333333333n",
        "...............bb33333k33BB",
        "6..............bbB3333333B.",
        "36............bbbbB333666..",
        ".3............bbbbBB366....",
        ".33...........bbbbB333.....",
        "..3333333333333bbXXx3......",
        "..3TT3333333333XXYy33......",
        "..B33333333333333333366....",
        "..BB333333333333333366.....",
        "..BBBB6666666666B3B66......",
        "..BBbBB........bBB3B.......",
        "..BBb.BB.......bBb.BB......",
        "..666.66.......666.66......",
    ], "k")


def poodle():
    """White, shaved where the fashion says, a ball on each ankle, on her tail and on her head, a pink bow, and her eye
    shut: she has seen enough."""
    return drawn([
        "...............wwwww.......",
        ".............wwwwwwwwC.....",
        ".www.........wwwwwCwwCs....",
        "wwwwC......mmmwCwwwwCCs....",
        "wwwCs......mPmwwwwwCCCs....",
        "wCCCs......mmmCCCCCCsswww..",
        ".CCs..........swwkkwwwwwwkk",
        "..C...........swwwwwwwwCCkk",
        "..wCs.........CswwwCCCCss..",
        ".wwwwC......wwwCsssss......",
        ".wwCwwCs111wwwwwCwCs.......",
        ".wwwwCCs111wwCwwwwwCs......",
        ".CwwCwCs222wwwwwCwCCs......",
        "..CCCss.22.CwwCwwwCss......",
        "...12...sa..sCCCCCss.......",
        "...12...sa...12ssssa.......",
        "...12...sa...12...sa.......",
        "..wwwC.CCCs.wwwC.CCCs......",
        "..wwCs.CCss.wwCs.CCss......",
        "..wwws.sssa.wwws.sssa......",
    ], "k")


def fat_dog():
    """The kind of dog every island has, but washed, brushed and fed: he sits because he has eaten, and his back is a
    hill, wider at the ground than anywhere. The scarf was tied by somebody: it needed the long side of the cloth."""
    return drawn([
        "...55555........................",
        "..5555555bB.....................",
        "..55k555bB33....................",
        ".55kk555bB33.5555...............",
        "nn555555bB33b5555555............",
        "nn555555bBB3b55555555t..........",
        ".n4111155bB3b5555555t55t........",
        "..111115ttbBb555555555t5t.......",
        "...kkk15tttb5555555555t5tt......",
        "...RR5ttt5555555555555t5ttt.....",
        "..NNNNNNNNNN555555555tt5ttt.....",
        "..NXwXXXXNNe55555555ttt5tttt....",
        "...NXXXXNNe1115555ttttttttt6....",
        "..56NXXNNe11111115BBBBBBttt66...",
        "..556NNNe11111111B555555Btt66...",
        "..5561BtB1111111B55555555Btt6...",
        "..5561BtB111111B555555555ttB6.t.",
        "..5564BtB111111B55555555tttB6Btt",
        ".11111B44B44444BBB55555ttt66Bttt",
        ".11111B444B444B11155555tt666Btt.",
    ], "k")


# ---- the lady

def still_duena():
    """She bends to ask hers if he is tired, if he is thirsty, if he would like to sit down."""
    return stage.patched(canvas(32, 32), [
        "..........kkkkkk................",
        "........kkwwwwwwkk..............",
        ".......kwwwwwwwwCCk.............",
        "......kwwwwwwwwwCCk.............",
        ".....kmmmmwwwwwwCCCk............",
        "....kwwPPmmmmmmmPPPkkkk.........",
        "...kwwwwwPPPPPPPPPPCCCCkk.......",
        "..kwwwwwwwwwwwwwwwCCCCCCCk......",
        "..kwCCCCCCCCCCCCCCCCCCssskk.....",
        "..kCssssssssssssssssskkkkRkk....",
        "...kkkkk1TTTT2BBkkkkmmRRRRRRk...",
        ".......knnnTT2BkkmmRRRRRRRRRRk..",
        ".......knlnTT2kkmRRRRRRRRRRRRk..",
        ".......k1TTT2kTkkRRRRRRRRRRRrk..",
        "........krr2kTTTkkrRRRRRRRRRrrk.",
        ".........kkkTTTkkkkrRRRRRRRRrrk.",
        "..........kTT2k.kTkkrrRRRRRRrrk.",
        ".........kTT2k..kTTkkrRRRRRRrrk.",
        ".......kkTT2k....kTTkkRRRRRRRrk.",
        "......kTTT2k......kTTkwwwwwwwwk.",
        "......kTkTk........kTTkRRRRRRrrk",
        ".......k.k..........kkkRRRRRRRrk",
        "......................kwwwwwwwwk",
        "......................kCwCwCwCwk",
        ".......................kTTkkTTk.",
        ".......................kTT.kTTk.".replace(".kTTk.", "kkTTk."),
        ".......................kT2kkT2k.",
        "......................kmmkkmmPk.",
        "......................kkkkkkkkk.",
    ], 2)


# ---- the picture

PARTY = {"at": (226, 76), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"}
# How they came: from the water's edge to the middle of their first row.
TRAIL = ((290, 41), (276, 47), (262, 54), (244, 66), (232, 74))
SHEET, SHADOW, LYING = f"endings/{NAME}.png", "shadows/shadow_12x7.png", "shadows/shadow_23x5.png"
SHACK_SHADOW, PLANTS = "shadows/shadow_64x12.png", "terrain/low_plants.png"
ROWS = ["-----~~~~~~~~~------",
        "..-----------------."] + ["." * 20] * 10
GLYPHS = {"~": 0, "-": 1, ".": 3}
# The game's own shore plants, a cell of their sheet each, and a group of four in each lower corner: beside the words.
GROWING = {"grass": (80, 0, 16, 16), "dry_grass": (96, 0, 16, 16), "creeper": (112, 0, 16, 16),
           "creeper_low": (128, 0, 16, 16)}
CORNERS = (("grass", 13, 148), ("creeper", 25, 154), ("dry_grass", 7, 158), ("creeper_low", 16, 163),
           ("grass", 307, 146), ("creeper_low", 296, 152), ("dry_grass", 314, 156), ("creeper", 304, 160))
# Whose feet stand where: the lady's as a person's (EndingPicture.figure), the dogs' as a prop's.
LADY, POLE, STAR, POODLE, FAT = (140, 80), (92, 70), (111, 84), (24, 102), (297, 85)
# Who each still shows (EndingPropData.host).
HOSTS = {"duena": "duena_salchicha"}


def props():
    """(node, texture, region, at, flat, flip), in the order the flat ones are laid."""
    return [
        ("parasol_shade", SHACK_SHADOW, None, (POLE[0] + 4, POLE[1] + 4), True, False),
        ("spread", SHEET, "spread", (98, 88), True, False),
        ("shadow_duena", SHADOW, None, (LADY[0] + 10, LADY[1] + stage.SHADOW_AT), True, False),
        ("shadow_poodle", LYING, None, (POODLE[0] + 1, POODLE[1] + 2), True, False),
        ("shadow_fat_dog", "shadows/shadow_30x11.png", None, (FAT[0], FAT[1] + 3), True, False),
        ("paw_sign", SHEET, "paw_sign", (22, 58), False, False),
        ("parasol", SHEET, "parasol", POLE, False, False),
        ("towels", SHEET, "towels", (54, 77), False, False),
        ("dachshund", SHEET, "dachshund", STAR, False, False),
        ("duena", SHEET, "duena", (LADY[0], LADY[1] + stage.STILL_AT), False, False),
        ("fat_dog", SHEET, "fat_dog", FAT, False, False),
        ("radio", SHEET, "radio", (50, 97), False, False),
        ("bowls", SHEET, "bowls", (104, 101), False, False),
        ("ball", SHEET, "ball", (170, 98), False, False),
        ("poodle", SHEET, "poodle", POODLE, False, False),
    ] + [(f"plant_{index + 1}", PLANTS, plant, (x, y), False, False) for index, (plant, x, y) in enumerate(CORNERS)]


def lamps():
    """The lamps at the ends of the parasol's ribs, in the picture's px."""
    parasol()
    return tuple((POLE[0] - 41 + x, POLE[1] - 66 + y + 1) for x, y in HEM)


def built():
    """The finished sheet and where each piece lies on it, the plants' cells on their own sheets too."""
    sheet, regions = stage.sheet_of({
        "parasol": (parasol(), 0, 0), "paw_sign": (paw_sign(), 84, 0), "poodle": (poodle(), 120, 0),
        "duena": (still_duena(), 150, 0), "spread": (spread(), 84, 42), "fat_dog": (fat_dog(), 152, 42),
        "bowls": (bowls(), 0, 68), "dachshund": (dachshund(), 91, 68), "towels": (towels(), 122, 68),
        "radio": (radio(), 150, 76), "ball": (toy(), 168, 76)}, WIDE)
    return sheet, regions | GROWING


def check(made):
    """Stops at the first pixel that breaks docs/ART_RULES.md. The towel laid out lies flat on the sand: no line."""
    sheet, regions = made
    for name, where in regions.items():
        found = [] if name in GROWING else kit.problems(
            kit.cut(sheet, *where), () if name == "spread" else ("k", "n", "p"), name)
        if found:
            raise SystemExit("\n".join(found))


def composed(count, made=None):
    """The picture with `count` people arrived."""
    sheet, regions = made or built()
    return stage.picture(NAME, props(), {SHEET: sheet}, regions, PARTY, count, lamps(), trail=TRAIL)


## What the card says in the board of the whole screen: the first page and the first of its first scene (lines.md).
SAID = (
    "Todos.",
    "Agua fría, sombra, toallas y musiquita suave. El cartel dice que to' eso es pa' los perros.",
    "Una señora se agacha a preguntarle al suyo si 'tá cansado, si tiene sed, si se quiere sentar.")


def boards(made):
    """The picture with 1, 4 and 9 people and the box of the words; a whole screen with the game's landing card; the
    sheet; everything close."""
    for count in (1, 4, 9):
        kit.write(kit.scaled(stage.with_words(composed(count, made)), 4), f"caimos_perros_{count}", kit.BOARDS)
    screen = kit.scaled(composed(4, made), 2)
    over(screen, png.read_png(kit.CAPTURES / f"{caimos_a.CARD}.png"))
    caimos_a.words(screen, SAID[0], SAID[1:])
    kit.write(kit.scaled(screen, 2), "caimos_perros_pantalla", kit.BOARDS)
    sheet, regions = made
    back = canvas(sheet.width, sheet.height, "e")
    over(back, sheet)
    kit.write(kit.scaled(back, 4), "caimos_perros_hoja", kit.BOARDS)
    sand = kit.ground("beach", 64, 64)
    part = {name: kit.cut(sheet, *where) for name, where in regions.items()}
    player = kit.pose(kit.person(hair="hair_1"), "down")
    kit.write(kit.scaled(kit.stacked([
        stage.on_ground(sand, [player] + [part[name] for name in ("dachshund", "duena", "poodle", "fat_dog", "ball",
                                                                  "paw_sign")]),
        stage.on_ground(sand, [player] + [part[name] for name in ("bowls", "radio", "towels", "spread")], 7)], 2), 5),
        "caimos_perros_cerca", kit.BOARDS)


def main():
    made = built()
    check(made)
    kit.write(made[0], NAME)
    stage.write_data(NAME, ROWS, GLYPHS, props(), made[1], PARTY, lamps(), HOSTS, TRAIL)
    if (stage.DATA / f"{NAME}_ground.png").is_file():
        boards(made)
    return 0


if __name__ == "__main__":
    sys.exit(main())
