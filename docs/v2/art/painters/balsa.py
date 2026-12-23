"""Paints what comes with the clerk and the seller of `y-la-balsa`: the beach umbrella, the three folding
windows, the raft's chain and seal, the people and their two gestures (docs/v2/art/y-la-balsa.md).

Usage: python3 -I docs/v2/art/painters/balsa.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import gestures  # noqa: E402
import letters  # noqa: E402
import png  # noqa: E402
from paint import RGBA, canvas, dot, key_at, line, mirrored, noise, outline, over, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent

# --- the umbrella ---------------------------------------------------------------------------------
# A cell is 40x52 and its foot, where the pole goes into the sand, is the bottom of column UMBRELLA_FOOT.

UMBRELLA = (40, 52)
UMBRELLA_FOOT = 20
CANOPY = (
    "..................nn....................",
    ".............nnnnntBnnnnn...............",
    "..........nnneeOO1WWeeeSSnnn............",
    "........nnOOO11OO1WWeeeSWWWSnnn.........",
    "......nnOO111OOOe1WWWeeeeWWWWSenn.......",
    ".....nO1111OOOOee1WWWeeeeeWWWWSnCn......",
    "....n11111OOOOee11WWWWeeeeeWWWWnsan.....",
    "...n11111OOOOeee1WWWWWeeeeeeWWWS6n......",
    "..n11111OOOOeeee1WWWWWeeeeeeeWWS66n.....",
    ".n11111OOOOeeeee1W6S6S6eeeeeeWWS66n.....",
    ".n1111WOOOeeeee1W6KKKKK6eeeeeeWSS66n....",
    "n11111WOOeeeeee1WSKM8M8SeeeeeeSWS66n....",
    "n1111WWOOeeeeee1W68MKM86eeeeeeeSWS66n...",
    "n1111WWOeeeeeeeWWSKM8M8SSeeeeeeSSSS66n..",
    "n111WWWeeeeeeeeWWW68M8M6SeeeeeeeSSS66n..",
    "n11WWWSeeeeeeeeWWWW6S6S6SeeeeeeeSSS666n.",
    "nWWWSSSeeeeeeee6WWWWWWSSSeeeeee77SSS66n.",
    ".nhSS66eeeeeee7hWWWWSSSSSSeeee777nSS666n",
    "..n6hhh7777777hhSSSSS66666neen7nn.nS66an",
    "..nhS6hS6hS6hS6hSnnnnnnnnn.nn.n....n66sn",
    "...n4n6nSn6n4n6nSn..................nnan",
    "....n.n.n.n.n.n.n.....................n.",
)
# The little heap that holds it, open to the sand it is made of: it has no line round it.
MOUND = (
    ".....WWWW.....",
    "...WWSSSSZZ...",
    "..WSSSSSSSZZ..",
    ".WSSZSSSSSZZ6.",
    "..6ZZ6ZZZ66...",
)


def canopy():
    """The cloth, seen from in front and a little above."""
    image = canvas(*UMBRELLA)
    stamp(image, CANOPY, 0, 0)
    return image


def pole():
    """The stick, planted a little askew, with the shade of the cloth on its top and its heap of sand."""
    image = canvas(*UMBRELLA)
    foot = UMBRELLA[1] - 1
    for y in range(8, foot - 1):
        x = UMBRELLA_FOOT - 1 - (foot - 2 - y) // 20
        dark = y < 26
        dot(image, x, y, "t" if dark else "W" if noise(y // 3, 5) > 0.2 else "S")
        dot(image, x + 1, y, "B" if dark else "6")
    joint = foot - 2 - 20
    stamp(image, ("Cs", "sa"), UMBRELLA_FOOT - 2, joint - 1)
    outline(image, "p")
    stamp(image, MOUND, UMBRELLA_FOOT - 7, foot - 4)
    return image


# --- the windows ----------------------------------------------------------------------------------
# A cell is 24x52; the feet of the frame are its bottom row and its middle is between columns 11 and 12.
# The clerk stands behind it with his feet on row 46, so row 17 is the top of his tallest cap and row 38, the
# counter, is at his belt: the opening (OPEN: x, y, width, height) is as wide as he is.

WINDOW = (24, 52)
OPEN = (5, 17, 14, 21)
# Each window's paint, dark to light, and what shows of the wood where it has come off.
PAINTS = ("qveO", "i79M", "Bht4")
BARE = "6"
DIGITS = {
    1: ("..nn..", ".nnn..", "..nn..", "..nn..", "..nn..", "..nn..", ".nnnn."),
    2: (".nnnn.", "nn..nn", "....nn", "...nn.", "..nn..", ".nn...", "nnnnnn"),
    3: (".nnnn.", "nn..nn", "....nn", "..nnn.", "....nn", "nn..nn", ".nnnn."),
}
# What he left on each counter, with its column: the stamp and its pad, the bell, the papers on their spike.
ON_COUNTER = {
    1: (((".RRr.", ".Rrr.", "..T..", "bbbbb"), 6), (("PPPPP", "iiiii"), 13)),
    2: ((("....s....", "..wwCss..", ".wwCCssa.", "ddddddddd"), 6),),
    3: ((("wwwwC", "CsssC", "wwwwC", "Cssss"), 5),),
}
PLATE = (
    "pppppppppp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pwwwwwwwCp",
    "pCCCCCCCsp",
    "pppppppppp",
)
# The little card he hangs on a shut window: he is having a coffee.
CARD = (
    ".....p.....",
    "....p.p....",
    "ppppppppppp",
    "p1111161WWp",
    "p1111161WWp",
    "p1111611WWp",
    "p1bbbbbb1Wp",
    "p1R1RRR1RWp",
    "p1RRRRR1RWp",
    "p1rRRRRR1Wp",
    "p11rrrr11Wp",
    "p16666666Wp",
    "pSSSSSSSSSp",
    "ppppppppppp",
)


def _painted(image, x, y, width, height, ramp, salt):
    """Boards with old paint: lit on the top and the left, worn to the wood here and there."""
    for yy in range(height):
        for xx in range(width):
            tone = 3 if yy == 0 or (width < 4 and xx == 0) else 1 if yy == height - 1 or xx == width - 1 else 2
            worn = noise((x + xx) // 2, (y + yy) // 3, salt) > 0.86
            dot(image, x + xx, y + yy, BARE if worn else ramp[tone])


def window(number, closed=False):
    """One of the clerk's windows, open for him to stand in, or shut with his little card on it."""
    ramp = PAINTS[number - 1]
    image = canvas(*WINDOW)
    x, y, width, height = OPEN
    counter = y + height
    # the crossed legs, the far one in shade
    for left, right, light, dark in ((19, 4, 1, 1), (4, 19, 3, 2)):
        for row in range(8):
            at = left + round((right - left) * row / 7)
            for wide in range(3):
                dot(image, at - 1 + wide, counter + 5 + row, ramp[light] if wide == 0 else ramp[dark])
    # the posts
    for left in (x - 2, x + width + 1):
        _painted(image, left, y - 5, 1, 31, ramp, number)
    if closed:
        for row in range(y - 2, counter):
            rect(image, x, row, width, 1, (ramp[2], ramp[1], ramp[3])[(row - y) % 3])
    # the awning: stripes of its paint and of cream, longer in the middle of each
    for column in range(18):
        stripe = column // 3 % 2
        light, body, shade = (ramp[3], ramp[2], ramp[1]) if stripe == 0 else ("1", "W", "S")
        for row in range(6 if column % 3 == 1 else 5):
            dot(image, 3 + column, y - 7 + row, light if row == 0 else shade if row > 3 else body)
    # the counter, wider than a hand
    rect(image, 3, counter, 18, 2, ramp[3])
    rect(image, 3, counter + 2, 18, 2, ramp[2])
    rect(image, 3, counter + 4, 18, 1, ramp[1])
    for worn in range(3):
        at = 4 + int(noise(number, worn, 9) * 14)
        rect(image, at, counter + worn + 1, 2 + worn % 2, 1, BARE)
    outline(image, "p")
    if closed:
        for row in range(y - 1, counter):
            dot(image, x - 1, row, "p")
            dot(image, x + width, row, "p")
        for column in range(18):
            dot(image, 3 + column, y - 1 if column % 3 == 1 else y - 2, "p")
        stamp(image, CARD, 6, y + 3)
    stamp(image, PLATE, 7, 1)
    stamp(image, DIGITS[number], 9, 3)
    if not closed:
        rect(image, x - 1, counter, width + 2, 1, ramp[3])
        rect(image, x - 1, y - 1, 1, height + 1, "p")
        rect(image, x + width, y - 1, 1, height + 1, "p")
        for rows, left in ON_COUNTER[number]:
            thing = canvas(*WINDOW)
            stamp(thing, rows, left, counter + 1 - len(rows))
            outline(thing, "p")
            # its last row stands on the counter's top, so the line under it is only a shade of the paint
            for column in range(WINDOW[0]):
                if thing.alpha(column, counter + 1):
                    dot(thing, column, counter + 1, ramp[1])
            over(image, thing)
    return image


