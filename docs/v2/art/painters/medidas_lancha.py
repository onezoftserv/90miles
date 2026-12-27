"""Paints the patrol with no fuel and the crabs' ration (operativo-nacional, la-venganza-del-cangrejo).

The boats are the game's own pictures with a crew on them: nothing of the hull is drawn again, so the cell, the lamp's
place and the water line are today's. Whoever is on deck is the game's own body in the guard's uniform, with arms and
faces set by hand, as vecinos.py does.

    python3 -I docs/v2/art/painters/medidas_lancha.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import balsa  # noqa: E402
import boats  # noqa: E402
import letters  # noqa: E402
import png  # noqa: E402
from paint import RGBA, canvas, dot, ellipse, key_at, mirrored, over, rect, stamp  # noqa: E402

CREATURES = kit.ART / "creatures"
# The four tones of a skin, light to dark, by the row of palette/skin_ramps.png; in the rows below they are ( ) [ ].
SKINS = ("1T2B", "t3Bp", "Bbpn", "3Bbp")


# ---- the box

def put(image, rows, x, y, skin=1, **swap):
    """Pastes rows of keys: ( ) [ ] are the skin's four tones, a keyword gives any other letter its key, "."
    skips and "_" rubs out."""
    table = dict(zip("()[]", SKINS[skin]), **swap)
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key == "_":
                rect(image, x + dx, y + dy, 1, 1, ".")
            elif key not in ". ":
                dot(image, x + dx, y + dy, table.get(key, key))


def closed(cell, loose=""):
    """The outline round everything that was laid on: an edge that is neither black nor `loose` gets its black."""
    whole = cell.copy()
    for y in range(cell.height):
        for x in range(cell.width):
            if not whole.alpha(x, y) or key_at(whole, x, y) in "k" + loose:
                continue
            for near, under in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if not (0 <= near < cell.width and 0 <= under < cell.height):
                    dot(cell, x, y, "k")
                elif not whole.alpha(near, under):
                    dot(cell, near, under, "k")
    return cell


def flipped(rows):
    """Rows of keys left for right."""
    wide = max(len(row) for row in rows)
    return tuple(row.ljust(wide, ".")[::-1] for row in rows)


def soldier(body, skin, head="hair_cap", pose="down"):
    """One of the guard's looks (characters/looks/soldado_*.tres), one 32x32 cell. `head` "" leaves it bare."""
    return kit.pose(kit.person(body, skin, "outfit_uniform", head), pose)


# ---- the patrol boat

HULL = boats.Hull(stern=7, bow=106, water=68, middle=44, half=8, rise=8, rake=20, stern_rake=2, close=0.45, under=6)
BOAT = (112, 76)
IDLE = 2
# The rail of the bow has no outline in today's sheet either (creature_sheets.json lists its rows as loose).
RAIL = "Ca"
# The three soldiers of the game's own looks: the sergeant (soldado_1), the strong one (soldado_2), the one at the
# bow (soldada).
SERGEANT, STRONG, BOW = 0, 2, 1

# The drum on its feet, with the red band that says it is not for water; the day's strip shows it lying down.
DRUM = (
    "..kkkkkkkkkk..",
    ".kzzxxxxzzzMk.",
    "kznnnnnnnnnnKk",
    "kzinnnnnnnnnKk",
    "kMzzzzzMMMMKJk",
    "kzMMzMMMKKKJJk",
    "kMMzMMMMKKKKJk",
    "kzzzzzMMMMKKJk",
    "kJKKKKKKJJJJnk",
    "kRRmRRRRRrrrpk",
    "kRrRRRRRrrrrpk",
    "kzzzzzMMMMKKJk",
    "kJKKKKKKJJJJnk",
    "kMMzMMMMKKKJJk",
    ".kKKKKKJJJJJk.",
    "..kkkkkkkkkk..",
)
# The same one tipped over somebody's head: its tones from the lit side to the other, and what a rib does to each.
DRUM_TONES = "zxxzMMMKKKKJJ"
RIB = ({"z": "w", "x": "w", "M": "z", "K": "M", "J": "K"}, {"z": "M", "x": "M", "M": "K", "K": "J", "J": "u"})
BAND_TONES, BAND = "RRRRRRRrrrrpp", (7.2, 9.2)
TIPPED = 28