# The three of them shut, one on another and tied: what he comes and goes with. The number is a small one, so its
# card has an edge all round and two clear columns at each side of the digit: closer, the edge and it make a letter.
FOLDED = (
    "..pppppppppppppppppppp..",
    ".pOO56OpwwwwwwwCpO56OOp.",
    ".pee56epwwwnnwwCpe56eep.",
    ".pvv56vpwwnnnwwCpv56vvp.",
    "ppppB6ppwwwnnwwCppB6pppp",
    "pMMM56MpwwwnnwwCpM56MM9p",
    "p777567pCCCCCCCsp75677ip",
    "ppppB6ppppppppppppB6pppp",
    "p444564444444444445644tp",
    "phhh56hhhhhhhhhhhh56hhBp",
    "pppppppppppppppppppppppp",
)


# The bundle alone, in its cell: a clear row over it makes it an even 12 tall, so that in his hands (drawn from its
# middle) it lies on whole pixels.
BUNDLE = (0, WINDOW[1] - 12, WINDOW[0], 12)


def folded():
    image = canvas(*WINDOW)
    stamp(image, FOLDED, 0, WINDOW[1] - len(FOLDED))
    return image


def windows():
    return kit.side_by_side([window(1), window(2), window(3), folded(), window(1, True), window(2, True),
                             window(3, True)])


# --- the chain ------------------------------------------------------------------------------------
# Drawn in a cell of the raft's own size and laid on it at the same corner. The box and the stove stand in front
# of one third of the raft or of the other (columns 16 to 39 or 56 to 79), so what tells the story, the paper and the
# lock, keeps with its line between the two SEAL_COLUMNS.