# The arms of the strong one, the left one of the picture; the other is the same turned round. The last rows of each go
# over the black line of his chest, so that the sleeve and the shirt are one cloth.
# Up at the drum: the hand, as many rows of sleeve as it takes (SLEEVE), and the shoulder.
UP = (
    ".k()k....",
    ".k)]k....",
)
SLEEVE = ".kvOk...."
SHOULDER = (
    ".kvvOk...",
    ".kvvvOk..",
    "..kvvvOOO",
    "...kvvvvv",
    "....kkvvv",
)
FINGERS = ("k()k", "k))k")
# Both palms up: what there is in the drum.
PALM = (
    "kkk.k.........",
    "(((k(k........",
    "k)(()k....kkOO",
    ".kk))kk.kkOOvv",
    "...kvOOkOvvvvv",
    "...kvvvOvvvvvv",
    "....kvvvvvkkkk",
    ".....kkkkk....",
)
# The arms of whoever has thrown his cap in the air.
OPEN = (
    ".k.k.........",
    "k(k(k........",
    "k(((k........",
    ".k))k........",
    ".kvOk........",
    ".kvvOk.......",
    "..kvvOk......",
    "..kvvvOkk....",
    "...kvvvvOkkk.",
    "....kvvvvvOOO",
    ".....kkvvvvvv",
    ".......kkvvvv",
    ".........kkk.",
)
# Hands apart and together in front of the belt.
CLAP = ((
    "..kkk..........kkk..",
    ".kvvOkk......kkOvvk.",
    ".kvvvv()k..k()vvvvk.",
    "..kvvv)]k..k)]vvvk..",
    "...kkkkk....kkkkk...",
), (
    "..kkk...kkkk...kkk..",
    ".kvvOkkk()(]kkkOvvk.",
    ".kvvvvvv)))]vvvvvvk.",
    "..kkvvvvkkkkvvvvkk..",
    "....kkkk....kkkk....",
))
CAP = (
    "..kkkkk..",
    ".kOOOvvk.",
    "kOvvvvvvk",
    "kvvvvvvvk",
    "kvvvvvvvk",
    "kqqqqqqqqk",
    ".kkkkkkkk.",
)
# The cap in the air: straight up, and turning over.
THROWN = ((
    "...kkkkkkk..",
    "..kOOOOvvvk.",
    ".kOvvvvvvvk.",
    ".kOvvvvvvvvk",
    ".kvvvvvvvvvk",
    "kqqqqqqvvvk.",
    "kqqqqqqqqqqk",
    ".kkkkkkkkkk.",
), (
    "...kkkkk....",
    "..kOOOvvkk..",
    ".kOvvvvvvvk.",
    ".kOvvvvvvvvk",
    "kOvvvvvvvvqk",
    "kvvvvvvvqqqk",
    "kvvvvqqqqkk.",
    ".kvqqqqkk...",
    "..kkkkk.....",
))
# One of the many forms they carry, for a fan: the sheet leaning one way and the other, always its face, with two lines
# of writing and a corner bent over. On edge it was a knife.
FORM = ((
    "kkkkkkk..",
    "kwwwwwk..",
    ".kwsswwk.",
    ".kwwwwwk.",
    ".kwssswk.",
    "..kwwwwwk",
    "..kwwwCk.",
    "..kkkkk..",
), (
    "..kkkkkkk",
    "..kwwwwwk",
    ".kwsswwk.",
    ".kwwwwwk.",
    ".kwssswk.",
    "kwwwwwk..",
    "kwwwCk...",
    "kkkkk....",
))
# The enamel mug that waits for the drop, its handle out, and the same upside down: nor was there any in it.
MUG = (
    "..kkkkkk",
    "..knnnnk",
    ".kkwwwCk",
    "kwkwwwCk",
    "kwkwwwCk",
    ".kkwwwCk",
    "...kkkk.",
)
# The last drop, in one flat amber with its own dark line: with a point, a yellow or a red under it, it was a flame.
DROP = (
    "..k..",
    ".ktk.",
    "ktttk",
    "kwttk",
    "ktttk",
    ".kkk.",
)
# The lap and the bare feet of whoever sits on the gunwale.
LAP = (
    "..kvvVVqqVVvvk..",
    "..kvvvVkkvvvVk..",
    "..kvvVVkkvvVVk..",
    "..kkkkkkkkkkkk..",
    "...k()k..k()k...",
    "...k)]k..k)]k...",
    "...k)]k..k)]k...",
    "..k()]k..k()]k..",
    "..kkkkk..kkkkk..",
)
# Under their caps: the sergeant has hair at the sides, the strong one has it cut by the service.
BALD = (
    "..............kkkk..............",
    "............kk)()]kk............",
    "...........k)(()))))k...........",
    "..........k))())))))]k..........",
    ".........kb))))))))))bk.........",
    ".........kbB))))))))bbk.........",
    ".........kbb))))))))bbk.........",
    ".........kbb))))))))bbk.........",
)
CROP = (
    ".............kkkkkk.............",
    "...........kkiinnnnkk...........",
    "..........kinnnnnnnnnk..........",
    "..........knnnnnnnnnnk..........",
    ".........knnnnnnnnnnnnk.........",
    ".........knnnnnnnnnnnnk.........",
    ".........knnnnnnnnnnnnk.........",
    ".........knnnn)))nnnnnk.........",
    ".........knn))))))))nnk.........",
    ".........kn))))))))))nk.........",
)


def hull(lit=True):
    """Today's boat at rest: the third cell of patrol_boat.png, its searchlight on or off."""
    boat = kit.cut(png.read_png(CREATURES / "patrol_boat.png"), IDLE * BOAT[0], 0, *BOAT)
    for y in range(30, 48):
        for x in range(50, 68):
            if not lit and key_at(boat, x, y) == "y":
                dot(boat, x, y, "i")
    return boat


def behind_the_side(boat, whole):
    """What stands on deck goes behind the near side again: the hull's own pixels from its near gunwale down."""
    for x in range(7, 107):
        for y in range(HULL.near(x) - 1, BOAT[1]):
            boat.set(x, y, whole.get(x, y))


def open_door(boat):
    """The wheelhouse with its door open: light enough inside for a head to have an edge."""
    rect(boat, 18, 22, 14, 26, "i")
    rect(boat, 18, 22, 14, 3, "n")
    rect(boat, 18, 22, 14, 1, "k")
    rect(boat, 18, 22, 1, 26, "k")


def tipped(degrees, long=17, half=6.2, mouth=2.0):
    """The empty drum with its mouth down to the right by so many degrees, drawn pixel by pixel on its own axis."""
    turn = math.radians(degrees)
    along, down = math.cos(turn), math.sin(turn)
    cell = canvas(int(long * along + 2 * half * down + mouth * 2) + 6, int(long * down + 2 * half * along) + 10)
    for y in range(cell.height):
        for x in range(cell.width):
            dx, dy = x - half * down - 4, y - half * along - 3
            far, side = dx * along + dy * down, dy * along - dx * down
            if abs(side) > half:
                continue
            bulge = mouth * math.sqrt(1 - (side / half) ** 2)
            if ((far - long) / (mouth + 0.2)) ** 2 + (side / half) ** 2 <= 1:
                hole = ((far - long) / (mouth - 0.6)) ** 2 + (side / (half - 1.6)) ** 2 <= 1
                dot(cell, x, y, "n" if hole else "x" if side < 0 else "M")
            elif -bulge <= far <= long:
                tone = min(12, int((side + half) / (2 * half) * 13))
                key = DRUM_TONES[tone]
                if BAND[0] <= far + bulge < BAND[1]:
                    key = BAND_TONES[tone]
                for rib in (5.2, 11.2):
                    past = far + bulge - rib
                    if -1 <= past < 1:
                        key = RIB[past >= 0].get(key, key)
                dot(cell, x, y, key)
    return closed(cell)


def bare_head(cell, rows, top, skin):
    """A soldier with no cap: what he had on goes, and `rows` are his hair from `top` down."""
    rect(cell, 0, 0, 32, top + len(rows), ".")
    put(cell, rows, 0, top, skin)


def face(cell, skin, low=0, gaze=0, mouth="", moustache=False, shut=False):
    """What a face seen from the front does: the pupils to the right (1) or the left (-1), the lids shut by a laugh,
    a mouth of two pixels in a darker tone of the skin. The fair one loses its two palest pixels, which made one
    white patch with the eyes."""
    lit, mid, dim, dark = SKINS[skin]
    for y in range(15 + low, 18 + low):
        for x in range(11, 21):
            if skin == 0 and key_at(cell, x, y) == "1":
                dot(cell, x, y, "T")
    if gaze:
        for x, key in zip((13, 14, 17, 18), "wkwk" if gaze > 0 else "kwkw"):
            dot(cell, x, 15 + low, key)
            dot(cell, x, 16 + low, key if key == "w" else "D")
    if shut:
        for x in (12, 17):
            rect(cell, x, 14 + low, 3, 3, mid)
        for x in (13, 17):
            rect(cell, x, 15 + low, 2, 1, "k")
    if mouth:
        rect(cell, 15, 17 + low, 2, 1, mouth)
    if moustache:
        for x, key in zip(range(13, 19), "bbBBbb"):
            dot(cell, x, 17 + low, key)


def without_arms(cell, low=0):
    for x in (9, 21):
        rect(cell, x, 18 + low, 2, 7, ".")
    for y in range(19, 24):
        dot(cell, 11, y + low, "k")
        dot(cell, 20, y + low, "k")
    return cell


def sergeant(beat, looks_on):
    """The one at the door, sitting on its step: bald, with his moustache, and his cap for a fan. He follows what the
    other two do, or looks at whoever is looking."""
    cell = canvas(48, 48)
    man = soldier("body_man", SERGEANT, "", "crouch")
    bare_head(man, BALD, 12, SERGEANT)
    face(man, SERGEANT, 6, 1 if looks_on else 0, moustache=True)
    rect(man, 13, 24, 6, 1, "2")
    over(cell, man)
    rect(cell, 20, 24, 3, 5, ".")
    if beat:
        put(cell, CAP, 24, 18)
        put(cell, (".kkk..", "kOvvkk", "kvvv()", ".kvv))", "..kkkk"), 18, 23, SERGEANT)
    else:
        put(cell, CAP, 23, 11)
        put(cell, ("...()", "..k))", ".kvOk", "kvvvk", "kvvk.", ".kk.."), 19, 18, SERGEANT)
    return cell


def shakes(beat):
    """The strong one with the whole drum over his head, for it weighs nothing: he shakes it for its last drop."""
    cell = canvas(48, 52)
    man = without_arms(soldier("body_man", STRONG))
    face(man, STRONG, 0, 1, "p")
    over(cell, man, 8, 18)
    for top, side in ((25 - beat, 0), (27 - beat, 1)):
        arm = UP + (SLEEVE,) * (34 - top - len(UP)) + SHOULDER
        put(cell, flipped(arm) if side else arm, 27 if side else 12, top, STRONG)
    over(cell, tipped(TIPPED), 13, 2 - beat)
    put(cell, FINGERS, 13, 23 - beat, STRONG)
    put(cell, FINGERS, 31, 26 - beat, STRONG)
    return cell


def shrugs(beat):
    """The same one with the drum on its feet before him, both palms up: there is nothing in it."""
    cell = canvas(48, 52)
    man = without_arms(soldier("body_man", STRONG))
    face(man, STRONG, 0, 0, "p")
    over(cell, man, 8, 10)
    put(cell, PALM, 7, 26 - beat, STRONG)
    put(cell, flipped(PALM), 27, 26 - beat, STRONG)
    stamp(cell, DRUM, 17, 34)
    return cell


def throws_his_cap(beat):
    """The same one as the fuel comes."""
    cell = canvas(48, 52)
    man = without_arms(soldier("body_man", STRONG, ""))
    bare_head(man, CROP, 3, STRONG)
    face(man, STRONG, 0, 0, "n")
    over(cell, man, 8, 12 - beat)
    put(cell, OPEN, 8, 21 - beat, STRONG)
    put(cell, flipped(OPEN), 27, 21 - beat, STRONG)
    put(cell, THROWN[beat], 18, 5 - 5 * beat)
    stamp(cell, DRUM, 17, 34)
    return cell


def at_the_bow(beat, waits):
    """The one at the bow, on the gunwale with her boots off: she holds the mug under the drum with her eyes on the
    drop, or upside down, and fans herself with a form."""
    cell = canvas(48, 44)
    woman = soldier("body_woman", BOW)
    face(woman, BOW, 0, -1 if waits else 0)
    rect(woman, 0, 24, 32, 8, ".")
    over(cell, woman, 8, 2)
    put(cell, LAP, 16, 26, BOW)
    rect(cell, 16, 21, 3, 5, ".")
    put(cell, (".....kO", "....kvO", "...kvvv", ".kkvvvk", "k()vvk.", "k))kk..", ".kk...."), 13, 21, BOW)
    if waits:
        put(cell, MUG, 7, 25)
    else:
        put(cell, MUG[:1:-1] + (MUG[0],), 7, 24)
        rect(cell, 29, 21, 3, 5, ".")
        put(cell, ("kkkk..", "Ovvkkk", "vvvv()", "kkvv))", "..kkkk"), 28, 22, BOW)
        put(cell, FORM[beat], 29, 15 + beat)
        put(cell, ("()", "))"), 32, 23, BOW)
    put(cell, ("()", "))"), 14, 25, BOW)
    return cell


def boat_dry(step):
    """One of the four cells of a boat with no fuel: two of the last drop, two of looking at one another."""
    whole, beat, drop = hull(False), step % 2, step < 2
    boat = whole.copy()
    open_door(boat)
    over(boat, sergeant(beat, drop), 10, 18)
    over(boat, shakes(beat) if drop else shrugs(beat), 47 if drop else 48, 0)
    behind_the_side(boat, whole)
    over(boat, at_the_bow(beat, drop), 74, 12)
    if drop:
        put(boat, DROP, 84, 25 if beat else 28)
    return closed(boat, RAIL)


def claps(cell, beat, skin, moustache=False):
    """Hands apart and together, eyes shut by the laugh, over a body seen from the front."""
    without_arms(cell)
    put(cell, CLAP[beat], 6, 20, skin)
    face(cell, skin, 0, 0, "" if moustache else "b", moustache, True)
    return cell