RAFT = (96, 64)
SEAL_COLUMNS = (41, 55)
RING = (
    ".CCs.",
    "CnnCs",
    "snnna",
    ".saa.",
)
EDGE_ON = (
    "CCCCs",
    "saaaa",
)
PADLOCK = (
    "...sssss...",
    "..sCnnnas..",
    "..Cn...na..",
    "..Cn...na..",
    ".44444444t.",
    "4ttttttttth",
    "4tttnnnttth",
    "4tttnnnttth",
    "4ttttntttth",
    "tttttntttth",
    "thhhhhhhhhh",
    ".hhhhhhhhh.",
)
SEAL = (
    "...........wC",
    "......wwwwwwC",
    ".wwwwwwwPPPwC",
    "wwsssswPwwwPC",
    ".wwwwwwPwPwPC",
    "wwssswwPwwwPC",
    "wwwwwwwwPPPw.",
    "Cwwwwwwwwwww.",
    ".CCCCCCCC....",
)


def _hang(x):
    """Where the chain hangs at a column: fast to the tubes at both ends and low in the middle."""
    return round(23 + 14 * (1 - ((x - 47.5) / 42) ** 2))


def chain():
    image = canvas(*RAFT)
    for index in range(12):
        x = 8 + index * 7
        piece = canvas(*RAFT)
        stamp(piece, EDGE_ON, x, _hang(x + 2) - 1)
        over(image, outline(piece, "n"))
    for index in range(13):
        x = 4 + index * 7
        piece = canvas(*RAFT)
        stamp(piece, RING, x, _hang(x + 2) - 2)
        over(image, outline(piece, "n"))
    lock = canvas(*RAFT)
    stamp(lock, PADLOCK, SEAL_COLUMNS[0] + 1, 38)
    over(image, outline(lock, "n"))
    seal = canvas(*RAFT)
    stamp(seal, SEAL, SEAL_COLUMNS[0] + 1, 28)
    over(image, outline(seal, "n"))
    return image


# --- the people -----------------------------------------------------------------------------------
# Heads, clothes, the folder and the bag are drawn in people_balsa.json and made by the companions recipe, so
# they walk, crouch and lie as everybody does. Here: who wears what, and their two gestures.

RECIPE = HERE / "people_balsa.json"
PEOPLE = kit.SHEETS / "people"
CLERK_HEADS = ("hair_funcionario", "hair_funcionario_visera", "hair_funcionario_orejeras", "hair_funcionario_casco")
CLERK_CLOTH = ("#ffffff", "#fae8c4", "#cdc5b3", "#a8a091")
SELLER_CLOTH = ("#d77bba", "#76428a", "#3f3f74", "#222034")
CUSTOMER_CLOTH = ("#99e550", "#6abe30", "#37946e", "#2a5578")


def clerk(cap=0):
    """His whole sheet: bareheaded (0) or with the cap of a window (1 to 3)."""
    return kit.person("body_man", 0, "outfit_funcionario", CLERK_HEADS[cap], "item_carpeta_funcionario", CLERK_CLOTH,
                      PEOPLE)


def seller():
    return kit.person("body_man", 1, "outfit_vendedor", "hair_vendedor", "", SELLER_CLOTH, PEOPLE)


def customer():
    return kit.person("body_man", 2, "outfit_cliente", "hair_cliente", "item_jaba_cliente", CUSTOMER_CLOTH, PEOPLE)


# Their two gestures are written as the game writes everybody's (tools/art/gestures.txt): only the arms are drawn, in
# the look's own skin and cloth, over its standing cell.
GESTURES = HERE / "gestures_balsa.txt"


def gesture(name, sheet, skin, cloth):
    """The frames of a gesture on a finished sheet, as GesturePainter lays them: the head moved, then the arms."""
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    colours.update({key: ramps.get(at, skin)[:3] + (255,) for at, key in enumerate("WXYZ")})
    colours.update({key: png.parse_colour(text)[:3] + (255,) for key, text in zip("1234", cloth)})
    made = gestures.settle(gestures.parse(GESTURES.read_text(encoding="utf-8")))
    out = []
    for frame in next(one for one in made if one.name == name).frames:
        standing = kit.cut(sheet, frame.source[0] * 32, frame.source[1] * 32, 32, 32)
        image = kit.cut(standing, 0, 18, 32, 14)
        whole = canvas(32, 32)
        over(whole, image, 0, 18)
        over(whole, kit.cut(standing, 0, 0, 32, 18), *frame.head)
        for (x, y), key in frame.pixels.items():
            whole.set(x, y, colours[key])
        out.append(whole)
    return out


def selling():
    """The seller with his hand on a raft at his right hand, our left; mirrored for a raft at our right."""
    return gesture("vende", seller(), 1, SELLER_CLOTH)


def asking():
    """The customer with his empty bag held out to our right."""
    return gesture("jaba", customer(), 2, CUSTOMER_CLOTH)


# --- the boards -----------------------------------------------------------------------------------

STRUCTURES = kit.ART / "structures"
SIT = (6, 0)


def shade():
    """The umbrella's shade on the ground, as tools/art/fx.py draws every shadow: black at 78 of 255."""
    image = png.blank(34, 12)
    for y in range(12):
        for x in range(34):
            if ((x + 0.5 - 17) / 17) ** 2 + ((y + 0.5 - 6) / 6) ** 2 <= 1:
                image.set(x, y, (0, 0, 0, 78))
    return image


def dim(image, shadow, x, y):
    """`shadow` laid on a finished ground, with what it lets through."""
    for yy in range(shadow.height):
        for xx in range(shadow.width):
            alpha = shadow.alpha(xx, yy)
            if alpha and 0 <= x + xx < image.width and 0 <= y + yy < image.height:
                left = (255 - alpha) / 255
                image.set(x + xx, y + yy, tuple(round(v * left) for v in image.get(x + xx, y + yy)[:3]) + (255,))