def boat_fuel(beat):
    """One of the two cells of the boat as its fuel comes: the lamp is lit again, two clap, and a cap goes up."""
    whole = hull()
    boat = whole.copy()
    open_door(boat)
    over(boat, claps(soldier("body_man", SERGEANT), 1 - beat, SERGEANT, True), 9, 19)
    over(boat, throws_his_cap(beat), 48, 0)
    behind_the_side(boat, whole)
    woman = soldier("body_woman", BOW)
    rect(woman, 0, 24, 32, 8, ".")
    put(woman, LAP, 8, 24, BOW)
    over(boat, claps(woman, beat, BOW), 82, 14)
    return closed(boat, RAIL)


# ---- the jet-ski

SCOOTER = (64, 48)
# The red can: upside down over the bows with its yellow spout to the sea, and full, on its feet.
CAN = (
    ".kkkkkkkk.",
    "kRRRRRRRrk",
    "kRrRRRRrrk",
    "kRRrRRrRrk",
    "kRRRrrRRrk",
    "kRRRrrRRrk",
    "kRRrRRrRrk",
    "kRrRRRRrrk",
    "krrrrrrrpk",
    "krkkkkkyyk",
    "krrrrk.kyk",
    ".kkkkk..k.",
)
FULL = (
    "..kkkk....",
    ".kykkrkk..",
    ".kykkkkrk.",
) + CAN[1:9] + (".kkkkkkkk.",)
ARM_UP = (
    ".....k())",
    "....kk)]k",
    "..kkvvkk.",
    ".kOvvkk..",
    "kvvvk....",
    "vvvk.....",
)
# The same arm with the empty can over the bows: longer, for what falls out needs air round it.
ARM_OUT = (
    ".........k()k",
    "........kk)]k",
    ".......kvvkk.",
    ".....kkvvk...",
    "....kOvvk....",
    "..kkOvvk.....",
    ".kOvvkk......",
    "kvvvk........",
    "vvvk.........",
)
# The arm of the one behind, with the form he fans himself with.
FAN_ARM = (
    "..kkkk",
    "kkkvvO",
    "()vvvv",
    "))vvkk",
    "kkkk..",
)


def scooter():
    """Today's jet-ski at rest, the driver's hands off the bars."""
    ski = kit.cut(png.read_png(CREATURES / "jet_ski.png"), 0, 0, *SCOOTER)
    for y, left, right in ((20, 41, 46), (21, 41, 47), (22, 42, 46), (23, 42, 46), (24, 41, 44)):
        rect(ski, left, y, right - left, 1, ".")
    for x, y in ((40, 20), (41, 21), (41, 22), (41, 23), (41, 24), (41, 25), (42, 25)):
        dot(ski, x, y, "k")
    put(ski, ("kk...", ".kkkk"), 43, 21)
    rect(ski, 16, 20, 2, 4, ".")
    return ski


def ski_dry(beat):
    """The two boys with no fuel: one shakes the can, the other fans himself."""
    ski = scooter()
    put(ski, ARM_OUT, 38, 14 - beat, 0)
    put(ski, CAN, 48, 1 - beat)
    put(ski, ("()", ")]"), 48, 13 - beat, 0)
    put(ski, DROP, 54, 16 + 3 * beat)
    put(ski, FAN_ARM, 11, 20, 0)
    put(ski, flipped(FORM[beat]), 5, 13 + beat)
    put(ski, ("()", "))"), 11, 21, 0)
    return closed(ski)


def ski_fuel(beat):
    """The same two as the fuel comes: the can held up like a cup, and a clap."""
    ski = scooter()
    top = 13 - beat
    put(ski, ARM_UP, 38, top + 3, 0)
    put(ski, FULL, 44, top - 9)
    put(ski, ("()", ")]"), 46, top + 2, 0)
    put(ski, CLAP[beat], 9, 20, 0)
    rect(ski, 19, 18, 2, 1, "b")
    return closed(ski)


# ---- the crabs' ration

MOUND = (28, 20)
QUIET, STIRRED, KICKED = 0, 2, 3
# The clerk: today's crab of the stirred nest up to the waist in his door, his lids half down, one claw on the sill
# and the other in the air, open and shut: next.
LIDS = ("RRkkRR", "wwkkww", "wkkkwk")
REST = (
    ".kkk....",
    "kookrk..",
    "kokookrk",
    "kkoooBkk",
    "..kkkk..",
)
NEXT = (
    ".kk.kk.",
    "kokookk",
    "kokkook",
    "kooooBk",
    ".kooBk.",
)
# Half a coconut shell on the sand: low and dark when it is empty, and with a mango over its rim when it is served.
PLATE = (
    ".kkkkkk.",
    "kZnnnnBk",
    "kbZBBBbk",
    ".kbbbpk.",
    "..kkkk..",
)
SERVED = (
    "...kk...",
    "..kyykk.",
    ".kyyyook",
    ".kyyooBk",
    "kyyoRRok",
    "kbZBBBbk",
    ".kbbbpk.",
    "..kkkk..",
)
PLATE_CELL = (8, 8)
# Where the plates lie from the nest's own place (their top left): two at each side of whoever stands there paying,
# the near ones first, and up to three rows.
PLATES = tuple((x, 8 + 7 * row) for row in range(3) for x in (-16, 9, -24, 17))
# A valve of a shell stood up in the hole for a door.
DOOR = (
    "...kkkkk...",
    ".kkwwswwkk.",
    "kwswwswwswk",
    "kwswwswwswk",
    "kwwswswswwk",
    "kCwswswswCk",
    ".kCwsssCCk.",
    "..kCCsCCk..",
    "...kkskk...",
    "..kwCsCak..",
    "...kkkkk...",
)
PLUGS = ((".TTt.", "TT5tB", "TttBB", "5tB6B", ".666."), (".Tt.", "TttB", "5tBB"))


def mound(which):
    return kit.cut(png.read_png(CREATURES / "crab_nest.png"), which * MOUND[0], 0, *MOUND)


def nest_owed(beat):
    """The nest with its clerk at the window."""
    nest, crab = mound(QUIET), mound(STIRRED)
    for y in range(MOUND[1]):
        for x in range(17 if y > 6 else 0):
            if y > 6 and (x > 5 or y > 9):
                nest.set(x, y, crab.get(x, y))
    over(nest, kit.cut(crab, 12, 2, 9, 5), 12, 2)
    if beat:
        rect(nest, 13, 2, 7, 5, ".")
        put(nest, NEXT, 13, 2)
    put(nest, LIDS, 7, 7)
    put(nest, REST, 0, 11)
    return closed(nest)


def nest_paid():
    """The nest shut for the night: a shell for a door, and sand in the other two holes."""
    nest = mound(QUIET)
    put(nest, PLUGS[0], 19, 12)
    put(nest, PLUGS[1], 17, 8)
    for y in range(11, 17):
        for x in range(4, 15):
            if key_at(nest, x, y) == "n":
                dot(nest, x, y, "6")
    put(nest, DOOR, 4, 8)
    return nest


def plate(served):
    cell = canvas(*PLATE_CELL)
    rows = SERVED if served else PLATE
    put(cell, rows, 0, PLATE_CELL[1] - len(rows))
    return cell


# The first of the queue: today's raid crab with one claw up, and in it the complaint, signed at the foot.
COMPLAINT = (16, 24)
CLAW_UP = 6
PAPER = (
    "kkkkkkkkk",
    "kwwwwwwwk",
    "kwsssswwk",
    "kwwwwwwwk",
    "kwssssswk",
    "kwwwwwwCk",
    "kwwiwiiCk",
    "kwiwiwCCk",
    "kkkkkkkkk",
)


def complains(beat):
    cell = canvas(*COMPLAINT)
    crab = kit.cut(png.read_png(CREATURES / "land_crab.png"), CLAW_UP * 16, 0, 16, 16)
    over(cell, crab, 0, 8)
    put(cell, PAPER, 7, 2 - beat)
    put(cell, ("kook", "oBko"), 10, 10 - beat)
    return closed(cell)


# ---- the mark of the day's strip and of the goal row

# The drum of the deck lying on its side, with its two ribs: its six pixels are the minute without fuel (ten of the
# clock's seconds each) and its four fill what is free between the strip and the row of the journey.
MARK = (
    "xMxxRx",
    "zKzzRz",
    "MJMMrM",
    "JJJJpJ",
)
# The game's own can of fuel (items/bidon.png) where the goal row has its flag: beside the words, it says what is in the
# drum. The drum itself, that small, was a glass of water.
GOAL_MARK = (
    "yy.RRR.",
    ".yR...r",
    "RRRRRRr",
    "RrRRrRr",
    "RRrrRRr",
    "RRrrRRr",
    "RrRRrRr",
    "rrrrrrp",
)


def of_rows(rows):
    """A piece of the window: its rows of keys, whole."""
    cell = canvas(len(rows[0]), len(rows))
    put(cell, rows, 0, 0)
    return cell


# ---- the screens: the game's captures with this change laid on them

# A light's edge (night_darkness.gdshader, light_tuning.tres): 24 px in three steps, and four fifths of dark beyond.
EDGE_PX, STEPS, DARK = 24.0, 3, 0.8
BARE_EYES, TORCH = 40, 72
DUSK = (0.95, 0.78, 0.74)
PARTS = ((0, 6, "m"), (6, 12, "t"), (12, 30, "o"), (30, 36, "t"), (36, 42, "r"), (42, 72, "i"))
WORDS = ((0, "Amanecer"), (60, "Mañana"), (120, "Mediodía"), (300, "Tarde"), (360, "Atardecer"), (420, "Noche"))
TEXT = balsa.SMALL[1]
STRIP = (308, 8)
# The queue in the game's own cells: how many stand in a row, and where the first one is, from the nest's cell.
TILE, IN_A_ROW, FIRST = 16, 5, (2, 1)
# With the rule on the nest is drawn this much higher, so that its foot is not the brim of a hat on whoever pays; and
# its words hang this far over its place, clear of the claw.
NEST_UP = 8
NEST_WORDS = 16 + NEST_UP


def seconds(hour):
    """The clock's seconds since dawn (06:00) at an hour of the day: thirty an hour."""
    return round((hour - 6) * 30)