def stand(image, figure, x, y, shadow=True):
    """A person whose place in the world is x, y: the cell is 16 left and 27 up of it, as the game draws it."""
    if shadow:
        dim(image, png.read_png(kit.ART / "shadows" / "shadow_12x7.png"), x - 6, y - 2)
    over(image, figure, x - 16, y - 27)


def put(image, picture, x, y):
    """A thing whose place is x, y: its foot is 5 px under it (SetPiecePeople.FOOT_PX)."""
    over(image, picture, x - picture.width // 2, y + 5 - picture.height)


def asleep(sheet):
    """How whoever rests is drawn: the crouch with its eyes shut (the gesture `nap`)."""
    image = kit.cut(sheet, SIT[0] * 32, SIT[1] * 32, 32, 32)
    for y in range(32):
        for x in range(32):
            if key_at(image, x, y) == "w" and y > 12:
                dot(image, x, y, key_at(image, x, y + 2) if key_at(image, x, y + 2) in "B3b2T" else "b")
    return image


def umbrella(image, x, y, under=(), beside=()):
    """The umbrella at x, y; `under` are (figure, x, y) drawn between its two pictures by their y."""
    dim(image, shade(), x - 15, y + 5 - 9)
    things = [(y, None, x)] + [(fy, figure, fx) for figure, fx, fy in tuple(under) + tuple(beside)]
    for fy, figure, fx in sorted(things, key=lambda thing: thing[0]):
        if figure is None:
            put(image, pole(), x, y)
        else:
            stand(image, figure, fx, fy)
    put(image, canopy(), x, y)


def at_window(image, number, x, y, cap):
    """Window `number` at x, y with the clerk in it: 4 px behind the window's own place."""
    if cap is not None:
        stand(image, kit.pose(clerk(cap), "down"), x, y - 4, False)
    put(image, window(number, cap is None), x, y)


def raft(image, x, y, side, state=0, fittings=(), base=True, held=True):
    """A raft ashore as the game draws it: its site at x, y, leaning to `side` (1 east), and what is on it."""
    left, top = x + side * 36 - 48, y + 5 - 64
    sheet = png.read_png(STRUCTURES / "raft_fittings.png")

    def fit(index, dx, dy, flip=False):
        piece = kit.cut(sheet, index * 80, 0, 80, 48)
        over(image, mirrored(piece) if flip else piece, left + 48 + dx - 40, top + 32 + dy - 24)
    dim(image, png.read_png(kit.ART / "shadows" / "shadow_84x22.png"), left + 7, top + 45)
    if "toldo" in fittings:
        fit(0, 0, -37)
    if "relleno" in fittings:
        fit(4, 0, -24)
    over(image, kit.cut(png.read_png(STRUCTURES / "raft.png"), state * 96, 0, 96, 64), left, top)
    if "defensas" in fittings:
        fit(1, -40, -5)
        fit(1, 40, -5, True)
    if "clavazon" in fittings:
        fit(2, -26, 13)
        fit(2, 26, 13)
    if "tanque" in fittings:
        fit(3, 0, 20)
    if held:
        over(image, chain(), left, top)
    if base:
        stove = kit.cut(png.read_png(STRUCTURES / "raft_stove.png"), 0, 0, 16, 16)
        box = kit.cut(png.read_png(STRUCTURES / "raft_locker.png"), 0, 0, 24, 24)
        things = [(y + side * 16, box), (y - side * 16, stove)]
        for foot, thing in sorted(things, key=lambda pair: pair[0]):
            over(image, thing, x + side * 16 - thing.width // 2, foot - thing.height)


ALL_FITTINGS = ("toldo", "relleno", "defensas", "clavazon", "tanque")
HEIGHT = 320


def board_things():
    """All of it at five times its size, by day: the umbrella and who is under it, the windows, the raft."""
    blue, yellow = kit.person(hair="hair_1"), kit.person(hair="hair_0", cloth=kit.PLAYERS["yellow"], skin=2)
    top = kit.ground("beach", HEIGHT, 72)
    stand(top, kit.pose(blue), 20, 60)
    umbrella(top, 64, 58, ((kit.pose(clerk(0)), 48, 58), (asleep(yellow), 80, 60)))
    over(top, folded(), 98, 63 - WINDOW[1])
    for number in (1, 2, 3):
        at_window(top, number, 114 + number * 28, 58, number)
        at_window(top, number, 206 + number * 28, 58, None)
    low = kit.ground("beach", HEIGHT, 122)
    raft(low, 22, 96, 1, 0, (), False)
    raft(low, 298, 96, -1, 1, ("toldo", "relleno", "defensas", "clavazon", "tanque"))
    stand(low, kit.pose(blue), 150, 96)
    for index, picture in enumerate((pole(), canopy())):
        over(low, picture, 118 + index * 42, 8)
    kit.write(kit.scaled(kit.stacked([top, low], 1), 5), "balsa_cosas", kit.BOARDS)
    dark = [kit.at_hour(strip, "night") for strip in (top, low)]
    kit.write(kit.scaled(kit.stacked(dark, 1), 5), "balsa_cosas_noche", kit.BOARDS)


def board_caps():
    """His bare head and the three caps at one, two and five times their size, alone and at their windows, by day
    and by night."""
    strips = []
    for times, tall in ((1, 64), (2, 64)):
        ground = kit.ground("beach", 640 // times, tall)
        at, foot = 20, tall - 8
        for cap in (0, 1, 2, 3):
            stand(ground, kit.pose(clerk(cap)), at, foot)
            at += 30
        for number in (1, 2, 3):
            at_window(ground, number, at + 12, foot, number)
            stand(ground, kit.pose(kit.person(hair="hair_1"), "up"), at + 12, foot + 18)
            at += 60
        strips.append(kit.scaled(kit.side_by_side([ground, kit.at_hour(ground, "night")]), times))
    ground = kit.ground("beach", 256, 38)
    for index in range(8):
        stand(ground, kit.pose(clerk(index // 2), ("down", "side")[index % 2]), 20 + index * 30, 30)
    strips.append(kit.scaled(ground, 5))
    kit.write(kit.stacked(strips, 4), "balsa_gorras", kit.BOARDS)


# Where the seller and his customer stand by a raft that leans east, from its site (mirrored for west), in px:
# the cell past the raft's end, drawn 3 px nearer to it so that his hand is on it, and two cells further out.
SELLER_AT, CUSTOMER_AT = 93, 128


def sale(image, x, y, side, frame=0):
    man, buyer = selling()[frame], asking()[frame]
    stand(image, man if side > 0 else mirrored(man), x + side * SELLER_AT, y)
    stand(image, mirrored(buyer) if side > 0 else buyer, x + side * CUSTOMER_AT, y)


def board_people():
    """The three of them walking the three ways, their two gestures, the clerk with his load, and the sale
    on both sides of a raft."""
    walk = kit.ground("beach", HEIGHT, 38)
    for index, sheet in enumerate((clerk(), seller(), customer())):
        for turn, name in enumerate(("down", "side", "up")):
            stand(walk, kit.pose(sheet, name), 20 + index * 106 + turn * 32, 30)
    pictures = kit.ground("beach", HEIGHT, 38)
    stand(pictures, kit.pose(kit.person(hair="hair_1")), 24, 30)
    for index, figure in enumerate(selling() + asking()):
        stand(pictures, figure, 70 + index * 48, 30)
    # he comes and goes with his three windows: BalseroMate's `carried`, 6 px over his place
    for index, name in enumerate(("side", "down")):
        stand(pictures, kit.pose(clerk(), name, 1), 262 + index * 34, 30)
        over(pictures, kit.cut(folded(), *BUNDLE), 262 + index * 34 - BUNDLE[2] // 2, 30 - 6 - BUNDLE[3] // 2)
    trade = kit.ground("beach", HEIGHT, 88)
    raft(trade, 14, 76, 1, 0, (), False, False)
    sale(trade, 14, 76, 1)
    raft(trade, 306, 76, -1, 2, (), False, False)
    sale(trade, 306, 76, -1, 1)
    kit.write(kit.scaled(kit.stacked([walk, pictures, trade], 1), 5), "balsa_gente", kit.BOARDS)


# --- the words ------------------------------------------------------------------------------------
# What the game writes over all this, laid as CallWindows and InteractPrompt lay it, to see that nothing covers
# anything. A number is counted from the place of the window or the umbrella, up for his words and down for the prompt.

SMALL = letters.build(letters.DEFAULT_LETTERS)[0][1]
WORDS_OVER, PROMPT_UNDER = 50, 30
WORDS_PX, ROW, TAIL = 160, 10, 3
KEY = "[E]"


def width(text):
    """How wide the game writes `text`; the key it starts with is one drawn cap."""
    cap = SMALL[2]["E"].advance if text.startswith(KEY) else 0
    return cap + letters.width_of(text[len(KEY) if cap else 0:], SMALL[1])


def rows_of(text, most):
    """`text` in the rows it takes at `most` px, all about as long (HudStyle.balance)."""
    def broken(wide):
        rows = [""]
        for word in text.split(" "):
            longer = f"{rows[-1]} {word}".strip()
            if rows[-1] and width(longer) > wide:
                rows.append(word)
            else:
                rows[-1] = longer
        return rows
    fewest = len(broken(most))
    narrow = max(width(word) for word in text.split(" "))
    return broken(next(wide for wide in range(narrow, most + 1) if len(broken(wide)) == fewest))


def written(image, text, x, top):
    """A row of the HUD's own letters with its shade, in a row that starts at `top`."""
    for shift, key in ((1, "n"), (0, "1")):
        at, line, rest = x + shift, top + 8 + shift, text
        if text.startswith(KEY):
            cap = SMALL[2]["E"]
            for px, py in cap.pixels():
                dot(image, at + px, line - 1 - py, key)
            at, rest = at + cap.advance, text[len(KEY):]
        letters.draw(image, rest, at, line, SMALL[1], RGBA[key])


def plate(image, x, y, wide, tall):
    """The HUD's thin dark window: its corners cut, and 6 parts of 100 of what is under it."""
    for yy in range(tall):
        for xx in range(wide):
            if not (xx in (0, wide - 1) and yy in (0, tall - 1)):
                under = image.get(x + xx, y + yy)
                image.set(x + xx, y + yy, tuple(round(v * 0.06 + n * 0.94) for v, n in zip(under, RGBA["n"])))


def said(image, text, x, y):
    """His words over the point x, y, with the window's little tail."""
    rows = rows_of(text, WORDS_PX)
    wide, tall = max(map(width, rows)) + 8, len(rows) * ROW
    left, top = x - wide // 2, y - TAIL - tall
    plate(image, left, top, wide, tall)
    for index, row in enumerate(rows):
        written(image, row, left + 4 + (wide - 8 - width(row)) // 2, top + index * ROW)
    for step in range(TAIL):
        rect(image, x - 2 + step, top + tall + step, 5 - 2 * step, 1, "n")


def prompt(image, text, x, top):
    """What a press does, for a press that is held: its ring stands beside the key."""
    wide = width(text) + 18
    left = x - wide // 2
    plate(image, left, top, wide, ROW)
    for yy in range(10):
        for xx in range(10):
            if 3 <= math.hypot(xx - 4.5, yy - 4.5) <= 5:
                dot(image, left + 3 + xx, top + yy, "i")
    written(image, text, left + 15, top)


def goal(image, text):
    """The goal row under the clock."""
    wide = width(text) + 16
    left = 320 - wide // 2
    plate(image, left, 32, wide, ROW)
    over(image, png.read_png(kit.ART / "ui" / "goal_mark.png"), left + 3, 32)
    written(image, text, left + 12, 32)


# --- the whole screens ----------------------------------------------------------------------------
# The world is a capture of a reef island (scratchpad isl/ by day, isln/ by night), cleared of the raft's empty
# site and of what lay on it; places are the island's own pixels, at the middle of their cells.

ISLAND = "reef_traps_plain_3"
VIEW = (0, 708, 640, 360)
# What a screen has over the world (x, y, w, h): the meters, the day, the bag, the two plates beside it.
HUD = ((4, 4, 132, 56), (206, 4, 228, 26), (151, 329, 338, 29), (491, 327, 46, 10), (491, 339, 63, 10))
# The light a person carries at night, as the capture has it: rings by distance from them, then the dark.
RINGS = ((22, (1.0, 1.0, 1.0)), (30, (0.74, 0.73, 0.76)), (38, (0.47, 0.47, 0.51)))
DARK = (0.2, 0.2, 0.25)
RAFT_AT, SHADE_AT, CLERK_AT, REST_AT = (200, 936), (328, 936), (312, 936), (344, 952)
WINDOWS_AT = ((152, 808), (424, 936), (232, 792))


def cleared(island):
    """The island with plain ground where the site's ropes, its planks, its signpost and the finds lay, and its
    shore without the frigate bird that flew over it."""
    out = island.copy()
    beach = kit.ground("beach", 64, 64)
    for x, y, width, height in ((176, 859, 48, 32), (176, 889, 101, 38), (277, 908, 13, 19), (190, 926, 100, 17),
                                (238, 940, 20, 20), (158, 827, 18, 20), (160, 874, 16, 20)):
        for yy in range(y, y + height):
            edge = 201 + (yy - 862) // 14 + round(noise(yy // 3, 4) * 2) if yy > 832 else 0
            for xx in range(x, x + width):
                damp = island.get(176 + (xx - 176) % 23, 846 + (yy - 846) % 13)
                out.set(xx, yy, damp if xx < edge else beach.get(xx % 64, yy % 64))
    # the slab of rock that comes in under the raft's far corner
    for xx in range(243, 284):
        for yy in range(884, 894):
            if xx > 270:
                out.set(xx, yy, island.get(xx, yy - 12))
            elif yy < 891:
                out.set(xx, yy, island.get(xx, yy if yy < 888 else yy - 4))
            elif yy == 891:
                dot(out, xx, yy, "q" if xx > 246 else "W")
    for xx in range(131, 173):
        for yy in range(741, 761):
            if key_at(island, xx, yy) in "knqiu7rRas?" or (xx > 160 and key_at(island, xx, yy) == "w"):
                dot(out, xx, yy, "Y" if xx < 146 else "w" if xx < 150 else "Z" if xx < 152 else "S")
    return out


def finish(island, hour, lights=(), corner=VIEW[:2]):
    """The 640x360 screen: the world cut to the camera, the hour, the lights and the captured HUD over it."""
    (x0, y0), (width, height) = corner, VIEW[2:]
    view = kit.cut(island, x0, y0, width, height)
    if hour == "night":
        view = kit.at_hour(view, "night")
        for y in range(height):
            for x in range(width):
                near = min(math.hypot(x + x0 - lx, y + y0 - ly + 6) for lx, ly in lights)
                share = next((level for reach, level in RINGS if near < reach), DARK)
                r, g, b, a = view.get(x, y)
                view.set(x, y, (round(r * share[0]), round(g * share[1]), round(b * share[2]), a))
    shot = png.read_png((kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES) / f"{ISLAND}_frame.png")
    for x, y, w, h in HUD:
        over(view, kit.cut(shot, x, y, w, h), x, y)
    return view


def screens():
    blue = kit.person(hair="hair_1", cloth=kit.PLAYERS["blue"], skin=1)
    yellow = kit.person(hair="hair_0", cloth=kit.PLAYERS["yellow"], skin=2)
    bare = cleared(png.read_png(kit.CAPTURES / f"{ISLAND}.png"))

    def place(at_number=0):
        """The clerk's office: his windows, him at one of them, and the raft he holds."""
        island = bare.copy()
        for number in (3, 1, 2):
            at_window(island, number, *WINDOWS_AT[number - 1], number if number == at_number else None)
        raft(island, *RAFT_AT, 1, 0, ALL_FITTINGS)
        return island

    def asking_at(number):
        return WINDOWS_AT[number - 1][0], WINDOWS_AT[number - 1][1] + 16

    # By day he is at window 2, in the cap of window 2; one of the two rests in the shade meanwhile.
    day = place(2)
    stand(day, kit.pose(yellow, "up"), *asking_at(2))
    umbrella(day, *SHADE_AT, ((asleep(blue), *REST_AT),))
    kit.write(kit.scaled(finish(day, "day"), 2), "balsa_pantalla_dia", kit.BOARDS)
    # At night he is back in his own shade, bareheaded, and window 2 has its card on it.
    night = place()
    stand(night, kit.pose(yellow, "up"), *asking_at(2))
    umbrella(night, *SHADE_AT, ((kit.pose(clerk(0)), *CLERK_AT), (asleep(blue), *REST_AT)))
    lit = finish(night, "night", (REST_AT, asking_at(2)))
    kit.write(kit.scaled(lit, 2), "balsa_pantalla_noche", kit.BOARDS)
    # The other visit: the seller, who has a raft to sell, and a customer. The two players look on.
    trade = bare.copy()
    raft(trade, *RAFT_AT, 1, 0, ALL_FITTINGS, True, False)
    sale(trade, *RAFT_AT, 1)
    stand(trade, kit.pose(yellow, "up"), 280, 968)
    stand(trade, mirrored(kit.pose(blue, "side")), 360, 920)
    kit.write(kit.scaled(finish(trade, "day"), 2), "balsa_pantalla_venta", kit.BOARDS)
    # What he says and what the game asks: at window 1 out of its turn, and under his umbrella.
    turn = place(1)
    stand(turn, kit.pose(yellow, "up"), *asking_at(1))
    umbrella(turn, *SHADE_AT)
    corner = (0, asking_at(1)[1] - 180)
    window_view = finish(turn, "day", (), corner)
    x, y = WINDOWS_AT[0][0] - corner[0], WINDOWS_AT[0][1] - corner[1]
    goal(window_view, "Retenida: 0/3 cuños, cierra en 7 h")
    said(window_view, "Para este cuño falta el de la ventanilla tres. Vaya, que yo lo alcanzo.", x, y - WORDS_OVER)
    prompt(window_view, f"{KEY} Pedir el cuño en la uno", x, y + PROMPT_UNDER)
    wait, listener = place(), (344, 944)
    umbrella(wait, *SHADE_AT, ((kit.pose(clerk(0)), *CLERK_AT), (mirrored(kit.pose(yellow, "side")), *listener)))
    corner = (listener[0] - 320, listener[1] - 180)
    shade_view = finish(wait, "day", (), corner)
    goal(shade_view, "Retenida: 0/3 cuños, cierra en 8 h")
    said(shade_view, "O espere a que cumpla mis ocho horas. Hay sombra. El agua está solicitada.",
         CLERK_AT[0] - corner[0], CLERK_AT[1] - corner[1] - WORDS_OVER)
    kit.write(kit.scaled(kit.stacked([window_view, shade_view], 2), 2), "balsa_pantalla_palabras", kit.BOARDS)


# --- the files ------------------------------------------------------------------------------------

DATA = kit.SHEETS.parent / "data"
# Everybody's look: file, skin row, outfit, hair, item, clothing ramp, and the gestures they stand in.
LOOKS = tuple(
    ("el_funcionario" + head[len("hair_funcionario"):], 0, "outfit_funcionario", head, "item_carpeta_funcionario",
     CLERK_CLOTH, "") for head in CLERK_HEADS
) + (
    ("el_vendedor", 1, "outfit_vendedor", "hair_vendedor", "", SELLER_CLOTH, "vende"),
    ("cliente_vendedor", 2, "outfit_cliente", "hair_cliente", "item_jaba_cliente", CUSTOMER_CLOTH, "jaba"),
)


# What names the three sheets in the game, retenida_frames.tres: a look a cell, and the folded bundle alone.
HELD = (("pole", "sombrilla", ((0, 0, 40, 52),), 1.0), ("cloth", "sombrilla", ((40, 0, 40, 52),), 1.0)) + tuple(
    (name, "ventanilla", ((x, 0, *WINDOW),), 1.0) for name, x in (
        ("open_1", 0), ("open_2", 24), ("open_3", 48), ("folded", 72), ("shut_1", 96), ("shut_2", 120), ("shut_3", 144))
) + (("bundle", "ventanilla", ((72, 40, 24, 12),), 1.0), ("chain", "cadena", ((0, 0, 96, 64),), 1.0))


# Every part's names, as the game's own parts have them, and its layer: clothes 1, head 2, what is held 3.
PARTS = (
    ("hair_funcionario", "Calva bien peinada", "A well-combed bald head", 2),
    ("hair_funcionario_visera", "Visera de ventanilla", "Window clerk's eyeshade", 2),
    ("hair_funcionario_orejeras", "Gorro de orejeras", "Hat with ear flaps", 2),
    ("hair_funcionario_casco", "Casco blanco", "White helmet", 2),
    ("item_carpeta_funcionario", "Carpeta de cartón", "Cardboard folder", 3),
    ("outfit_funcionario", "Mangas de camisa y tirantes", "Shirt sleeves and braces", 1),
    ("hair_vendedor", "Sombrero con el ala parada", "Hat with the brim up", 2),
    ("outfit_vendedor", "Chaleco abierto", "Open waistcoat", 1),
    ("hair_cliente", "Gorro de periódico", "Newspaper hat", 2),
    ("outfit_cliente", "Ropa de paseo", "Clothes for a stroll", 1),
    ("item_jaba_cliente", "Jaba vacía", "Empty bag", 3),
)


def part_file(name, spanish, english, layer):
    """characters/parts/<name>.tres, ready to copy beside its picture."""
    return "\n".join([
        '[gd_resource type="Resource" script_class="LookPart" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/art/look_part.gd" id="1_part"]',
        f'[ext_resource type="Texture2D" path="res://assets/art/characters/parts/{name}.png" id="2_sheet"]', "",
        "[resource]", 'script = ExtResource("1_part")', f'id = &"{name}"', f'name_es = "{spanish}"',
        f'name_en = "{english}"', f"layer = {layer}", 'sheet = ExtResource("2_sheet")', ""])


def look_file(name, skin, outfit, hair, item, cloth, stands_in):
    """scenes/npc/looks/<name>.tres, ready to copy."""
    ramp = []
    for text in cloth:
        ramp += [f"{value / 255:.8g}" for value in png.parse_colour(text)[:3]] + ["1"]
    return "\n".join([
        '[gd_resource type="Resource" script_class="NpcLookData" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]',
        '[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]', "",
        f'[sub_resource type="Resource" id="Look_{name}"]', 'script = ExtResource("2_player_look")',
        f'id = &"{name}"', 'body_id = &"body_man"', f"skin_row = {skin}", f'outfit_id = &"{outfit}"',
        f'hair_id = &"{hair}"'] + ([f'item_id = &"{item}"'] if item else []) + [
        "", "[resource]", 'script = ExtResource("1_look")', f'look = SubResource("Look_{name}")',
        f"clothing = PackedColorArray({', '.join(ramp)})"] + (
        [f'gestures = Array[StringName]([&"{stands_in}"])'] if stands_in else []) + [""])


def frames_file(looks):
    """A SpriteFrames, ready to copy beside its sheets, as every thing of structures/ has: one animation a look, for
    PropLook. `looks`: (name, sheet, its cells [(x, y, w, h), ...], frames a second); a look of one cell stands still."""
    sheets = list(dict.fromkeys(sheet for _name, sheet, _cells, _fps in looks))
    out = ['[gd_resource type="SpriteFrames" format=3]', ""]
    out += [f'[ext_resource type="Texture2D" path="res://assets/art/structures/{sheet}.png" id="{sheet}"]'
            for sheet in sheets] + [""]
    plays = []
    for name, sheet, cells, fps in looks:
        shown = []
        for index, cell in enumerate(cells):
            out += [f'[sub_resource type="AtlasTexture" id="{name}_{index}"]', f'atlas = ExtResource("{sheet}")',
                    f"region = Rect2({', '.join(map(str, cell))})", ""]
            shown.append(f'{{\n"duration": 1.0,\n"texture": SubResource("{name}_{index}")\n}}')
        plays.append(f'{{\n"frames": [{", ".join(shown)}],\n"loop": {"true" if len(cells) > 1 else "false"},\n'
                     f'"name": &"{name}",\n"speed": {fps:.8g}{"" if fps % 1 else ".0"}\n}}')
    return "\n".join(out + ["[resource]", f"animations = [{', '.join(plays)}]", ""])


def signs_text(sheet, size, looks, said, first=0):
    """The lines that give `sheet`'s cells to the signs, one a cell from cell `first` on: they go into
    structure_art.tres in three places, or in the last two for a sheet that is named there already."""
    ids = {name: f"AtlasTexture_{name}" for name in looks}
    out = [f"; {said}", "; For game/assets/art/structures/structure_art.tres. The lines with a ; stay out.", "",
           "; 1. The sheet is named there already." if first else "; 1. After the last [ext_resource]:"]
    if not first:
        out.append(f'[ext_resource type="Texture2D" path="res://assets/art/structures/{sheet}.png" id="{sheet}"]')
    out += ["", "; 2. After the last [sub_resource], before [resource]:"]
    for index, name in enumerate(looks, first):
        out += [f'[sub_resource type="AtlasTexture" id="{ids[name]}"]', f'atlas = ExtResource("{sheet}")',
                f"region = Rect2({index * size[0]}, 0, {size[0]}, {size[1]})", ""]
    out.append("; 3. Inside sign_looks, among those there in alphabetical order:")
    return "\n".join(out + [f'&"{name}": SubResource("{ids[name]}"),' for name in sorted(looks)] + [""])


def check():
    """What breaks the rules in anything of this file. The heap of sand is open to the sand it is made of; the
    shade is soft, as every picture of the folder `shadows` is."""
    found = kit.problems(pole(), ("p",), "pole", ("W", "S", "Z", "6")) + kit.problems(canopy(), ("n",), "canopy")
    found += kit.problems(chain(), ("n",), "chain")
    for index, figure in enumerate(selling() + asking()):
        found += kit.problems(figure, ("k",), f"gesture {index}")
    for number in (1, 2, 3):
        for shut in (False, True):
            found += kit.problems(window(number, shut), ("p",), f"window {number}")
    found += kit.problems(folded(), ("p",), "folded")
    for name, sheet in [(head, clerk(cap)) for cap, head in enumerate(CLERK_HEADS)] + [
            ("seller", seller()), ("customer", customer())]:
        found += kit.problems(sheet, ("k",), name)
    return found


def main():
    kit.recipe_parts(RECIPE, PEOPLE)
    kit.write(kit.side_by_side([pole(), canopy()]), "sombrilla")
    kit.write(windows(), "ventanilla")
    kit.write(chain(), "cadena")
    kit.write(shade(), "shadow_34x12")
    for entry in PARTS:
        (PEOPLE / f"{entry[0]}.tres").write_text(part_file(*entry), encoding="utf-8", newline="\n")
    DATA.mkdir(parents=True, exist_ok=True)
    for look in LOOKS:
        (DATA / f"{look[0]}.tres").write_text(look_file(*look), encoding="utf-8", newline="\n")
    (DATA / "retenida_frames.tres").write_text(frames_file(HELD), encoding="utf-8", newline="\n")
    board_things()
    board_caps()
    board_people()
    screens()
    found = check()
    for problem in found:
        print(problem)
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