def clock(screen, hour, gap=None, day=1):
    """The clock's row painted again at `hour`, with the mark under the strip at the hour the fuel ends."""
    now, (x0, y0) = seconds(hour), STRIP
    for x in range(208, 432):
        for y in range(7, 17):
            screen.set(x, y, screen.get(x, 17))
    text_row(screen, f"Día {day}", 209, 15, "1")
    text_row(screen, [word for since, word in WORDS if now >= since][-1], 239, 15, "s")
    rect(screen, x0, y0, 74, 7, "n")
    for start, end, key in PARTS:
        rect(screen, x0 + 1 + start, y0 + 1, end - start, 5, key)
    at = x0 + 1 + min(now // 10, 70)
    rect(screen, at - 1, y0 + 1, 1, 5, "n")
    rect(screen, at + 2, y0 + 1, 1, 5, "n")
    rect(screen, at, y0, 2, 7, "y")
    if gap is not None:
        over(screen, of_rows(MARK), x0 + 1 + seconds(gap) // 10, y0 + 7)
    night = now >= 420
    over(screen, png.read_png(kit.ART / "ui" / ("clock_sun.png" if night else "clock_moon.png")), 386, 8)
    left = (720 if night else 420) - now
    text_row(screen, left_in_words(left), 395, 15, "o" if 360 <= now < 420 else "1")
    return screen


def left_in_words(left):
    """What the strip writes of a time: hours up, minutes under one."""
    return f"en {math.ceil(left / 30)}h" if left >= 30 else f"en {left * 2}m"


def text_row(screen, text, x, base, key):
    for shift, tone in ((1, "n"), (0, key)):
        letters.draw(screen, text, x + shift, base + shift, TEXT, RGBA[tone])


def notice(screen, rows, low=306):
    """The notice row, two lines at the most, over the bag."""
    top = low - (len(rows) - 1) * balsa.ROW
    wide = max(map(balsa.width, rows)) + 8
    balsa.plate(screen, 320 - wide // 2, top, wide, balsa.ROW * len(rows))
    for index, row in enumerate(rows):
        balsa.written(screen, row, 320 - balsa.width(row) // 2, top + index * balsa.ROW)


def goal(view, text, fuel=True):
    """The goal row, with the can where its flag is while the goal is to sail in the gap."""
    if not fuel:
        balsa.goal(view, text)
        return view
    picture = of_rows(GOAL_MARK)
    wide = balsa.width(text) + 11 + picture.width
    left = 320 - wide // 2
    balsa.plate(view, left, 32, wide, balsa.ROW)
    over(view, picture, left + 3, 33)
    balsa.written(view, text, left + 7 + picture.width, 32)
    return view


def press(screen, text, x, top):
    """What a press does: a press and no more, so no ring beside its key."""
    wide = balsa.width(text) + 8
    balsa.plate(screen, x - wide // 2, top, wide, balsa.ROW)
    balsa.written(screen, text, x - wide // 2 + 4, top)


def tinted(view, tint):
    for y in range(view.height):
        for x in range(view.width):
            r, g, b, a = view.get(x, y)
            view.set(x, y, (round(r * tint[0]), round(g * tint[1]), round(b * tint[2]), a))
    return view


def darkened(view, lights):
    """The night over a view, clear round each light (x, y, radius)."""
    tinted(view, kit.HOURS["night"])
    for y in range(view.height):
        for x in range(view.width):
            lit = max(min(max((reach - math.hypot(x - lx, y - ly)) / EDGE_PX, 0.0), 1.0) for lx, ly, reach in lights)
            dark = DARK * (1 - math.ceil(lit * STEPS) / STEPS)
            r, g, b, a = view.get(x, y)
            view.set(x, y, (round(r * (1 - dark)), round(g * (1 - dark)), round(b * (1 - dark) + 7.65 * dark), a))
    return view


def hud(view, frame):
    """The captured HUD over a view: the meters, the day, the bag."""
    shot = png.read_png(frame)
    for x, y, w, h in balsa.HUD:
        over(view, kit.cut(shot, x, y, w, h), x, y)
    return view


def in_hand(view, item):
    """The first pocket of the bag with another thing in it."""
    rect(view, 159, 333, 18, 5, "9")
    rect(view, 155, 338, 22, 15, "9")
    rect(view, 155, 353, 22, 2, "o")
    rect(view, 155, 354, 23, 1, "y")
    over(view, png.read_png(kit.ART / "items" / f"{item}.png"), 158, 336)


def afloat(view, boat, x, y, water, lamp):
    """A boat with its lamp at x, y: under its water row it is not drawn (boat_afloat.gdshader)."""
    left, top = x - lamp[0], y - lamp[1]
    for yy in range(water + 4):
        for xx in range(boat.width):
            if not boat.alpha(xx, yy) or not (0 <= left + xx < view.width and 0 <= top + yy < view.height):
                continue
            share = 1.0 if yy < water else 0.81 if yy == water else 0.25
            tone = RGBA["z"] if yy == water else boat.get(xx, yy)
            under = view.get(left + xx, top + yy)
            view.set(left + xx, top + yy, tuple(round(a * share + b * (1 - share))
                                                for a, b in zip(tone[:3], under)) + (255,))


def wades(view, figure, x, y):
    """Somebody up to the waist in the shallows with the water line at x, y, and round it the game's own ring."""
    over(view, kit.cut(figure, 0, 0, 40, 24), x - 16, y - 24)
    over(view, kit.cut(png.read_png(kit.ART / "fx" / "swim_ring.png"), 0, 0, 20, 5), x - 10, y - 2)


# An arm that says goodbye: out from the shoulder, bent, and the open hand leaning away from the head.
GOODBYE = (
    "..........k.k.k.",
    ".........k(k(k(k",
    "........kk(((((k",
    ".......k(k()))k.",
    "........k())]k..",
    ".........k)]k...",
    "........k()]k...",
    "........k)]k....",
    ".......kl)]k....",
    ".......klUUk....",
    "...kkkklUUuk....",
    ".kkllllUUUk.....",
    "llUUUUUUuk......",
    "UUUUUUukk.......",
    "UUUukkk.........",
    "Ukkk............",
)

# Where the exhaust is from the boat's lamp.
COUGH_AT = (-56, 17)


def waves(figure):
    """The same person saying goodbye: the whole arm from the shoulder, its elbow bent, and an open hand."""
    cell = canvas(40, 32)
    over(cell, figure)
    face(cell, BLUE["skin"], gaze=-1)
    rect(cell, 21, 19, 6, 7, ".")
    put(cell, GOODBYE, 19, 7, BLUE["skin"])
    return cell


def cough(view, x, y):
    """What the exhaust coughs, in the game's own pale smoke (candela.png): the last cough breaking up behind, and the
    next one. The dark smoke was tried in the engine: on the sea it is stones."""
    puffs = png.read_png(kit.ART / "fx" / "candela.png")
    for (column, row), dx, dy in (((4, 4), -34, -17), ((3, 4), -25, -15), ((2, 4), -4, -4), ((1, 4), 3, -1)):
        over(view, kit.cut(puffs, column * 40, row * 40, 40, 40), x + dx - 20, y + dy - 20)


def patrol(view, boat, x, y):
    afloat(view, boat, x, y, HULL.water, (62, 39))


def jet(view, ski, x, y):
    afloat(view, ski, x, y, 42, (37, 36))


def queue(count, row=IN_A_ROW):
    """Where a wave of so many stands, in cells from the nest's own, and whether each looks left (at the one ahead of
    it): a row away from the plates, one at the turn, and the next row back, as at a bank."""
    spots, ways = [], []
    line = 0
    while len(spots) < count:
        columns = [FIRST[0] + step for step in range(row)]
        if line % 2:
            columns.reverse()
        for x, y in [(x, FIRST[1] + 2 * line) for x in columns] + [(columns[-1], FIRST[1] + 2 * line + 1)]:
            spots.append((x * TILE, y * TILE))
            ways.append(line % 2 == 0)
        line += 1
    return list(zip(spots, ways))[:count]


def nest_scene(view, x, y, look, owed=0, fed=0, crabs=0, people=(), beat=0):
    """A nest with its own place at x, y; its plates; its wave in line; and who is there."""
    sheet = png.read_png(CREATURES / "land_crab.png")
    for number, (dx, dy) in enumerate(PLATES[:owed]):
        over(view, plate(number < fed), x + dx, y + dy)
    things = [(y, lambda: over(view, look, x - 14, y - 14 - NEST_UP))]
    for number, ((dx, dy), left) in enumerate(queue(crabs)):
        crab = kit.cut(sheet, (number + beat) % 4 * 16, 0, 16, 16) if number else complains(beat)
        if left:
            crab = mirrored(crab)
        things.append((y + dy, lambda c=crab, cx=x + dx, cy=y + dy: over(view, c, cx - 8, cy + 6 - c.height)))
    for picture, px, py in people:
        things.append((y + py, lambda p=picture, a=x + px, b=y + py: balsa.stand(view, p, a, b)))
    for _, draw in sorted(things, key=lambda thing: thing[0]):
        draw()


# ---- the boards

BLUE = {"hair": "hair_1", "skin": 1}
YELLOW = {"hair": "hair_0", "skin": 2, "cloth": kit.PLAYERS["yellow"]}
REEF, CAY = "reef_traps_plain_3", "coast_cay_plain_2"
CAY_NEST = (248, 472)


def frame_of(island, night=False):
    return (kit.CAPTURES / "night" if night else kit.CAPTURES) / f"{island}_frame.png"


def cay():
    """The first island with nobody on its beach and its raft's site empty."""
    island = png.read_png(kit.CAPTURES / f"{CAY}.png")
    beach = kit.ground("beach", 64, 64)
    for x, y, wide, tall in ((157, 650, 22, 38), (232, 640, 98, 90)):
        for yy in range(y, y + tall):
            for xx in range(x, x + wide):
                island.set(xx, yy, beach.get(xx % 64, yy % 64))
    return island


def board_things():
    """Every drawing beside a person: the boats at four times their size, the small things at eight."""
    one = kit.pose(kit.person(**BLUE))
    decks = []
    for cells in ([boat_dry(0), boat_dry(1), boat_dry(2)], [boat_dry(3), boat_fuel(0), boat_fuel(1)]):
        row = kit.ground("sea", 400, 84)
        over(row, kit.ground("beach", 46, 84))
        over(row, one, 6, 44)
        for index, cell in enumerate(cells):
            over(row, cell, 52 + index * 116, 5)
        decks.append(row)
    row = kit.ground("sea", 400, 56)
    for index, cell in enumerate([ski_dry(0), ski_dry(1), ski_fuel(0), ski_fuel(1)]):
        over(row, cell, 2 + index * 68, 5)
    small = [kit.ground(name, 200, 44) for name in ("litter", "beach")]
    for ground in small:
        balsa.stand(ground, one, 14, 38)
        for index, look in enumerate((nest_owed(0), nest_owed(1), nest_paid())):
            over(ground, look, 30 + index * 31, 14)
        for index in range(2):
            over(ground, complains(index), 124 + index * 19, 13)
        over(ground, plate(False), 163, 28)
        over(ground, plate(True), 173, 28)
    panel = kit.cut(png.read_png(frame_of(CAY)), 206, 14, 1, 1).get(0, 0)
    for yy in range(12, 34):
        for xx in range(184, 198):
            small[0].set(xx, yy, panel)
    over(small[0], of_rows(MARK), 188, 15)
    over(small[0], of_rows(GOAL_MARK), 187, 23)
    big = kit.stacked([kit.scaled(kit.stacked(decks + [row], 1), 4), kit.scaled(kit.stacked(small, 1), 8)], 4)
    kit.write(big, "medidas_lancha_cosas", kit.BOARDS)


def board_clock():
    """The mark on the real HUD at four hours, and the can in the goal row: at 1x, and three times as big."""
    shot = png.read_png(frame_of(CAY))
    under = kit.cut(shot, 0, 60, 640, 48)
    strips = []
    for hour, gap, day, line, fuel in (
            (8.5, 11, 2, "Zarpa en 3h: la lancha se queda seca", True),
            (11.6, 11, 2, "¡Zarpa! El combustible llega en 2h", True),
            (17.2, 16.5, 1, "¡Zarpa! El combustible llega en 2h", True),
            (19, 16.5, 1, "Espera la noche pa' zarpar", False)):
        strip = under.copy()
        for x, y, w, h in balsa.HUD[:2]:
            over(strip, kit.cut(shot, x, y, w, min(h, 48 - y)), x, y)
        clock(strip, hour, gap, day)
        strips.append(goal(strip, line, fuel))
    plain = kit.stacked([kit.side_by_side(strips[:2], 4), kit.side_by_side(strips[2:], 4)], 4)
    near = [kit.scaled(kit.cut(strip, 206, 3, 230, 41), 3) for strip in strips]
    zoomed = kit.stacked([kit.side_by_side(near[:2], 4), kit.side_by_side(near[2:], 4)], 4)
    kit.write(kit.stacked([plain, zoomed], 8), "medidas_lancha_reloj", kit.BOARDS)


def screen_dry():
    """Twenty past one on a reef: the raft mended, the boat with no fuel, and now."""
    island = balsa.cleared(png.read_png(kit.CAPTURES / f"{REEF}.png"))
    balsa.raft(island, *balsa.RAFT_AT, 1, 0, ("toldo", "defensas"), True, False)
    view = kit.cut(island, 0, 788, 640, 360)
    balsa.stand(view, kit.pose(kit.person(**BLUE), "side", 1), 336, 168)
    balsa.stand(view, mirrored(kit.pose(kit.person(**YELLOW), "side", 3)), 298, 160)
    patrol(view, boat_dry(0), 96, 284)
    hud(view, frame_of(REEF))
    clock(view, 13.35, 13, 5)
    goal(view, "¡Zarpa! El combustible llega en 2h")
    balsa.said(view, "¡Atención! Nos quedamos sin combustible. Se ruega no aprovechar.", 100, 240)
    notice(view, ("Se quedaron sin combustible.", "¡Zarpa ahora, que no ven a nadie!"))
    kit.write(kit.scaled(view, 2), "medidas_lancha_pantalla_dia", kit.BOARDS)


def screen_dusk():
    """Half past six of the first day: they were after a swimmer, and the engine died. He has got to the shallows and
    says goodbye."""
    island = cay()
    balsa.raft(island, 242, 722, 1, 0, (), True, False)
    view = kit.cut(island, 0, 560, 640, 360)
    patrol(view, boat_dry(2), 88, 266)
    wades(view, waves(kit.pose(kit.person(**BLUE))), 222, 268)
    tinted(view, DUSK)
    hud(view, frame_of(CAY))
    clock(view, 18.5, 18)
    goal(view, "¡Zarpa! El combustible llega en 2h")
    notice(view, ("Se quedaron sin combustible a mitad de carrera.", "Diles adiós."))
    kit.write(kit.scaled(view, 2), "medidas_lancha_pantalla_tarde", kit.BOARDS)


def board_moments():
    """The boat a minute before, dry in a fog, as its fuel comes, and the jet-ski with none."""
    island = balsa.cleared(png.read_png(kit.CAPTURES / f"{REEF}.png"))

    def view():
        return kit.cut(island, 0, 960, 318, 160)
    before, fog, comes, ski = view(), view(), view(), view()
    today = kit.cut(png.read_png(CREATURES / "patrol_boat.png"), 0, 0, *BOAT)
    patrol(before, today, 170, 100)
    cough(before, 170 + COUGH_AT[0], 100 + COUGH_AT[1])
    patrol(fog, boat_dry(1), 170, 100)
    patrol(comes, boat_fuel(0), 170, 100)
    jet(ski, ski_dry(0), 170, 100)
    pictures = [before, kit.at_hour(fog, "fog"), comes, ski]
    board = kit.stacked([kit.side_by_side(pictures[:2], 2), kit.side_by_side(pictures[2:], 2)], 2)
    kit.write(kit.scaled(board, 2), "medidas_lancha_momentos", kit.BOARDS)


def screen_owed():
    """The first afternoon, alone: one of the two is on its plate and the other in the hand."""
    view = kit.cut(cay(), 0, 326, 640, 360)
    x, y = CAY_NEST[0], CAY_NEST[1] - 326
    nest_scene(view, x, y, nest_owed(0), 2, 1, 0, ((kit.pose(kit.person(**BLUE), "up"), 0, 24),))
    hud(view, frame_of(CAY))
    clock(view, 15.5)
    in_hand(view, "coco")
    press(view, f"{balsa.KEY} Dejar la cuota (1 de 2)", x, y - NEST_WORDS - balsa.ROW)
    kit.write(kit.scaled(view, 2), "medidas_lancha_cuota_dia", kit.BOARDS)


def screen_queue():
    """The first night with the ration not paid: four in line, and three plates."""
    view = kit.cut(cay(), 0, 326, 640, 360)
    x, y = CAY_NEST[0], CAY_NEST[1] - 326
    nest_scene(view, x, y, mound(1), 3, 1, 4, ((kit.pose(kit.person(**BLUE), "up"), 0, 24),))
    darkened(view, ((x, y + 18, BARE_EYES),))
    hud(view, frame_of(CAY, True))
    clock(view, 20.5)
    in_hand(view, "coco")
    press(view, f"{balsa.KEY} Dejarla con recargo (1 de 3)", x, y - NEST_WORDS - balsa.ROW)
    notice(view, ("¡Ahí vienen los cangrejos, y con la queja firmada!", "Con 2 cosas de comer, viran."))
    kit.write(kit.scaled(view, 2), "medidas_lancha_cuota_noche", kit.BOARDS)


def board_ration():
    """What the nest says with no number: what it asks of one and of four, what is missing, paid, kicked in; by day,
    at dusk, by night with a torch near, and in a fog."""
    one, two = kit.pose(kit.person(**BLUE), "up"), kit.pose(kit.person(**YELLOW), "side")

    def view(ground):
        return kit.ground(ground, 130, 100)
    pictures = []
    for ground, look, owed, fed, crabs, people, hour in (
            ("litter", nest_owed(0), 2, 0, 0, ((one, 0, 26),), "day"),
            ("dune", nest_owed(1), 8, 3, 0, ((one, 0, 26), (two, -40, 14)), "day"),
            ("litter", nest_owed(0), 8, 7, 0, ((one, 0, 26), (two, -40, 14)), "dusk"),
            ("beach", nest_paid(), 0, 0, 0, ((one, 0, 26),), "dusk"),
            ("litter", mound(1), 9, 2, 12, ((one, 0, 26),), "torch"),
            ("litter", nest_paid(), 0, 0, 0, ((one, 0, 26),), "night"),
            ("beach", nest_owed(0), 3, 2, 0, ((one, 0, 26),), "fog"),
            ("dune", mound(KICKED), 0, 0, 0, ((one, 0, 26),), "day")):
        picture = view(ground)
        x, y = (34 if crabs else 65), 36
        nest_scene(picture, x, y, look, owed, fed, crabs, people)
        if hour == "dusk":
            tinted(picture, DUSK)
        elif hour in ("night", "torch"):
            darkened(picture, ((x + people[0][1], y + people[0][2] - 6, TORCH if hour == "torch" else BARE_EYES),))
        elif hour != "day":
            picture = kit.at_hour(picture, hour)
        pictures.append(picture)
    board = kit.stacked([kit.side_by_side(pictures[:4], 2), kit.side_by_side(pictures[4:], 2)], 2)
    kit.write(kit.scaled(board, 3), "medidas_lancha_cuota", kit.BOARDS)


# ---- the files

def sheets():
    """Every sheet by its name: the picture, the colours an edge may have, and the ones it is left open with."""
    # Today's boats are open at the rail and at the foam: the same rows creature_sheets.json lists as loose.
    boat = kit.side_by_side([boat_dry(step) for step in range(4)] + [boat_fuel(beat) for beat in range(2)])
    ski = kit.side_by_side([ski_dry(0), ski_dry(1), ski_fuel(0), ski_fuel(1)])
    return {
        "patrol_boat_seca": (boat, ("k",), tuple(RAIL)),
        "jet_ski_seca": (ski, ("k",), ()),
        "clock_fuel": (of_rows(MARK), (), ()),
        "goal_fuel": (of_rows(GOAL_MARK), (), ()),
        "crab_nest_cuota": (kit.side_by_side([nest_owed(0), nest_owed(1), nest_paid()]), ("k",), ()),
        "cuota_plato": (kit.side_by_side([plate(False), plate(True)]), ("k",), ()),
        "land_crab_queja": (kit.side_by_side([complains(0), complains(1)]), ("k",), ()),
    }


def main():
    found = []
    for name, (sheet, edge, loose) in sheets().items():
        found += kit.problems(sheet, edge, name, loose)
        kit.write(sheet, name)
    board_things()
    board_clock()
    screen_dry()
    screen_dusk()
    board_moments()
    screen_owed()
    screen_queue()
    board_ration()
    for problem in found:
        print(problem)
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
